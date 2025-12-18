class fifo_driver extends uvm_driver#(fifo_seq_item);
    `uvm_component_utils(fifo_driver)
    virtual fifo_inf vif;

    function new(string name = "fifo_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual fifo_inf)::get(this,"", "fifo_inf", vif))
            begin
                `uvm_error("Driver", "Failed to fetch Virtual interface")
            end
    endfunction

    task run_phase(uvm_phase phase);
    fifo_seq_item req;
    forever begin
        seq_item_port.get_next_item(req);
        @(posedge vif.clk);
        vif.w_enb <= req.w_enb;
        vif.r_enb <= req.r_enb;
        vif.din   <= req.din;
        seq_item_port.item_done();
    end

    endtask

endclass