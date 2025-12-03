

module top(
    output wire[3:0] vga_r,
    output wire[3:0] vga_g,
    output wire[3:0] vga_b,
    output wire vga_vs,
    output wire vga_hs,

    input wire spi_sck,
    input wire spi_dat,
    input wire spi_rst,

    input wire sys_clk
);

    //clock divider
    wire vga_clk;
    vga_pll pll (
        .inclk0 (sys_clk),
        .c0     (vga_clk)
    );

    //update signals
    reg[15:0] addr;
    reg[11:0] pixel;
    reg update_enable;

    vga_gen v(
        .clk(vga_clk),
        .hsync(vga_hs),
        .vsync(vga_vs),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b),

        .update_enable(update_enable),
        .addr(addr),
        .pixel(pixel)
    );


    wire[31:0] spi_frame;
    wire spi_go;
    spi_receiver s(
        .clk(vga_clk),
        .sck(spi_sck),
        .rst(spi_rst),
        .dat(spi_dat),
        .frame(spi_frame),
        .go(spi_go)
    );

    //interpreter
    always @(posedge vga_clk)
    begin
        update_enable <= 0;

        if (spi_go) case (spi_frame[3:0])
            4'b0000: /*no operation*/;
            4'b0001: begin
                update_enable <= 1;
                pixel <= spi_frame[15:4];
                addr  <= spi_frame[31:16];
            end
        endcase
    end



endmodule



