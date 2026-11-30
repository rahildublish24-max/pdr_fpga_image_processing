`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 04:30:37
// Design Name: 
// Module Name: line_buffer_window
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



module line_buffer_window (
    input wire clk,
    input wire rst,

    // Incoming padded pixel stream
    input wire [7:0] pixel_in,
    input wire [6:0] stream_row,
    input wire [6:0] stream_col,
    input wire pixel_valid,
    output wire pixel_ready,

    // Generated 3x3 window
    output reg [7:0] p00, p01, p02,
    output reg [7:0] p10, p11, p12,
    output reg [7:0] p20, p21, p22,

    output reg [6:0] window_row,
    output reg [6:0] window_col,
    output reg window_valid
);

    localparam WAIT_INPUT = 3'd0;
    localparam READ        = 3'd1;
    localparam CAPTURE     = 3'd2;
    localparam WRITE       = 3'd3;

    reg [2:0] state;

    // Store the incoming pixel and its coordinates
    reg [7:0] current_pixel;
    reg [6:0] saved_row;
    reg [6:0] saved_col;

    // Values read from the two line buffers
    reg [7:0] top_pixel;
    reg [7:0] middle_pixel;

    // Line buffer control signals
    wire [7:0] line1_data;
    wire [7:0] line2_data;

    wire line_rd_en;
    wire line_wr_en;

    assign pixel_ready = (state == WAIT_INPUT);

    assign line_rd_en = (state == READ);
    assign line_wr_en = (state == WRITE);

    // Both buffers use the same column address
    wire [6:0] line_addr = saved_col;

    // First line buffer: previous row
    line_buffer line1 (
        .clk(clk),
        .rst(rst),
        .wr_en(line_wr_en),
        .wr_addr(line_addr),
        .wr_data(current_pixel),
        .rd_en(line_rd_en),
        .rd_addr(line_addr),
        .rd_data(line1_data)
    );

    // Second line buffer: row before the previous row
    line_buffer line2 (
        .clk(clk),
        .rst(rst),
        .wr_en(line_wr_en),
        .wr_addr(line_addr),
        .wr_data(middle_pixel),
        .rd_en(line_rd_en),
        .rd_addr(line_addr),
        .rd_data(line2_data)
    );

    always @(posedge clk) begin
        if (rst) begin
            state <= WAIT_INPUT;

            current_pixel <= 8'd0;
            saved_row <= 7'd0;
            saved_col <= 7'd0;

            top_pixel <= 8'd0;
            middle_pixel <= 8'd0;

            p00 <= 8'd0;
            p01 <= 8'd0;
            p02 <= 8'd0;

            p10 <= 8'd0;
            p11 <= 8'd0;
            p12 <= 8'd0;

            p20 <= 8'd0;
            p21 <= 8'd0;
            p22 <= 8'd0;

            window_row <= 7'd0;
            window_col <= 7'd0;
            window_valid <= 1'b0;
        end
        else begin
            window_valid <= 1'b0;

            case (state)

                WAIT_INPUT: begin
                    if (pixel_valid) begin
                        current_pixel <= pixel_in;
                        saved_row <= stream_row;
                        saved_col <= stream_col;

                        state <= READ;
                    end
                end

                READ: begin
                    // Line buffers perform synchronous reads
                    state <= CAPTURE;
                end

                CAPTURE: begin
                    // Save the old contents before overwriting them
                    middle_pixel <= line1_data;
                    top_pixel <= line2_data;

                    state <= WRITE;
                end

                WRITE: begin
                    // Shift the top row horizontally
                    p00 <= p01;
                    p01 <= p02;
                    p02 <= top_pixel;

                    // Shift the middle row horizontally
                    p10 <= p11;
                    p11 <= p12;
                    p12 <= middle_pixel;

                    // Shift the current row horizontally
                    p20 <= p21;
                    p21 <= p22;
                    p22 <= current_pixel;

                    // A complete window is available from this position
                    if ((saved_row >= 7'd2) &&
                        (saved_row <= 7'd65) &&
                        (saved_col >= 7'd2) &&
                        (saved_col <= 7'd65)) begin

                        window_row <= saved_row - 7'd2;
                        window_col <= saved_col - 7'd2;
                        window_valid <= 1'b1;
                    end

                    state <= WAIT_INPUT;
                end

                default: begin
                    state <= WAIT_INPUT;
                end

            endcase
        end
    end

endmodule

