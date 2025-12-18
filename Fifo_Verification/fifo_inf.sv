interface fifo_inf(input logic clk, input logic rst);
    
    logic w_enb;
    logic r_enb;
    logic [15:0] din;
    logic [15:0] dout;
    logic full;
    logic empty;
    
endinterface