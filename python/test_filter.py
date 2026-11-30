"""Board test for image_core_ps on PYNQ-Z2.
Copy system_top.bit and system_top.hwh (same base name) next to this file, then:
    sudo python3 test_filter.py            # random test image
    sudo python3 test_filter.py photo.jpg  # any image, converted to 64x64 grayscale
Run it from a Jupyter cell with %run test_filter.py to see the images.
"""
import sys
import time
import numpy as np
from pynq import Overlay, MMIO

BIT = "system_top.bit"
GPIO_DATA, GPIO2_DATA = 0x0, 0x8          # AXI GPIO channel 1 (ctrl) / channel 2 (status)
START, LOAD, RST, RUN = 1 << 9, 1 << 8, 1 << 10, 1 << 11

ol = Overlay(BIT)
gpio_name = [k for k in ol.ip_dict if "gpio" in k][0]
gpio = MMIO(ol.ip_dict[gpio_name]["phys_addr"], 0x10)
wr = lambda v: gpio.write(GPIO_DATA, v)
rd = lambda: gpio.read(GPIO2_DATA)


def load_image(img):
    wr(RST); wr(0)
    wr(START)                                   # start on its own first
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


def gaussian_ref(img):
    p = np.pad(img.astype(np.int32), 1)
    W = lambda dy, dx: p[1 + dy:65 + dy, 1 + dx:65 + dx]
    s = (W(-1, -1) + 2 * W(-1, 0) + W(-1, 1) + 2 * W(0, -1) + 4 * W(0, 0)
         + 2 * W(0, 1) + W(1, -1) + 2 * W(1, 0) + W(1, 1))
    return (s >> 4).astype(np.uint8)


if len(sys.argv) > 1:
    from PIL import Image
    img = np.array(Image.open(sys.argv[1]).convert("L").resize((64, 64)), dtype=np.uint8)
else:
    img = np.random.default_rng(1).integers(0, 256, (64, 64), dtype=np.uint8)

t0 = time.time(); load_image(img); t1 = time.time()
hw = run_filter(); t2 = time.time()
ref = gaussian_ref(img)
bad = np.argwhere(hw != ref)
print(f"load {t1 - t0:.2f}s, run+readback {t2 - t1:.2f}s")
print("PASS" if len(bad) == 0 else f"FAIL: {len(bad)} mismatches, first at {tuple(bad[0])}")

np.save("hw_out.npy", hw)
