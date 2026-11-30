# Commands used on block design "design_1" (Zynq PS + AXI GPIO already added
# with block and connection automation for S_AXI only).
set_property -dict [list CONFIG.C_ALL_OUTPUTS {1} CONFIG.C_GPIO_WIDTH {32} \
  CONFIG.C_IS_DUAL {1} CONFIG.C_ALL_INPUTS_2 {1} CONFIG.C_GPIO2_WIDTH {32}] [get_bd_cells axi_gpio_0]
create_bd_port -dir O -from 31 -to 0 ctrl
connect_bd_net [get_bd_ports ctrl]   [get_bd_pins axi_gpio_0/gpio_io_o]
create_bd_port -dir I -from 31 -to 0 status
connect_bd_net [get_bd_ports status] [get_bd_pins axi_gpio_0/gpio2_io_i]
create_bd_port -dir O -type clk clk
connect_bd_net [get_bd_ports clk]    [get_bd_pins processing_system7_0/FCLK_CLK0]
set_property CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ {50} [get_bd_cells processing_system7_0]
validate_bd_design
save_bd_design
