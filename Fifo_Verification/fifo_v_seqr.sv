class fifo_v_seqr extends uvm_sequencer;
    `uvm_component_utils(fifo_v_seqr)
    
    fifo_seqr v_seqr_A;
    
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


endclass