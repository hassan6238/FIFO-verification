// ============================================================================
// FIFO Sequencer Class
// ============================================================================
// This class is responsible for coordinating the execution of sequences.
// It acts as an arbiter between multiple sequences and sends sequence items
// to the driver through the sequencer-driver connection.
// Parameterized with fifo_seq_item transaction type.
// ============================================================================

class fifo_seqr extends uvm_sequencer#(fifo_seq_item);

    // UVM factory registration for this component
    `uvm_component_utils(fifo_seqr)

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the sequencer with a name and parent component
    // @param name   - Instance name of the sequencer
    // @param parent - Parent component in the UVM hierarchy
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass