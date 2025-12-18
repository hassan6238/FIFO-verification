class ref_model_fifo extends uvm_component;
    `uvm_component_utils(ref_model_fifo)

    bit [15:0] fifo_queue[$];
    int fifo_depth = 8;
    int reg_value = 0;
    uvm_analysis_port#(fifo_seq_item) ap_out;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_out = new("ap_out", this);
    endfunction

    function void write_input(fifo_seq_item tr);
        fifo_seq_item exp;
        exp = fifo_seq_item::type_id::create("exp");
    `uvm_info("REF_MODEL", $sformatf("queue data :%p " , fifo_queue), UVM_MEDIUM);
    `uvm_info("REF_MODEL", $sformatf("reg value :%0d " , reg_value), UVM_MEDIUM);
        exp.copy(tr);
        exp.dout = reg_value;
        if(exp.r_enb)
            begin
                if(fifo_queue.size() == 0)
                    begin
                        `uvm_info("REF_MODEL", "READ Operation: FIFO is EMPTY, Read operation ignored", UVM_MEDIUM)
                    end
                else begin
                    exp.dout = fifo_queue.pop_front();
                    `uvm_info("REF_MODEL", $sformatf("READ Operation: Data %0d read from FIFO", exp.dout), UVM_MEDIUM)
                end
            end
        if(exp.w_enb)
            begin
                if(fifo_queue.size() < fifo_depth)
                    begin
                        fifo_queue.push_back(exp.din);
                        `uvm_info("REF_MODEL", $sformatf("WRITE Operation: Data %0d written to FIFO", exp.din), UVM_MEDIUM)
                    end
                else begin
                    `uvm_info("REF_MODEL", "WRITE Operation: FIFO is FULL, Write operation ignored", UVM_MEDIUM)
                end
                
            end
        exp.full = (fifo_queue.size() == fifo_depth) ? 1'b1 : 1'b0;
        exp.empty = (fifo_queue.size() == 0) ? 1'b1 : 1'b0;
        reg_value = exp.dout;
        ap_out.write(exp);
    
    endfunction
    


endclass