`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.11.2026 20:31:42
// Design Name: 
// Module Name: gaussian_filter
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



module rp_filter (
    input  wire [7:0] p00,
    input  wire [7:0] p01,
    input  wire [7:0] p02,

    input  wire [7:0] p10,
    input  wire [7:0] p11,
    input  wire [7:0] p12,

    input  wire [7:0] p20,
    input  wire [7:0] p21,
    input  wire [7:0] p22,

    output wire [7:0] pixel_out
);

    wire [11:0] sum;

    assign sum =
          p00
        + (p01 << 1)
        + p02
        + (p10 << 1)
        + (p11 << 2)
        + (p12 << 1)
        + p20
        + (p21 << 1)
        + p22;

    assign pixel_out = sum >> 4;

endmodule

