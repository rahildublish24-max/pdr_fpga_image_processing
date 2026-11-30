"""DFX test on PYNQ-Z2: load the full bitstream once, load the image once,
then swap filters with partial bitstreams and check each against NumPy.

Files needed in this folder (all from the SAME Vivado DFX build):
    system_top.bit, system_top.hwh          full bitstream (static + gaussian)
    *rm_gaussian*partial*.bit               partial bitstreams, as written by Vivado
    *rm_sobel*partial*.bit
    *rm_sharpen*partial*.bit
Run in Jupyter:  %run test_dfx.py            or  %run test_dfx.py cat.png
"""
import glob
import sys
import time
import numpy as np
from pynq import Overlay, Bitstream, MMIO

GPIO_DATA, GPIO2_DATA = 0x0, 0x8
START, LOAD, RST, RUN = 1 << 9, 1 << 8, 1 << 10, 1 << 11

ol = Overlay("system_top.bit")
gpio_name = [k for k in ol.ip_dict if "gpio" in k][0]
gpio = MMIO(ol.ip_dict[gpio_name]["phys_addr"], 0x10)
wr = lambda v: gpio.write(GPIO_DATA, v)
rd = lambda: gpio.read(GPIO2_DATA)


def find_partial(name):
    hits = glob.glob(f"*{name}*partial*.bit")
    if len(hits) != 1:
        raise FileNotFoundError(f"expected one partial bitstream for {name}, found {hits}")
    return hits[0]


def swap_filter(name):
    wr(0)                                     # make sure run is low: no frame in flight
    t = time.time()
    Bitstream(find_partial(name), partial=True).download()
    return time.time() - t


def load_image(img):
    wr(RST); wr(0)
    wr(START)
    for b in img.flatten():
        b = int(b)
        wr(START | LOAD | b)
        wr(START | b)
    if not (rd() >> 8) & 1:
        raise RuntimeError("image_loaded not set: not all 4096 bytes arrived")
    wr(0)


def run_filter(timeout=1.0):
    wr(RUN)
    t = time.time()
    while not (rd() >> 10) & 1:
        if time.time() - t > timeout:
            raise TimeoutError("output_done never went high")
    out = np.zeros(4096, dtype=np.uint8)
    for a in range(4096):
        wr(RUN | (a << 12))
        out[a] = rd() & 0xFF
    wr(0)
    return out.reshape(64, 64)


def reference(img, kind):
    p = np.pad(img.astype(np.int32), 1)
    W = lambda dy, dx: p[1 + dy:65 + dy, 1 + dx:65 + dx]
    if kind == "gaussian":
        s = (W(-1, -1) + 2 * W(-1, 0) + W(-1, 1) + 2 * W(0, -1) + 4 * W(0, 0)
             + 2 * W(0, 1) + W(1, -1) + 2 * W(1, 0) + W(1, 1))
        r = s >> 4
    elif kind == "sharpen":
        r = 5 * W(0, 0) - W(-1, 0) - W(1, 0) - W(0, -1) - W(0, 1)
    else:  # sobel
        gx = (W(-1, 1) + 2 * W(0, 1) + W(1, 1)) - (W(-1, -1) + 2 * W(0, -1) + W(1, -1))
        gy = (W(1, -1) + 2 * W(1, 0) + W(1, 1)) - (W(-1, -1) + 2 * W(-1, 0) + W(-1, 1))
        r = np.abs(gx) + np.abs(gy)
    return np.clip(r, 0, 255).astype(np.uint8)


if len(sys.argv) > 1:
    from PIL import Image
    img = np.array(Image.open(sys.argv[1]).convert("L").resize((64, 64)), dtype=np.uint8)
else:
    img = np.random.default_rng(1).integers(0, 256, (64, 64), dtype=np.uint8)

load_image(img)                               # loaded once, reused for every filter
results = {}
for kind in ["gaussian", "sobel", "sharpen", "gaussian"]:
    t_pr = swap_filter(kind)
    hw = run_filter()
    bad = np.count_nonzero(hw != reference(img, kind))
    results[kind] = hw
    print(f"{kind:9s} reconfig {t_pr * 1000:6.1f} ms   "
          + ("PASS" if bad == 0 else f"FAIL ({bad} mismatches)"))
