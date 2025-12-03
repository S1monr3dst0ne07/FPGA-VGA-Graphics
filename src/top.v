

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


    vga_controller v(
        .iRST_n(1'b1),
        .iVGA_CLK(vga_clk),
        .oBLANK_n(),
        .oHS(vga_hs),
        .oVS(vga_vs),
        .oVGA_R(vga_r),
        .oVGA_G(vga_g),
        .oVGA_B(vga_b),
    );


endmodule




module vga_controller(iRST_n,
                      iVGA_CLK,
                      oBLANK_n,
                      oHS,
                      oVS,
                      oVGA_B,
                      oVGA_G,
                      oVGA_R);
input iRST_n;
input iVGA_CLK;
output reg oBLANK_n;
output reg oHS;
output reg oVS;
output [3:0] oVGA_B;
output [3:0] oVGA_G;  
output [3:0] oVGA_R;                       
///////// ////                     
reg [18:0] ADDR ;
wire VGA_CLK_n;
wire [7:0] index;
wire [23:0] bgr_data_raw;
wire cBLANK_n,cHS,cVS,rst;
////
assign rst = ~iRST_n;

wire drawing;
vga_sync_gen LTM_ins (.vga_clk(iVGA_CLK),
                              .reset(rst),
                              .drawing(drawing),
                              .hsync(cHS),
                              .vsync(cVS)
										);

////Addresss generator
always@(posedge iVGA_CLK,negedge iRST_n)
begin
  if (!iRST_n)
     ADDR<=19'd0;
  else if (cBLANK_n==1'b1)
     ADDR<=ADDR+1;
	  else
	    ADDR<=19'd0;
end
										
reg [23:0] bgr_data;

parameter VIDEO_W	= 640;
parameter VIDEO_H	= 480;

always@(posedge iVGA_CLK)
begin
  if (~iRST_n)
  begin
     bgr_data<=24'h000000;
  end
    else
    begin
      if (0<ADDR && ADDR <= VIDEO_W/3)
					bgr_data <= {8'hff, 8'h00, 8'h00}; // blue
				else if (ADDR > VIDEO_W/3 && ADDR <= VIDEO_W*2/3)
					bgr_data <= {8'h00,8'hff, 8'h00};  // green
				else if(ADDR > VIDEO_W*2/3 && ADDR <=VIDEO_W)
					bgr_data <= {8'h00, 8'h00, 8'hff}; // red
				else bgr_data <= 24'h0000; 
 
    end
end

assign oVGA_R=drawing ? 4'b1111 : 4'b0000;
assign oVGA_G=drawing ? 4'b1111 : 4'b0000;
assign oVGA_B=drawing ? 4'b1111 : 4'b0000;
///////////////////
//////Delay the iHD, iVD,iDEN for one clock cycle;
reg mHS, mVS, mBLANK_n;
always@(posedge iVGA_CLK)
begin
  mHS<=cHS;
  mVS<=cVS;
  mBLANK_n<=cBLANK_n;
  oHS<=mHS;
  oVS<=mVS;
  oBLANK_n<=mBLANK_n;
end


////for signaltap ii/////////////
reg [18:0] H_Cont/*synthesis noprune*/;
always@(posedge iVGA_CLK,negedge iRST_n)
begin
  if (!iRST_n)
     H_Cont<=19'd0;
  else if (mHS==1'b1)
     H_Cont<=H_Cont+1;
	  else
	    H_Cont<=19'd0;
end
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

module vga_sync_gen(
    input wire reset,
    input wire vga_clk,
    output reg drawing,
    output reg hsync,
    output reg vsync,

    output wire[3:0] vga_r,
    output wire[3:0] vga_g,
    output wire[3:0] vga_b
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


reg [10:0] h_cnt;
reg [9:0]  v_cnt;
wire hori_valid;
wire vert_valid;
wire valid;

// horizontal counter
always @(negedge vga_clk)
    if (h_cnt == hori_limit) h_cnt <= 11'd0;
    else h_cnt <= h_cnt + 1;

// vertical counter
always @(negedge vga_clk) if (h_cnt == hori_limit)
    if (v_cnt == vert_limit) v_cnt <= 10'd0;
    else v_cnt <= v_cnt + 1;



assign hori_valid = (h_cnt<(hori_line-hori_front) && h_cnt>=hori_back);
assign vert_valid = (v_cnt<(vert_line-vert_front) && v_cnt>=vert_back);

assign valid = hori_valid && vert_valid;

// sync pulse generator
always@(negedge vga_clk)
begin
  hsync   <= ~(h_cnt < h_sync_cycle);
  vsync   <= ~(v_cnt < v_sync_cycle);
  drawing <= valid;
end

endmodule












