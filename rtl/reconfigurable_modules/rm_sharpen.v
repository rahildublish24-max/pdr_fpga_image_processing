`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.11.2026 20:52:27
// Design Name: 
// Module Name: sharpen_filter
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
    input wire [7:0] p00, p01, p02,
    input wire [7:0] p10, p11, p12,
    input wire [7:0] p20, p21, p22,

    output reg [7:0] pixel_out
);

    // Extend unsigned 8-bit pixels to signed 12-bit values
    wire signed [11:0] center;
    wire signed [11:0] top;
    wire signed [11:0] bottom;
    wire signed [11:0] left;
    wire signed [11:0] right;

    assign center = {4'b0, p11};
    assign top    = {4'b0, p01};
    assign bottom = {4'b0, p21};
    assign left   = {4'b0, p10};
    assign right  = {4'b0, p12};

    // Sharpening calculation
    wire signed [11:0] sum;

    assign sum = (center << 2) + center
                 - top - bottom - left - right;

    // Output clipping
    always @(*) begin

        if (sum < 0)
            pixel_out = 8'd0;

        else if (sum > 255)
            pixel_out = 8'd255;

        else
            pixel_out = sum[7:0];

    end

endmodule

