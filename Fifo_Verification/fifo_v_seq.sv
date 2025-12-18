// ============================================================================
// FIFO Virtual Sequence Class
// ============================================================================
// This virtual sequence runs on the virtual sequencer and coordinates the
// execution of multiple sub-sequences across different agent sequencers.
// It provides a high-level test scenario orchestration mechanism.
// ============================================================================

class fifo_v_seq extends uvm_sequence;

    `uvm_object_utils(fifo_v_seq)
    // Declare p_sequencer with the correct virtual sequencer type
    `uvm_declare_p_sequencer(fifo_v_seqr)

    // Handle to the main FIFO sequence
    fifo_seq1 seq1;

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the virtual sequence
    // @param name - Name identifier for this sequence
    function new(string name = "fifo_v_seq");
        super.new(name);
    endfunction

    // ------------------------------------------------------------------------
    // Main Body Task
    // ------------------------------------------------------------------------
    // Orchestrates the execution of sub-sequences:
    // - Creates fifo_seq1 instance
    // - Starts it on the agent sequencer through virtual sequencer
    task body();

        // Create the FIFO sequence instance
        seq1 = fifo_seq1::type_id::create("seq1");

        // Start sequence on the agent's sequencer (accessed via virtual sequencer)
        seq1.start(p_sequencer.v_seqr_A);

    endtask

endclass