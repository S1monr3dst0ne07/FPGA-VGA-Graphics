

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




module spi_receiver(
    input wire clk,
    input wire sck,
    input wire dat,
    input wire rst,

    output wire[31:0] frame,
    output wire go
);
    //clock domain-crossing stabilizer
    reg[9:0] sync = 10'd0;
    always @(posedge clk)
        sync <= {sync[8:0], sck};
    
    reg sck_stabil = 1'd0;
    always @(posedge clk)
        /**/ if (sync ==  10'd0) sck_stabil <= 1'd0;
        else if (sync == ~10'd0) sck_stabil <= 1'd1;

    //edge detector
    reg sck_old = 1'd0;
    always @(posedge clk)
        sck_old <= sck_stabil;
    
    wire sck_edge = (sck_stabil & ~sck_old);


    //frame receiver
    reg[31:0] frame_content = 0;
    reg[4:0]  frame_index   = 0;
    wire      frame_done    = (frame_index == 31) && sck_edge;
    always @(posedge clk) if (sck_edge)
    begin
        //advance frame index
        if (rst) frame_index <= 0;
        else     frame_index <= frame_index + 1;

        //sample read bit
        frame_content[frame_index] <= dat;
    end

    assign frame = frame_content;
    assign go = frame_done;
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
    input wire clk,

    //updating
    input wire[15:0] addr,
    input wire[11:0] pixel,
    input wire update_enable,

    //signals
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
    .clk(clk),
    .signal_h(h_cnt - hori_back),
    .signal_v(v_cnt - vert_back),
    .signal_r(signal_r),
    .signal_g(signal_g),
    .signal_b(signal_b),

    .addr(addr),
    .pixel(pixel),
    .update_enable(update_enable)
);

always @(negedge clk)
begin
    vga_r <= draw ? signal_r : 4'b0000;
    vga_g <= draw ? signal_g : 4'b0000;
    vga_b <= draw ? signal_b : 4'b0000;
end


endmodule





module vga_mem(

    input wire clk,

    //updates
    input wire[15:0] addr,
    input wire[11:0] pixel,
    input wire update_enable,

    //signal generation
    input wire[10:0] signal_h,
    input wire[9:0]  signal_v,
    output reg[3:0] signal_r,
    output reg[3:0] signal_g,
    output reg[3:0] signal_b
);
    parameter div    = 2;
    parameter width  = 640 >> div;
    parameter height = 480 >> div;

    //ram
    (* ramstyle = "M9K" *) reg[11:0] mem[width * height];

    //signal generator
    wire[15:0] signal_addr = 
         (signal_h >> div) + 
        ((signal_v >> div) * width);

    //updating
    always @(posedge clk)
    begin
        if (update_enable)
            mem[addr] <= pixel;
        else
            {
                signal_b, 
                signal_g, 
                signal_r
            } <=  mem[signal_addr];
    end


endmodule










