`timescale 1ns / 1ps

module FND_Peripheral (
    // Global Singals
    input         PCLK,
    input         PRESET,
    // APB Interface Signals
    input  [31:0] PADDR,
    input  [31:0] PWDATA,
    input         PWRITE,
    input         PENABLE,
    input         PSEL,
    output [31:0] PRDATA,
    output        PREADY,
    // Output Port Signals
    output [ 7:0] P_fnd_font,
    output [ 3:0] P_fnd_com
);

localparam C_VALUE = 9999;

logic [$clog2(C_VALUE)-1:0] P_fnd_number;

APB_Slave_FND #(
    .C_VALUE(C_VALUE)
) U_APB_SLAVE_FND_0 (
    .PCLK(PCLK),
    .PRESET(PRESET),
    .PADDR(PADDR),
    .PWDATA(PWDATA),
    .PWRITE(PWRITE),
    .PENABLE(PENABLE),
    .PSEL(PSEL),
    .PRDATA(PRDATA),
    .PREADY(PREADY),
    .P_fnd_number(P_fnd_number)
);

fnd_cntl #(
    .C_VALUE(C_VALUE)
) U_FND_CNTL_0 (
    .clk(PCLK),
    .rst(PRESET),
    .number(P_fnd_number),
    .fnd_com(P_fnd_com),
    .fnd_font(P_fnd_font) 
);

endmodule



module APB_Slave_FND #(
    parameter C_VALUE = 9999
) (
    // Global Signals
    input  logic        PCLK,
    input  logic        PRESET,
    // APB Interface Signals
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    // Internal Interface Signals
    output logic [$clog2(C_VALUE)-1:0] P_fnd_number
);

    logic [$clog2(C_VALUE)-1:0] reg_number;        // FND에 표시할 값(최대 4자리)
    
    assign P_fnd_number = reg_number;

    always_ff @(posedge PCLK or posedge PRESET) begin
        if(PRESET) begin
            reg_number <= 0;
        end else begin
            PREADY <= 1'b0;
            if(PSEL && PENABLE) begin
                PREADY <= 1'b1;
                if(PWRITE) begin
                    case(PADDR[2])
                        1'd0 : reg_number <= PWDATA[15:0];
                        1'd1 : ;
                        default : reg_number <= 32'd0;
                    endcase
                end else begin      // read
                    case(PADDR[2])
                        1'd0 : PRDATA <= {16'd0, reg_number};
                        1'd1 : ;
                        default : PRDATA <= 32'd0;
                    endcase
                end
            end
        end
    end


endmodule

module fnd_cntl #(
    parameter C_VALUE = 9999
) (
    input  logic                       clk,
    input  logic                       rst,
    input  logic [$clog2(C_VALUE)-1:0] number,
    output logic [                3:0] fnd_com,
    output logic [                7:0] fnd_font
);

    logic w_tick_1khz;
    logic [1:0] w_counter;
    logic [3:0] digit_1000, digit_100, digit_10, digit_1;
    logic [3:0] w_bcd;

    clk_div #(
        .MAIN_FREQ(100_000_000),
        .FREQ(1000) 
    ) U_CLK_DIV_1 (
        .clk(clk),
        .rst(rst),
        .o_clk(w_tick_1khz) 
    );


    counter #(
        .C_VALUE(4)
    ) U_COUNTER_2BIT (
        .clk(w_tick_1khz),
        .rst(rst),
        .o_counter(w_counter)
    );

    // 2x4 decoder
    always_comb begin
        fnd_com = 4'b1111;
        case (w_counter)
            2'b00: fnd_com = 4'b1110;
            2'b01: fnd_com = 4'b1101;
            2'b10: fnd_com = 4'b1011;
            2'b11: fnd_com = 4'b0111;
            default : fnd_com = 4'b1111;
        endcase
    end

    // digit_split
    always_comb begin
        digit_1000 = number / 1000;
        digit_100 = number / 100 % 10;
        digit_10 = number / 10 % 10;
        digit_1 = number % 10;
    end

    // mux 4 to 1
    always_comb begin
        case (w_counter)
            2'b11: w_bcd = digit_1000;
            2'b10: w_bcd = digit_100;
            2'b01: w_bcd = digit_10;
            2'b00: w_bcd = digit_1;
        endcase
    end

    // bcd
    always_comb begin
        case (w_bcd)
            4'h00:   fnd_font = 8'hc0;
            4'h01:   fnd_font = 8'hf9;
            4'h02:   fnd_font = 8'ha4;
            4'h03:   fnd_font = 8'hb0;
            4'h04:   fnd_font = 8'h99;
            4'h05:   fnd_font = 8'h92;
            4'h06:   fnd_font = 8'h82;
            4'h07:   fnd_font = 8'hf8;
            4'h08:   fnd_font = 8'h80;
            4'h09:   fnd_font = 8'h90;
            default: fnd_font = 8'hff;
        endcase
    end
endmodule
