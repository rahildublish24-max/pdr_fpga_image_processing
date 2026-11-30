`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 02:51:26
// Design Name: 
// Module Name: image_memory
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



module image_memory (
    input wire clk,
    input wire rst,

    input wire wr_en,
    input wire [11:0] wr_addr,
    input wire [7:0] wr_data,

    input wire rd_en,
    input wire [11:0] rd_addr,
    output reg [7:0] rd_data
);

    reg [7:0] mem [0:4095];

    always @(posedge clk) begin

        if (rst) begin
            rd_data <= 8'd0;
        end

        else begin

            if (wr_en)
                mem[wr_addr] <= wr_data;

            if (rd_en)
                rd_data <= mem[rd_addr];

        end
    end

endmodule

