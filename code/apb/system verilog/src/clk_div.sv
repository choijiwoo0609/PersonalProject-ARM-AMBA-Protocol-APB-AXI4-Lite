`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/07 16:59:21
// Design Name: 
// Module Name: clk_div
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


module clk_div #(
    parameter MAIN_FREQ = 100_000_000,
    parameter FREQ = 1
) (
    input  logic clk,
    input  logic rst,
    output logic o_clk 
);

    localparam CLK_COUNT = MAIN_FREQ / FREQ;

    logic [$clog2(CLK_COUNT)-1:0] div_count;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            div_count <= 0;
            o_clk <= 1'b0;
        end else begin
            if (div_count == CLK_COUNT-1) begin
                div_count <= 0;
                o_clk <= 1'b1;
            end else begin
                div_count <= div_count + 1;
                o_clk <= 1'b0;
            end
        end
    end
endmodule
