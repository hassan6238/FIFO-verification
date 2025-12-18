class fifo_v_seq extends uvm_sequence;
    
    `uvm_object_utils(fifo_v_seq)
    `uvm_declare_p_sequencer(fifo_v_seqr)

    fifo_seq1 seq1;

    function new(string name = "fifo_v_seq");
        super.new(name);
    endfunction

    task body();

        seq1 = fifo_seq1::type_id::create("seq1");

        seq1.start(p_sequencer.v_seqr_A);

    endtask

endclass