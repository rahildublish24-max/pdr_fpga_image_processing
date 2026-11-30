`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 22:40:24
// Design Name: 
// Module Name: output_memory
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



module output_memory (
    input wire clk,
    input wire rst,
    input wire start,   // rising edge = new frame, clears done

    // Filter output interface
    input wire pixel_valid,
    input wire [7:0] pixel_in,
    input wire [6:0] pixel_row,
    input wire [6:0] pixel_col,

    output reg done,

    // Read interface
    input wire rd_en,
    input wire [11:0] rd_addr,
    output reg [7:0] rd_data
);

    reg [7:0] mem [0:4095];

    wire [11:0] wr_addr;

    reg start_d;
    always @(posedge clk) start_d <= start;

    assign wr_addr =
        ({5'b0, pixel_row} << 6) +
        {5'b0, pixel_col};

    always @(posedge clk) begin
        if (rst) begin
            done <= 1'b0;
            rd_data <= 8'd0;
        end
        else begin

            if (start & ~start_d)
                done <= 1'b0;

            if (pixel_valid) begin
                mem[wr_addr] <= pixel_in;

                if ((pixel_row == 7'd63) &&
                    (pixel_col == 7'd63))
                    done <= 1'b1;
            end

            if (rd_en)
                rd_data <= mem[rd_addr];

        end
    end

endmodule
