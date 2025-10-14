`timescale 1ns / 1ps

//module RAM (
//    input  logic        clk,
//    input  logic        we,
//    input  logic [31:0] addr,
//    input  logic [31:0] wData,
//    output logic [31:0] rData
//);
//    logic [31:0] mem[0:2**4-1]; // 0x00 ~ 0x0f => 0x10 * 4 => 0x40
//
//    always_ff @( posedge clk ) begin
//        if (we) mem[addr[31:2]] <= wData;
//    end
//
//    assign rData = mem[addr[31:2]];
//endmodule

module RAM (
    input  logic        PCLK,
    input  logic        PRESET,
    // APB Interface Signals
    input  logic [11:0] PADDR,    // <= (수정) [31:0] PADDR,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic [31:0] PWDATA,
    input  logic        PSEL,
    output logic [31:0] PRDATA,
    output logic        PREADY
);

    logic [31:0] mem [0:2**10-1];       // 0x0000 ~ 0x0fff

    always_ff @(posedge PCLK) begin
        PREADY <= 1'b0;
        if(PENABLE && PSEL) begin
            PREADY <= 1'b1;
            if(PWRITE) begin
                mem[PADDR[11:2]] <= PWDATA;
            end else begin
                PRDATA <= mem[PADDR[11:2]];
            end
        end
    end

    //assign PRDATA = (PSEL && !PWRITE) ? mem[PADDR[31:2]] : 32'h0;

    
endmodule