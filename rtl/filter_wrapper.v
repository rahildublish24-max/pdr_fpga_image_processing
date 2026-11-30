`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 19:25:33
// Design Name: 
// Module Name: filter_wrapper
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


module filter_wrapper (
    input wire clk,
    input wire rst,
    input wire pixel_valid,

    input wire [7:0] p00, p01, p02,
    input wire [7:0] p10, p11, p12,
    input wire [7:0] p20, p21, p22,

    output reg [7:0] pixel_out,
    output reg pixel_out_valid
);

    wire [7:0] filtered_pixel;

rp_filter rp_inst (
    .p00(p00), .p01(p01), .p02(p02),
    .p10(p10), .p11(p11), .p12(p12),
    .p20(p20), .p21(p21), .p22(p22),
    .pixel_out(filtered_pixel)
);

    always @(posedge clk) begin
        if (rst) begin
            pixel_out <= 8'd0;
            pixel_out_valid <= 1'b0;
        end
        else begin
            pixel_out_valid <= pixel_valid;

            if (pixel_valid)
                pixel_out <= filtered_pixel;
        end
    end

endmodule
