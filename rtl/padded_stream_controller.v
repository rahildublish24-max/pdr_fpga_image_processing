`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 04:06:11
// Design Name: 
// Module Name: padded_stream_controller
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





module padded_stream_controller (
    input wire clk,
    input wire rst,
    input wire start,
    input wire pixel_ready,

    output wire rd_en,
    output wire [11:0] rd_addr,
    input wire [7:0] rd_data,

    output reg [6:0] stream_row,
    output reg [6:0] stream_col,
    output reg [7:0] pixel,
    output reg pixel_valid,
    output reg done
);

    localparam IDLE    = 2'd0;
    localparam ISSUE   = 2'd1;
    localparam CAPTURE = 2'd2;
    localparam FINISH  = 2'd3;

    reg [1:0] state;

    reg [6:0] scan_row;
    reg [6:0] scan_col;

    wire inside_image;

    assign inside_image =
        (scan_row >= 7'd1) &&
        (scan_row <= 7'd64) &&
        (scan_col >= 7'd1) &&
        (scan_col <= 7'd64);

    assign rd_en = (state == ISSUE) && inside_image;

    assign rd_addr =
        (({5'b0, scan_row} - 12'd1) << 6) +
        ({5'b0, scan_col} - 12'd1);

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;

            scan_row <= 7'd0;
            scan_col <= 7'd0;

            stream_row <= 7'd0;
            stream_col <= 7'd0;

            pixel <= 8'd0;
            pixel_valid <= 1'b0;
            done <= 1'b0;
        end
        else begin
            pixel_valid <= 1'b0;

            case (state)

                IDLE: begin
                    done <= 1'b0;

                    scan_row <= 7'd0;
                    scan_col <= 7'd0;

                    if (start)
                        state <= ISSUE;
                end

                ISSUE: begin
                    state <= CAPTURE;
                end

                CAPTURE: begin
                    if (pixel_ready) begin

                        if (inside_image)
                            pixel <= rd_data;
                        else
                            pixel <= 8'd0;

                        stream_row <= scan_row;
                        stream_col <= scan_col;

                        pixel_valid <= 1'b1;

                        if (scan_col == 7'd65) begin
                            scan_col <= 7'd0;

                            if (scan_row == 7'd65) begin
                                state <= FINISH;
                            end
                            else begin
                                scan_row <= scan_row + 1'b1;
                                state <= ISSUE;
                            end
                        end
                        else begin
                            scan_col <= scan_col + 1'b1;
                            state <= ISSUE;
                        end

                    end
                end

                FINISH: begin
                    done <= 1'b1;

                    if (!start)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
