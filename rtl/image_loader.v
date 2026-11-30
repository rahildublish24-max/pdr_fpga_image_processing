`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 03:01:50
// Design Name: 
// Module Name: image_loader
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

module image_loader (
    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] data_in,
    input wire data_valid,

    output reg wr_en,
    output reg [11:0] wr_addr,
    output reg [7:0] wr_data,

    output reg done
);

    localparam IDLE    = 2'd0;
    localparam RECEIVE = 2'd1;
    localparam WRITE   = 2'd2;
    localparam DONE    = 2'd3;

    reg [1:0] state;

    always @(posedge clk) begin

        if (rst) begin
            state <= IDLE;
            wr_en <= 1'b0;
            wr_addr <= 12'd0;
            wr_data <= 8'd0;
            done <= 1'b0;
        end

        else begin

            wr_en <= 1'b0;

            case (state)

                IDLE: begin
                    wr_addr <= 12'd0;
                    done <= 1'b0;

                    if (start)
                        state <= RECEIVE;
                end

                RECEIVE: begin
                    if (data_valid) begin
                        wr_data <= data_in;
                        wr_en <= 1'b1;
                        state <= WRITE;
                    end
                end

                WRITE: begin
                    if (wr_addr == 12'd4095) begin
                        state <= DONE;
                    end
                    else begin
                        wr_addr <= wr_addr + 1'b1;
                        state <= RECEIVE;
                    end
                end

                DONE: begin
                    done <= 1'b1;

                    if (!start)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    wr_addr <= 12'd0;
                    done <= 1'b0;
                end

            endcase
        end
    end

endmodule
