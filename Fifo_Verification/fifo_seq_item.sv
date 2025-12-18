// ============================================================================
// FIFO Sequence Item Class
// ============================================================================
// This class defines the transaction object used in the FIFO verification
// environment. It contains all the signals that are driven to and monitored
// from the DUT (Design Under Test).
// ============================================================================

class fifo_seq_item extends uvm_sequence_item;

// ----------------------------------------------------------------------------
// Randomizable Input Signals (Driven by Driver)
// ----------------------------------------------------------------------------
rand bit w_enb;         // Write enable - enables writing data to FIFO
rand bit r_enb;         // Read enable - enables reading data from FIFO
rand bit [15:0] din;    // Data input - 16-bit data to be written to FIFO


// ----------------------------------------------------------------------------
// Output Signals (Monitored from DUT)
// ----------------------------------------------------------------------------
bit [15:0] dout;        // Data output - 16-bit data read from FIFO
bit empty;              // FIFO empty flag - indicates FIFO has no data
bit full;               // FIFO full flag - indicates FIFO is at max capacity

// ----------------------------------------------------------------------------
// UVM Factory Registration
// ----------------------------------------------------------------------------
// Register this class with UVM factory and enable automatic field operations
// (copy, compare, print, etc.) for all fields
// Note: Input signals use UVM_NOCOMPARE to exclude them from comparisons
`uvm_object_utils_begin(fifo_seq_item)
    `uvm_field_int(w_enb ,UVM_ALL_ON | UVM_NOCOMPARE)  // Exclude from compare
    `uvm_field_int(r_enb ,UVM_ALL_ON | UVM_NOCOMPARE)  // Exclude from compare
    `uvm_field_int(din   ,UVM_ALL_ON | UVM_NOCOMPARE)  // Exclude from compare
    `uvm_field_int(dout  ,UVM_ALL_ON)                  // Include in compare
    `uvm_field_int(empty ,UVM_ALL_ON)                  // Include in compare
    `uvm_field_int(full  ,UVM_ALL_ON)                  // Include in compare
`uvm_object_utils_end

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Creates a new instance of the sequence item
    function new(string name= " fifo_seq_item");
        super.new(name);
    endfunction

    // ------------------------------------------------------------------------
    // Constraint: Valid Enable Signals
    // ------------------------------------------------------------------------
    // Ensures that read and write operations don't occur simultaneously
    // This prevents potential race conditions and models typical FIFO behavior
    constraint valid_enables
    {
       w_enb != r_enb; // Either read OR write, but not both
    }

    // ------------------------------------------------------------------------
    // Constraint: Valid Data Range
    // ------------------------------------------------------------------------
    // Limits the input data to a specific range for controlled testing
    constraint valid_data {
        din inside {[0:15]}; // Data values restricted to 0-15
    }

endclass