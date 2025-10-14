`timescale 1ns / 1ps

module GPO_Peripheral (
    // global signals
    input  logic        PCLK,
    input  logic        PRESET,
    //APB Interface Signals
    input  logic [ 2:0] PADDR,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic [31:0] PWDATA,
    input  logic        PSEL,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    // Test Signal
    output logic [ 7:0] gpo
);

logic [7:0] cr;
logic [7:0] odr;

APB_Slave_GPO U_APB_SLAVE_GPO_0 (
    .*
);

GPO U_GPO_0 (
    .*
);
endmodule



module APB_Slave_GPO (
    // Global Signals
    input  logic        PCLK,
    input  logic        PRESET,
    // APB Interface Signals        --> Slave 쪽과 연결되는 Interface.
    input  logic [ 2:0] PADDR,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic [31:0] PWDATA,
    input  logic        PSEL,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    // Internal Port
    output logic [ 7:0] cr,       // Control Register
    output logic [ 7:0] odr       // Output Data Register
);

    logic [31:0] slv_reg0, slv_reg1;  //, slv_reg2, slv_reg3;

    assign cr  = slv_reg0;
    assign odr = slv_reg1;

    always_ff @(posedge PCLK or posedge PRESET) begin
        if (PRESET) begin
            slv_reg0 <= 0;
            slv_reg1 <= 0;
        end else begin
            PREADY <= 1'b0;
            if (PSEL && PENABLE) begin
                PREADY <= 1'b1;
                if (PWRITE) begin           // Write 모드
                    case (PADDR[2])
                        2'd0: slv_reg0 <= PWDATA;
                        2'd1: slv_reg1 <= PWDATA;
                    endcase
                end else begin              // Read 모드
                    case (PADDR[2])
                        2'd0: PRDATA <= slv_reg0;
                        2'd1: PRDATA <= slv_reg1;
                    endcase
                end
            end
        end
    end
endmodule

module GPO (
    input  logic [7:0] cr,
    input  logic [7:0] odr,
    output logic [7:0] gpo
);

    genvar i;
    generate
        for(i = 0; i < 8; i++) begin
            assign gpo[i] = cr[i] ? odr[i] : 1'bz;
        end
    endgenerate
    //assign gpo[0] = cr[0] ? odr[0] : 1'bz;
    //assign gpo[1] = cr[1] ? odr[1] : 1'bz;
    //assign gpo[2] = cr[2] ? odr[2] : 1'bz;
    //assign gpo[3] = cr[3] ? odr[3] : 1'bz;
    //assign gpo[4] = cr[4] ? odr[4] : 1'bz;
    //assign gpo[5] = cr[5] ? odr[5] : 1'bz;
    //assign gpo[6] = cr[6] ? odr[6] : 1'bz;
    //assign gpo[7] = cr[7] ? odr[7] : 1'bz;

endmodule
