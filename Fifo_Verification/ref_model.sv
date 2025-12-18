// ============================================================================
// FIFO Reference Model Class
// ============================================================================
// This class implements the golden/expected behavior of the FIFO.
// It maintains a software model of the FIFO using a queue and generates
// expected output transactions for comparison with actual DUT outputs.
// The reference model processes input transactions and produces expected
// results including data output, full, and empty flags.
// ============================================================================

class ref_model_fifo extends uvm_component;
    `uvm_component_utils(ref_model_fifo)

    // Internal FIFO storage using SystemVerilog queue
    bit [15:0] fifo_queue[$];

    // FIFO configuration parameters
    int fifo_depth = 8;        // Maximum FIFO capacity
    int reg_value = 0;         // Output register to match DUT behavior

    // Analysis port for broadcasting expected transactions
    uvm_analysis_port#(fifo_seq_item) ap_out;

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the reference model
    // @param name   - Instance name of the reference model
    // @param parent - Parent component in the UVM hierarchy
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // ------------------------------------------------------------------------
    // Build Phase
    // ------------------------------------------------------------------------
    // Creates the analysis port for expected transaction output
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_out = new("ap_out", this);
    endfunction

    // ------------------------------------------------------------------------
    // Write Input Function
    // ------------------------------------------------------------------------
    // Processes input transactions and generates expected output:
    // 1. Handles read operations (pop from queue if not empty)
    // 2. Handles write operations (push to queue if not full)
    // 3. Updates full/empty flags based on queue state
    // 4. Broadcasts expected transaction via analysis port
    // @param tr - Input transaction to process
    function void write_input(fifo_seq_item tr);
        fifo_seq_item exp;
        exp = fifo_seq_item::type_id::create("exp");

        // Debug information: display current queue state
        `uvm_info("REF_MODEL", $sformatf("queue data :%p " , fifo_queue), UVM_MEDIUM);
        `uvm_info("REF_MODEL", $sformatf("reg value :%0d " , reg_value), UVM_MEDIUM);

        // Copy input transaction to expected transaction
        exp.copy(tr);

        // Initialize output with current register value (models output register)
        exp.dout = reg_value;

        // Process read operation if enabled
        if(exp.r_enb)
            begin
                if(fifo_queue.size() == 0)
                    begin
                        // Cannot read from empty FIFO - maintain current output
                        `uvm_info("REF_MODEL", "READ Operation: FIFO is EMPTY, Read operation ignored", UVM_MEDIUM)
                    end
                else begin
                    // Read data from front of queue
                    exp.dout = fifo_queue.pop_front();
                    `uvm_info("REF_MODEL", $sformatf("READ Operation: Data %0d read from FIFO", exp.dout), UVM_MEDIUM)
                end
            end

        // Process write operation if enabled
        if(exp.w_enb)
            begin
                if(fifo_queue.size() < fifo_depth)
                    begin
                        // Write data to back of queue
                        fifo_queue.push_back(exp.din);
                        `uvm_info("REF_MODEL", $sformatf("WRITE Operation: Data %0d written to FIFO", exp.din), UVM_MEDIUM)
                    end
                else begin
                    // Cannot write to full FIFO - data is lost
                    `uvm_info("REF_MODEL", "WRITE Operation: FIFO is FULL, Write operation ignored", UVM_MEDIUM)
                end

            end

        // Update status flags based on current queue state
        exp.full = (fifo_queue.size() == fifo_depth) ? 1'b1 : 1'b0;  // Full when at max capacity
        exp.empty = (fifo_queue.size() == 0) ? 1'b1 : 1'b0;          // Empty when no data

        // Update output register for next cycle
        reg_value = exp.dout;

        // Broadcast expected transaction to scoreboard
        ap_out.write(exp);

    endfunction



endclass