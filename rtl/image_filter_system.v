`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 04:51:36
// Design Name: 
// Module Name: image_filter_system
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


module image_filter_system (
    input wire clk,
    input wire rst,
    input wire start,

    // Input image memory interface
    output wire rd_en,
    output wire [11:0] rd_addr,
    input wire [7:0] rd_data,

    // Filtered pixel output
    output wire [7:0] pixel_out,
    output wire pixel_out_valid,
    output wire [6:0] pixel_row,
    output wire [6:0] pixel_col,

    output wire stream_done
);

    // 3x3 window signals
    wire [7:0] p00, p01, p02;
    wire [7:0] p10, p11, p12;
    wire [7:0] p20, p21, p22;

    wire window_valid;
    wire [6:0] window_row;
    wire [6:0] window_col;

    // Image window generator
    image_window_system window_system (
        .clk(clk),
        .rst(rst),
        .start(start),

        .rd_en(rd_en),
        .rd_addr(rd_addr),
        .rd_data(rd_data),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .window_row(window_row),
        .window_col(window_col),
        .window_valid(window_valid),

        .done(stream_done)
    );

    // Pass output coordinates to the output memory interface
    assign pixel_row = window_row;
    assign pixel_col = window_col;

    // Filter wrapper containing the reconfigurable partition
    filter_wrapper filter_system (
        .clk(clk),
        .rst(rst),
        .pixel_valid(window_valid),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .pixel_out(pixel_out),
        .pixel_out_valid(pixel_out_valid)
    );

endmodule

