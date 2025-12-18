`include "fifo_inf.sv"

module fifo_tb_top;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import fifo_pkg::*;

    // Clock and Reset Signals
    logic clk = 0 ;
    logic rst = 0 ;
    // Virtual Interface
    fifo_inf vif(clk, rst);

    always #5 clk = ~clk; // 10 time unit clock period
    
    sync_fifo fifo_inst (
        .clk(clk),
        .reset(rst),
        .w_enb(vif.w_enb),
        .r_enb(vif.r_enb),
        .din(vif.din),
        .dout(vif.dout),
        .full(vif.full),
        .empty(vif.empty)
    );

    initial begin
        rst = 1;
        #15;
        rst = 0;
    end

    initial begin
        uvm_config_db#(virtual fifo_inf)::set(null, "uvm_test_top", "fifo_inf", vif);
        run_test("fifo_test");
    end
    
endmodule