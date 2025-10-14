`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/07 16:59:21
// Design Name: 
// Module Name: counter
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


module counter #(
    parameter C_VALUE = 12345
) (
    input  logic                       clk,
    input  logic                       rst,
    output logic [$clog2(C_VALUE)-1:0] o_counter
);
    logic [$clog2(C_VALUE)-1:0] c_count;

    assign o_counter = c_count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            c_count <= 0;
        end else begin
            if (c_count == C_VALUE) begin
                c_count <= 0;
            end else begin
                c_count <= c_count + 1;
            end
        end
    end
endmodule
