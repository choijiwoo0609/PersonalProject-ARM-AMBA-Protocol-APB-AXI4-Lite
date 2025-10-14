`timescale 1ns / 1ps

module tb_apb;

    // --------------------
    // Clock & Reset
    // --------------------
    reg PCLK;
    reg PRESET;

    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK; // 100 MHz
    end

    initial begin
        PRESET = 1;
        #20;
        PRESET = 0;
    end

    // --------------------
    // APB Master Signals
    // --------------------
    reg  [31:0] PADDR;
    reg  [31:0] PWDATA;
    reg         PWRITE;
    reg         PENABLE;

    // PSEL, PRDATA, PREADY 각각 따로 선언
    reg         PSEL0, PSEL1, PSEL2, PSEL3, PSEL4;
    wire [31:0] PRDATA0, PRDATA1, PRDATA2, PRDATA3, PRDATA4;
    wire        PREADY0, PREADY1, PREADY2, PREADY3, PREADY4;

    // Master에서 선택된 Slave 데이터/ready 선택
    wire [31:0] PRDATA = (PSEL0) ? PRDATA0 :
                          (PSEL1) ? PRDATA1 :
                          (PSEL2) ? PRDATA2 :
                          (PSEL3) ? PRDATA3 :
                          (PSEL4) ? PRDATA4 : 32'hDEAD_BEEF;

    wire        PREADY = (PSEL0) ? PREADY0 :
                          (PSEL1) ? PREADY1 :
                          (PSEL2) ? PREADY2 :
                          (PSEL3) ? PREADY3 :
                          (PSEL4) ? PREADY4 : 1'b0;

    // --------------------
    // Peripheral Outputs
    // --------------------
    logic [7:0] gpo_out;
    logic [7:0] gpi_in;
    //logic [7:0] gpio_in, gpio_out;
    wire [7:0] gpio_out;
    //reg [7:0] gpio_in;
    logic [7:0] fnd_font;
    logic [3:0] fnd_com;

    // --------------------
    // Slave_0 : RAM / 단순 모델
    // --------------------
    RAM U_RAM_SLAVE_0 (
        .PCLK(PCLK),
        .PRESET(PRESET),
        .PADDR(PADDR[11:0]),
        .PWRITE(PWRITE),
        .PENABLE(PENABLE),
        .PWDATA(PWDATA),
        .PSEL(PSEL0),
        .PRDATA(PRDATA0),
        .PREADY(PREADY0)
    );

    // --------------------
    // Slave_1 : GPO
    // --------------------
    GPO_Peripheral U_GPO (
        .PCLK(PCLK),
        .PRESET(PRESET),
        .PADDR(PADDR[2:0]),
        .PWRITE(PWRITE),
        .PENABLE(PENABLE),
        .PWDATA(PWDATA),
        .PSEL(PSEL1),
        .PRDATA(PRDATA1),
        .PREADY(PREADY1),
        .gpo(gpo_out)
    );

    // --------------------
    // Slave_2 : GPI
    // --------------------
    GPI_Peripheral U_GPI (
        .PCLK(PCLK),
        .PRESET(PRESET),
        .PADDR(PADDR[2:0]),
        .PWRITE(PWRITE),
        .PENABLE(PENABLE),
        .PWDATA(PWDATA),
        .PSEL(PSEL2),
        .PRDATA(PRDATA2),
        .PREADY(PREADY2),
        .gpi(gpi_in)
    );

    // --------------------
    // Slave_3 : GPIO
    // --------------------
    GPIO_Peripheral U_GPIO (
        .PCLK(PCLK),
        .PRESET(PRESET),
        .PADDR(PADDR[3:0]),
        .PWRITE(PWRITE),
        .PENABLE(PENABLE),
        .PWDATA(PWDATA),
        .PSEL(PSEL3),
        .PRDATA(PRDATA3),
        .PREADY(PREADY3),
        .gpio(gpio_out)
    );

    // --------------------
    // Slave_4 : FND
    // --------------------
    FND_Peripheral U_FND (
        .PCLK(PCLK),
        .PRESET(PRESET),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PWRITE(PWRITE),
        .PENABLE(PENABLE),
        .PSEL(PSEL4),
        .PRDATA(PRDATA4),
        .PREADY(PREADY4),
        .P_fnd_font(fnd_font),
        .P_fnd_com(fnd_com)
    );

    // --------------------
    // APB Write Task
    // --------------------
    task apb_write(input int sel, input [31:0] addr, input [31:0] data);
    begin
        @(posedge PCLK);
        PADDR   <= addr;
        PWDATA  <= data;
        PWRITE  <= 1;
        PENABLE <= 0;

        {PSEL0, PSEL1, PSEL2, PSEL3, PSEL4} <= 5'b0;
        case (sel)
            0: PSEL0 <= 1;
            1: PSEL1 <= 1;
            2: PSEL2 <= 1;
            3: PSEL3 <= 1;
            4: PSEL4 <= 1;
        endcase

        @(posedge PCLK);
        PENABLE <= 1;
        @(posedge PCLK);
        {PSEL0, PSEL1, PSEL2, PSEL3, PSEL4} <= 5'b0;
        PENABLE <= 0;
        PWRITE  <= 0;
        $display("WRITE SLAVE%d ADDR=%h DATA=%h", sel, addr, data);
    end
    endtask

    // --------------------
    // APB Read Task
    // --------------------
    task apb_read(input int sel, input [31:0] addr);
    begin
        @(posedge PCLK);
        PADDR   <= addr;
        PWRITE  <= 0;
        PENABLE <= 0;

        {PSEL0, PSEL1, PSEL2, PSEL3, PSEL4} <= 5'b0;
        case (sel)
            0: PSEL0 <= 1;
            1: PSEL1 <= 1;
            2: PSEL2 <= 1;
            3: PSEL3 <= 1;
            4: PSEL4 <= 1;
        endcase

        @(posedge PCLK);
        PENABLE <= 1;
        @(posedge PCLK);
        $display("READ  SLAVE%d ADDR=%h DATA=%h", sel, addr, PRDATA);
        {PSEL0, PSEL1, PSEL2, PSEL3, PSEL4} <= 5'b0;
        PENABLE <= 0;
    end
    endtask

    // --------------------
    // Test Sequence
    // --------------------
    initial begin
    @(negedge PRESET);

    // --------------------
    // Slave_0(RAM)
    // --------------------
    apb_write(0, 12'h000, 32'h1234_5678); // RAM 0번지
    apb_read (0, 12'h000);

    // --------------------
    // Slave_1(GPO)
    // --------------------
    apb_write(1, 12'h000, 32'hFF); // CR
    apb_write(1, 12'h004, 32'hAA); // ODR
    apb_read (1, 12'h004);

    // --------------------
    // Slave_2(GPI)
    // --------------------
    gpi_in = 8'h55;
    apb_read(2, 12'h000); // IDR 읽기

    // --------------------
    // Slave_3(GPIO)
    // --------------------
    apb_write(3, 12'h000, 32'hFF); // CR
    apb_write(3, 12'h008, 32'hCC); // ODR
    apb_read (3, 12'h008);

    // --------------------
    // Slave_4(FND)
    // --------------------
    apb_write(4, 32'h000, 32'd1234); // 표시할 숫자
    apb_read (4, 32'h000);

    #100 $finish;
end

endmodule
