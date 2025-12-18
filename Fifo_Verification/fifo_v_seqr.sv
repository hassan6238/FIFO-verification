// ============================================================================
// FIFO Virtual Sequencer Class
// ============================================================================
// This virtual sequencer provides a centralized point to coordinate and
// orchestrate multiple agent sequencers in the environment. It enables
// virtual sequences to control multiple sequencers simultaneously for
// complex test scenarios.
// ============================================================================

class fifo_v_seqr extends uvm_sequencer;
    `uvm_component_utils(fifo_v_seqr)

    // Handle to the agent's sequencer for coordinated control
    fifo_seqr v_seqr_A;

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the virtual sequencer
    // @param name   - Instance name of the virtual sequencer
    // @param parent - Parent component in the UVM hierarchy
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


endclass