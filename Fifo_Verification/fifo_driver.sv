// ============================================================================
// FIFO Driver Class
// ============================================================================
// This class receives sequence items from the sequencer and drives them
// onto the DUT interface. It converts transaction-level operations into
// pin-level activity synchronized with the clock.
// ============================================================================

class fifo_driver extends uvm_driver#(fifo_seq_item);
    `uvm_component_utils(fifo_driver)

    // Virtual interface handle to connect to DUT signals
    virtual fifo_inf vif;

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the driver component
    // @param name   - Instance name of the driver
    // @param parent - Parent component in the UVM hierarchy
    function new(string name = "fifo_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    // ------------------------------------------------------------------------
    // Build Phase
    // ------------------------------------------------------------------------
    // Retrieves the virtual interface from the configuration database
    // Reports an error if the interface is not found
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual fifo_inf)::get(this,"", "fifo_inf", vif))
            begin
                `uvm_error("Driver", "Failed to fetch Virtual interface")
            end
    endfunction

    // ------------------------------------------------------------------------
    // Run Phase
    // ------------------------------------------------------------------------
    // Main driver execution loop:
    // 1. Get sequence item from sequencer
    // 2. Wait for clock edge
    // 3. Drive signals onto the interface
    // 4. Signal item completion to sequencer
    task run_phase(uvm_phase phase);
    fifo_seq_item req;
    forever begin
        // Request next transaction from sequencer
        seq_item_port.get_next_item(req);

        // Synchronize with clock before driving
        @(posedge vif.clk);

        // Drive transaction signals onto DUT interface
        vif.w_enb <= req.w_enb;  // Drive write enable
        vif.r_enb <= req.r_enb;  // Drive read enable
        vif.din   <= req.din;    // Drive data input

        // Notify sequencer that item has been processed
        seq_item_port.item_done();
    end

    endtask

endclass