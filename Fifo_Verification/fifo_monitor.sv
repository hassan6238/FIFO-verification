class fifo_monitor extends uvm_monitor;
    
    virtual fifo_inf vif;
    uvm_analysis_port#(fifo_seq_item) ap;
    monitor_type_e mon_type = INPUT_MONITOR;

    `uvm_component_utils_begin(fifo_monitor)
        `uvm_field_enum(monitor_type_e, mon_type, UVM_ALL_ON)
    `uvm_component_utils_end

    function new(string name = "fifo_monitor", uvm_component parent);
        super.new(name,parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap=new("monitor_ap",this);
        if(!uvm_config_db#(virtual fifo_inf)::get(this,"","fifo_inf", vif))
            begin
                `uvm_fatal("Monitor", "Failed to fetch Virtual interface")
            end
        if(!uvm_config_db#(monitor_type_e)::get(this,"","monitor_type", mon_type)) begin
            `uvm_info("Monitor", "Defaulting monitor type to INPUT_MONITOR", UVM_MEDIUM)
        end

    endfunction

    task run_phase(uvm_phase phase);
        fifo_seq_item tr;

        forever begin
            @(posedge vif.clk);
            tr = fifo_seq_item::type_id::create("tr");
            if(mon_type == INPUT_MONITOR) begin
                tr.w_enb = vif.w_enb ;
                tr.r_enb = vif.r_enb ;
                tr.din   = vif.din   ;
                `uvm_info("Monitor", $sformatf("Monitored Input - w_enb: %0b, r_enb: %0b, din: %0d", tr.w_enb, tr.r_enb, tr.din), UVM_MEDIUM)
            end
            else if(mon_type == OUTPUT_MONITOR) begin
                tr.dout  = vif.dout  ;
                tr.full  = vif.full  ;
                tr.empty = vif.empty ;
                `uvm_info("Monitor", $sformatf("Monitored Output - dout: %0d, full: %0b, empty: %0b", tr.dout, tr.full, tr.empty), UVM_MEDIUM)
            end
            else begin
                `uvm_error("Monitor", "Unknown monitor type specified")
            end
            ap.write(tr);
        end

    endtask

endclass