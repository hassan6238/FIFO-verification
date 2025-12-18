// ============================================================================
// Analysis Import Macro Declarations
// ============================================================================
// Declare custom suffixes for multiple analysis imports to allow the
// scoreboard to receive transactions from different sources (input monitor,
// output monitor, and reference model)
`uvm_analysis_imp_decl(_input)
`uvm_analysis_imp_decl(_output)
`uvm_analysis_imp_decl(_exp)

// ============================================================================
// FIFO Scoreboard Class
// ============================================================================
// The scoreboard compares actual DUT output with expected output from the
// reference model to verify correctness. It receives:
// - Input transactions from the input monitor
// - Output transactions from the output monitor (actual DUT behavior)
// - Expected transactions from the reference model (golden reference)
// ============================================================================

class fifo_sb extends uvm_scoreboard;

    // Analysis import ports for receiving transactions from different sources
    uvm_analysis_imp_input#(fifo_seq_item , fifo_sb) ap_in;    // From input monitor
    uvm_analysis_imp_output#(fifo_seq_item , fifo_sb) ap_out;  // From output monitor (actual)
    uvm_analysis_imp_exp#(fifo_seq_item , fifo_sb) ap_exp;     // From reference model (expected)

    // Verification statistics
    int passed = 0;  // Count of matching comparisons
    int failed = 0;  // Count of mismatched comparisons

    // Reference model instance for generating expected results
    ref_model_fifo ref_model;

    // Queue to store expected transactions for comparison
    fifo_seq_item exp_queue[$];

    int rd_reg = 1;  // Read register state

    `uvm_component_utils(fifo_sb)

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the scoreboard component
    // @param name   - Instance name of the scoreboard
    // @param parent - Parent component in the UVM hierarchy
    function new( string name = "fifo_sb" , uvm_component parent);
        super.new(name, parent);
    endfunction
    
    // ------------------------------------------------------------------------
    // Build Phase
    // ------------------------------------------------------------------------
    // Creates the reference model and all analysis import ports
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Create reference model instance
        ref_model  = ref_model_fifo::type_id::create("ref_model", this);
        // Create analysis import ports
        ap_in  = new ("ap_in"  , this);  // For input monitor transactions
        ap_out = new ("ap_out" , this);  // For output monitor transactions (actual)
        ap_exp = new ("ap_exp" , this);  // For expected transactions
    endfunction

    // ------------------------------------------------------------------------
    // Connect Phase
    // ------------------------------------------------------------------------
    // Connects the reference model's output to the expected transaction port
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Connect reference model output to expected transaction port
        ref_model.ap_out.connect(ap_exp);
    endfunction

    // ------------------------------------------------------------------------
    // Write Expected Function
    // ------------------------------------------------------------------------
    // Receives expected transactions from the reference model and stores
    // them in a queue for later comparison with actual outputs
    // @param tr - Expected transaction from reference model
    function void write_exp(fifo_seq_item tr);
        `uvm_info("SCOREBOARD", $sformatf("Received Expected: %s", tr.sprint()), UVM_MEDIUM)
        // Queue expected transaction for comparison
        exp_queue.push_back(tr);

    endfunction

    // ------------------------------------------------------------------------
    // Write Input Function
    // ------------------------------------------------------------------------
    // Receives input transactions from the input monitor and forwards them
    // to the reference model for processing
    // @param tr - Input transaction from input monitor
    function void write_input(fifo_seq_item tr);
        `uvm_info("SCOREBOARD", $sformatf("Received Input: %s", tr.sprint()), UVM_MEDIUM)
        // Forward input to reference model to generate expected output
        ref_model.write_input(tr);
    endfunction

    // ------------------------------------------------------------------------
    // Write Output Function
    // ------------------------------------------------------------------------
    // Receives actual output transactions from the output monitor and
    // compares them with expected transactions from the queue.
    // Updates pass/fail statistics based on comparison results.
    // @param tr - Actual output transaction from output monitor
    function void write_output(fifo_seq_item tr);
        fifo_seq_item exp;
        `uvm_info("SCOREBOARD", $sformatf("Recieved output: %s", tr.sprint()), UVM_MEDIUM)

        // Check if expected transaction is available
        if(exp_queue.size() == 0  ) begin
            return;  // No expected transaction yet, skip comparison
        end

        // Get expected transaction from queue
        exp = exp_queue.pop_front();

        // Compare actual with expected
        if( tr.compare(exp))
            begin
                // Comparison passed
                passed++;
                `uvm_info("SCOREBOARD", "PASS: Match!", UVM_LOW)
            end
        else begin
            // Comparison failed - report mismatch
            failed++;
            `uvm_error("SCOREBOARD", $sformatf("FAIL: Mismatch!\nExpected: %s\nActual: %s", exp.sprint(), tr.sprint()))
        end
    endfunction

    // ------------------------------------------------------------------------
    // Report Phase
    // ------------------------------------------------------------------------
    // Displays final verification statistics at end of simulation
    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD", $sformatf("Results: Passed=%0d, Failed=%0d", passed, failed), UVM_MEDIUM)
    endfunction

endclass