"""Compare RTL output (out1.hex, out2.hex) with a NumPy model of the filter.
Usage: python3 check_output.py gaussian|sobel|sharpen"""
import sys
import numpy as np

kind = sys.argv[1]
img = np.array([int(l, 16) for l in open("in.hex")], dtype=np.int64).reshape(64, 64)
p = np.pad(img, 1)
W = lambda dy, dx: p[1 + dy:65 + dy, 1 + dx:65 + dx]
if kind == "gaussian":
    ref = (W(-1,-1) + 2*W(-1,0) + W(-1,1) + 2*W(0,-1) + 4*W(0,0) + 2*W(0,1) + W(1,-1) + 2*W(1,0) + W(1,1)) >> 4
elif kind == "sharpen":
    ref = np.clip(5*W(0,0) - W(-1,0) - W(1,0) - W(0,-1) - W(0,1), 0, 255)
else:
    gx = (W(-1,1) + 2*W(0,1) + W(1,1)) - (W(-1,-1) + 2*W(0,-1) + W(1,-1))
    gy = (W(1,-1) + 2*W(1,0) + W(1,1)) - (W(-1,-1) + 2*W(-1,0) + W(-1,1))
    ref = np.clip(abs(gx) + abs(gy), 0, 255)
for f in ["out1.hex", "out2.hex"]:
    out = np.array([int(l, 16) for l in open(f)], dtype=np.int64).reshape(64, 64)
    print(f"{kind:8s} {f}: {int((out != ref).sum())} / 4096 mismatches")
