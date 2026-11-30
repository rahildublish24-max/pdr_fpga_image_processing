"""Write a random 64x64 test image to in.hex (one byte per line, hex)."""
import numpy as np
img = np.random.default_rng(1).integers(0, 256, 4096)
open("in.hex", "w").write("\n".join("%02x" % v for v in img))
