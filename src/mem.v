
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

