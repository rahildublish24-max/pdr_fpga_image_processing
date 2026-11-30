#!/bin/sh
# Simulates the full image_core_ps with each reconfigurable module (Icarus Verilog)
# and checks the result against the NumPy model. Run from this folder.
set -e
python3 make_test_image.py
RTL=../rtl
SRC="$RTL/image_core_ps.v $RTL/image_loader.v $RTL/image_memory.v $RTL/image_filter_output_system.v \
     $RTL/image_filter_system.v $RTL/image_window_system.v $RTL/padded_stream_controller.v \
     $RTL/line_buffer_window.v $RTL/line_buffer.v $RTL/output_memory.v $RTL/filter_wrapper.v"
for k in gaussian sobel sharpen; do
  iverilog -o sim_$k tb_image_core.v $SRC $RTL/reconfigurable_modules/rm_$k.v
  vvp -n sim_$k | grep -v finish
  python3 check_output.py $k
done
