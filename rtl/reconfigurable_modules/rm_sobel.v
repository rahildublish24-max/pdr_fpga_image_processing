`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 18:52:48
// Design Name: 
// Module Name: sobel_filter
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

    // Positive and negative gradient sums
    wire [9:0] gx_pos;
    wire [9:0] gx_neg;
    wire [9:0] gy_pos;
    wire [9:0] gy_neg;

    assign gx_pos = {2'b0, p02}
                  + ({2'b0, p12} << 1)
                  + {2'b0, p22};

    assign gx_neg = {2'b0, p00}
                  + ({2'b0, p10} << 1)
                  + {2'b0, p20};

    assign gy_pos = {2'b0, p20}
                  + ({2'b0, p21} << 1)
                  + {2'b0, p22};

    assign gy_neg = {2'b0, p00}
                  + ({2'b0, p01} << 1)
                  + {2'b0, p02};

    // Signed gradients
    wire signed [10:0] gx;
    wire signed [10:0] gy;

    assign gx = $signed({1'b0, gx_pos}) - $signed({1'b0, gx_neg});
    assign gy = $signed({1'b0, gy_pos}) - $signed({1'b0, gy_neg});

    // Absolute gradient values
    wire [10:0] abs_gx;
    wire [10:0] abs_gy;

    assign abs_gx = gx[10] ? -gx : gx;
    assign abs_gy = gy[10] ? -gy : gy;

    // Combined gradient magnitude
    wire [11:0] magnitude;

    assign magnitude = {1'b0, abs_gx} + {1'b0, abs_gy};

    // Saturate output to 255
    always @(*) begin
        if (magnitude > 12'd255)
            pixel_out = 8'd255;
        else
            pixel_out = magnitude[7:0];
    end

endmodule

