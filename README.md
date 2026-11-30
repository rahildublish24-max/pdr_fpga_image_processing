# PDR-Based FPGA Image Processing with Sobel, Gaussian and Sharpening Filters

A 3×3 image-filtering pipeline on the **PYNQ-Z2 (Zynq-7020)** whose filter stage is swapped **at runtime by partial dynamic reconfiguration (PDR)**, using AMD/Xilinx Dynamic Function eXchange (DFX). The image is loaded once into on-chip block RAM, then filtered by **Gaussian blur**, **Sobel edge detection** or **Laplacian sharpening**, each loaded as a partial bitstream while the rest of the design keeps running.

![FPGA output](docs/images/fpga_results.png)
*Output computed on the PYNQ-Z2. The image was loaded once, and the filter was exchanged by partial reconfiguration between runs.*

## Results on the board

| Filter swap (in order) | Matches NumPy reference | Reconfiguration time* |
|---|---|---|
| 1. Gaussian | 4096 / 4096 pixels | 70.2 ms |
| 2. Sobel | 4096 / 4096 pixels | 70.9 ms |
| 3. Sharpen | 4096 / 4096 pixels | 70.3 ms |
| 4. Gaussian again | 4096 / 4096 pixels | 67.4 ms |

\*Measured from Python, so it includes reading the bitstream file and Linux FPGA-manager overhead.

- **Timing:** all three configurations meet timing at **50 MHz** (worst setup slack +7.687 ns, hold +0.034 ns, 0 failing endpoints).
- **Resources (post-implementation):** 684 LUTs (1.29 %), 1,176 flip-flops (1.11 %), 3 BRAM tiles, 0 DSP. The image pipeline itself is 112 LUTs and 191 flip-flops.

## Architecture

![Architecture](docs/images/architecture.png)

- **PS (ARM + Python):** loads the image, starts the filter, reads results and downloads partial bitstreams.
- **AXI GPIO:** two 32-bit registers. `ctrl` goes from the PS to the PL and `status` from the PL to the PS.
- **PL pipeline:** image loader → input BRAM → zero-padded 66×66 stream → two line buffers and a 3×3 window → **reconfigurable filter** → output BRAM.
- Only the filter (`rp_inst : rp_filter`) is reconfigurable. Everything else is static and keeps its state, including the image in BRAM, across swaps.

### Filters

| Filter | Kernel | Output |
|---|---|---|
| Gaussian | `[1 2 1; 2 4 2; 1 2 1] / 16` | shift by 4 bits, no multipliers |
| Sobel | Gx, Gy (1-2-1 weights) | `min(|Gx| + |Gy|, 255)` |
| Sharpen | `[0 -1 0; -1 5 -1; 0 -1 0]` | clamped to 0–255 |

All three share the same ports (nine 8-bit pixels in, one 8-bit pixel out) and the same module name, `rp_filter`.

### GPIO register map

| Bits | Signal | Meaning |
|---|---|---|
| `ctrl[7:0]` | `load_data` | byte to store |
| `ctrl[8]` | `load_valid` | rising edge stores the byte |
| `ctrl[9]` | `start` | enable loading (set it in its own write first) |
| `ctrl[10]` | `rst` | reset |
| `ctrl[11]` | `run` | rising edge starts one filter pass |
| `ctrl[23:12]` | `read_addr` | output pixel address |
| `status[7:0]` | `read_data` | output pixel |
| `status[8]` | `image_loaded` | 4096 bytes received |
| `status[9]` | `stream_done` | input streamed |
| `status[10]` | `output_done` | all results written |

## Repository layout

```
rtl/                         Verilog sources (top module: system_top.v)
rtl/reconfigurable_modules/  rm_gaussian.v, rm_sobel.v, rm_sharpen.v (module rp_filter)
constraints/pblock.xdc       floorplan of the reconfigurable partition
vivado/                      block design Tcl commands
sim/                         Icarus Verilog testbench and NumPy checker
python/                      PYNQ scripts and the Jupyter notebook used on the board
docs/                        figures
```

### Module hierarchy

```
system_top
├── bd   : design_1_wrapper              Zynq PS + AXI GPIO
└── core : image_core_ps
    ├── loader    : image_loader
    ├── input_mem : image_memory
    └── processing_system : image_filter_output_system
        ├── filter_pipeline : image_filter_system
        │   ├── window_system : image_window_system
        │   │   ├── stream_controller : padded_stream_controller
        │   │   └── window_generator  : line_buffer_window (line1, line2)
        │   └── filter_system : filter_wrapper
        │       └── rp_inst : rp_filter          ← reconfigurable partition
        └── result_memory : output_memory
```

## Simulation

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and Python 3 with NumPy.

```sh
cd sim
./run_sim.sh
```

Each filter should report `0 / 4096 mismatches` against the NumPy model, on both passes.

## Building in Vivado (2025.2)

1. Create block design `design_1` with the ZYNQ7 Processing System and an AXI GPIO, then run `vivado/block_design_ports.tcl` in the Tcl console.
2. Create the HDL wrapper. Add `rtl/*.v` and `rtl/reconfigurable_modules/rm_gaussian.v`, and set `system_top` as top.
3. **Tools → Enable Dynamic Function eXchange**, then create a partition definition on `rp_inst` with RM `rm_gaussian`.
4. In the DFX Wizard, add `rm_sobel.v` and `rm_sharpen.v` (top module `rp_filter`), and auto-create the configurations and runs.
5. Synthesize, add `constraints/pblock.xdc`, then generate the bitstream. This produces one full bitstream and three partial bitstreams.

![Block design](docs/images/block_design.png)

## Running on the PYNQ-Z2

Copy these into one folder on the board, all from the same build:

- `system_top.bit`
- `system_top.hwh`: a renamed copy of `design_1.hwh`
- the three `*_partial.bit` files
- `python/image_pipeline_dfx.ipynb`

Open the notebook in Jupyter and run the cells in order. To use your own photo, set `IMAGE = "photo.jpg"`.

## Timing and utilization

![Design runs](docs/images/vivado_runs.png)
![Timing summary](docs/images/timing_summary.png)
![Utilization](docs/images/utilization.png)

## Author

**Rahil Dublish**
