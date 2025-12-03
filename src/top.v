

module top(
    output wire[3:0] vga_r,
    output wire[3:0] vga_g,
    output wire[3:0] vga_b,
    output wire vga_vs,
    output wire vga_hs,

    input wire sys_clk
);

    //clock divider
    wire vga_clk;
    vga_pll pll (
        .inclk0 (sys_clk),
        .c0     (vga_clk)
    );


    vga_gen v(
        .clk(vga_clk),
        .hsync(vga_hs),
        .vsync(vga_vs),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b),
    );


endmodule





///////////////////
/*
--VGA Timing
--Horizontal :
--                ______________                 _____________
--               |              |               |
--_______________|  VIDEO       |_______________|  VIDEO (next line)

--___________   _____________________   ______________________
--           |_|                     |_|
--            B <-C-><----D----><-E->
--           <------------A--------->
--The Unit used below are pixels;  
--  B->Sync_cycle                   :H_sync_cycle
--  C->Back_porch                   :hori_back
--  D->Visable Area
--  E->Front porch                  :hori_front
--  A->horizontal line total length :hori_line
--Vertical :
--               ______________                 _____________
--              |              |               |          
--______________|  VIDEO       |_______________|  VIDEO (next frame)
--
--__________   _____________________   ______________________
--          |_|                     |_|
--           P <-Q-><----R----><-S->
--          <-----------O---------->
--The Unit used below are horizontal lines;  
--  P->Sync_cycle                   :V_sync_cycle
--  Q->Back_porch                   :vert_back
--  R->Visable Area
--  S->Front porch                  :vert_front
--  O->vertical line total length :vert_line
*/

module vga_gen(
    input wire reset,
    input wire clk,
    output reg hsync,
    output reg vsync,

    output reg[3:0] vga_r,
    output reg[3:0] vga_g,
    output reg[3:0] vga_b
);


//parameter 640x480
parameter hori_line  = 800;                           
parameter vert_line  = 525;
parameter hori_limit = hori_line - 1;
parameter vert_limit = vert_line - 1;

parameter hori_back  = 144;
parameter vert_back  = 34;
parameter hori_front = 16;
parameter vert_front = 11;

parameter h_sync_cycle = 96;
parameter v_sync_cycle = 2;



// horizontal counter
reg [10:0] h_cnt;
always @(negedge clk)
    if (h_cnt == hori_limit) h_cnt <= 11'd0;
    else h_cnt <= h_cnt + 1;

// vertical counter
reg [9:0]  v_cnt;
always @(negedge clk) if (h_cnt == hori_limit)
    if (v_cnt == vert_limit) v_cnt <= 10'd0;
    else v_cnt <= v_cnt + 1;


// draw region generator
wire hori_valid = (h_cnt<(hori_line-hori_front) && h_cnt>=hori_back);
wire vert_valid = (v_cnt<(vert_line-vert_front) && v_cnt>=vert_back);
wire draw = hori_valid && vert_valid;

// sync pulse generator
always @(negedge clk)
begin
  hsync   <= ~(h_cnt < h_sync_cycle);
  vsync   <= ~(v_cnt < v_sync_cycle);
end


// color signal generator
wire[3:0] signal_r, signal_g, signal_b;
vga_mem m(
    .h_addr(h_cnt - hori_back),
    .v_addr(v_cnt - vert_back),
    .signal_r(signal_r),
    .signal_g(signal_g),
    .signal_b(signal_b),
);

always @(negedge clk)
begin
    vga_r <= draw ? signal_r : 4'b0000;
    vga_g <= draw ? signal_g : 4'b0000;
    vga_b <= draw ? signal_b : 4'b0000;
end


endmodule



module vga_mem(
    input wire[10:0] h_addr,
    input wire[9:0]  v_addr,

    output wire[3:0] signal_r,
    output wire[3:0] signal_g,
    output wire[3:0] signal_b
);
    parameter width  = 160;
    parameter height = 120;

    wire[24:0] addr = (h_addr >> 2) + ((v_addr >> 2) * width);

    reg[11:0] mem[width * height];
    initial $readmemb("D:/ProjekteVerilog/VGATest/img.hex", mem);

    assign signal_r = mem[addr][3:0];
    assign signal_g = mem[addr][7:4];
    assign signal_b = mem[addr][11:8];


endmodule










