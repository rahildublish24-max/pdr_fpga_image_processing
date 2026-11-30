`timescale 1ns / 1ps
// PS-controlled version of the image pipeline (no UART, no clk_wiz).
// ctrl  (PS -> PL, AXI GPIO channel 1, 32-bit output)
//   [7:0]   load_data   byte to write into input image memory
//   [8]     load_valid  rising edge writes load_data to the next address
//   [9]     start       hold high while loading 4096 bytes (set it in its own write first)
//   [10]    rst         active-high reset of the whole core
//   [11]    run         rising edge starts a filter pass over the loaded image; clear when output_done
//   [23:12] read_addr   address to read from the output image memory
// status (PL -> PS, AXI GPIO channel 2, 32-bit input)
//   [7:0]   read_data   output memory byte at read_addr (1 clk latency)
//   [8]     image_loaded
//   [9]     stream_done
//   [10]    output_done
module image_core_ps (
    input  wire        clk,
    input  wire [31:0] ctrl,
    output wire [31:0] status
);
    wire [7:0]  load_data  = ctrl[7:0];
    wire        load_valid = ctrl[8];
    wire        start      = ctrl[9];
    wire        rst        = ctrl[10];
    wire        run        = ctrl[11];
    wire [11:0] read_addr  = ctrl[23:12];

    wire [7:0] read_data;
    wire image_loaded, stream_done, output_done;

    // rising-edge detect -> one-cycle data_valid pulse
    reg lv_d;
    always @(posedge clk) lv_d <= load_valid;
    wire lv_pulse = load_valid & ~lv_d;

    wire        wr_en;
    wire [11:0] wr_addr;
    wire [7:0]  wr_data;

    image_loader loader (
        .clk(clk), .rst(rst), .start(start),
        .data_in(load_data), .data_valid(lv_pulse),
        .wr_en(wr_en), .wr_addr(wr_addr), .wr_data(wr_data),
        .done(image_loaded)
    );

    wire        input_rd_en;
    wire [11:0] input_rd_addr;
    wire [7:0]  input_rd_data;

    image_memory input_mem (
        .clk(clk), .rst(rst),
        .wr_en(wr_en), .wr_addr(wr_addr), .wr_data(wr_data),
        .rd_en(input_rd_en), .rd_addr(input_rd_addr), .rd_data(input_rd_data)
    );

    image_filter_output_system processing_system (
        .clk(clk), .rst(rst), .start(run),
        .input_rd_en(input_rd_en), .input_rd_addr(input_rd_addr), .input_rd_data(input_rd_data),
        .output_rd_en(1'b1), .output_rd_addr(read_addr), .output_rd_data(read_data),
        .output_done(output_done), .stream_done(stream_done)
    );

    assign status = {21'd0, output_done, stream_done, image_loaded, read_data};
endmodule
