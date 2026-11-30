`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 04:44:40
// Design Name: 
// Module Name: image_window_system
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module image_window_system (
    input wire clk,
    input wire rst,
    input wire start,

    // Read interface to image memory
    output wire rd_en,
    output wire [11:0] rd_addr,
    input wire [7:0] rd_data,

    // Generated 3x3 window
    output wire [7:0] p00, p01, p02,
    output wire [7:0] p10, p11, p12,
    output wire [7:0] p20, p21, p22,

    output wire [6:0] window_row,
    output wire [6:0] window_col,
    output wire window_valid,

    output wire done
);

    wire [6:0] stream_row;
    wire [6:0] stream_col;
    wire [7:0] stream_pixel;
    wire pixel_valid;
    wire pixel_ready;

    // Generate the padded 66x66 pixel stream
    padded_stream_controller stream_controller (
        .clk(clk),
        .rst(rst),
        .start(start),
        .pixel_ready(pixel_ready),

        .rd_en(rd_en),
        .rd_addr(rd_addr),
        .rd_data(rd_data),

        .stream_row(stream_row),
        .stream_col(stream_col),
        .pixel(stream_pixel),
        .pixel_valid(pixel_valid),
        .done(done)
    );

    // Generate 3x3 windows from the incoming stream
    line_buffer_window window_generator (
        .clk(clk),
        .rst(rst),

        .pixel_in(stream_pixel),
        .stream_row(stream_row),
        .stream_col(stream_col),
        .pixel_valid(pixel_valid),
        .pixel_ready(pixel_ready),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .window_row(window_row),
        .window_col(window_col),
        .window_valid(window_valid)
    );

endmodule

