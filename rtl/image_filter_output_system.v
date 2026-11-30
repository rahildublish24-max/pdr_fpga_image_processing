`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 22:56:40
// Design Name: 
// Module Name: image_filter_output_system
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



module image_filter_output_system (
    input wire clk,
    input wire rst,
    input wire start,

    // Input image memory interface
    output wire input_rd_en,
    output wire [11:0] input_rd_addr,
    input wire [7:0] input_rd_data,

    // Output image memory read interface
    input wire output_rd_en,
    input wire [11:0] output_rd_addr,
    output wire [7:0] output_rd_data,

    output wire output_done,
    output wire stream_done
);

    // Filter output signals
    wire [7:0] filtered_pixel;
    wire filtered_pixel_valid;
    wire [6:0] pixel_row;
    wire [6:0] pixel_col;

    // Image filtering pipeline
    image_filter_system filter_pipeline (
        .clk(clk),
        .rst(rst),
        .start(start),

        .rd_en(input_rd_en),
        .rd_addr(input_rd_addr),
        .rd_data(input_rd_data),

        .pixel_out(filtered_pixel),
        .pixel_out_valid(filtered_pixel_valid),
        .pixel_row(pixel_row),
        .pixel_col(pixel_col),

        .stream_done(stream_done)
    );

    // Store filtered pixels in output memory
    output_memory result_memory (
        .clk(clk),
        .rst(rst),
        .start(start),

        .pixel_valid(filtered_pixel_valid),
        .pixel_in(filtered_pixel),
        .pixel_row(pixel_row),
        .pixel_col(pixel_col),

        .done(output_done),

        .rd_en(output_rd_en),
        .rd_addr(output_rd_addr),
        .rd_data(output_rd_data)
    );

endmodule
