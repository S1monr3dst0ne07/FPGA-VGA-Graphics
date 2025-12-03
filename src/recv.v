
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



