// ============================================================================
// FIFO Monitor Class
// ============================================================================
// This class observes the DUT interface and collects transaction information.
// It can operate in two modes:
//   - INPUT_MONITOR:  Monitors input signals (w_enb, r_enb, din)
//   - OUTPUT_MONITOR: Monitors output signals (dout, full, empty)
// Captured transactions are broadcast via analysis port to other components.
// ============================================================================

class fifo_monitor extends uvm_monitor;

    // Virtual interface handle to observe DUT signals
    virtual fifo_inf vif;

    // Analysis port for broadcasting observed transactions
    uvm_analysis_port#(fifo_seq_item) ap;

    // Monitor operation mode (INPUT or OUTPUT monitoring)
    monitor_type_e mon_type = INPUT_MONITOR;

    // Factory registration with field macro for mon_type
    `uvm_component_utils_begin(fifo_monitor)
        `uvm_field_enum(monitor_type_e, mon_type, UVM_ALL_ON)
    `uvm_component_utils_end

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the monitor component
    // @param name   - Instance name of the monitor
    // @param parent - Parent component in the UVM hierarchy
    function new(string name = "fifo_monitor", uvm_component parent);
        super.new(name,parent);
    endfunction
    
    // ------------------------------------------------------------------------
    // Build Phase
    // ------------------------------------------------------------------------
    // Creates the analysis port and retrieves configuration settings:
    // - Virtual interface from config database
    // - Monitor type (INPUT or OUTPUT)
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Create analysis port for broadcasting transactions
        ap=new("monitor_ap",this);

        // Retrieve virtual interface - fatal error if not found
        if(!uvm_config_db#(virtual fifo_inf)::get(this,"","fifo_inf", vif))
            begin
                `uvm_fatal("Monitor", "Failed to fetch Virtual interface")
            end

        // Retrieve monitor type - defaults to INPUT_MONITOR if not configured
        if(!uvm_config_db#(monitor_type_e)::get(this,"","monitor_type", mon_type)) begin
            `uvm_info("Monitor", "Defaulting monitor type to INPUT_MONITOR", UVM_MEDIUM)
        end

    endfunction

    // ------------------------------------------------------------------------
    // Run Phase
    // ------------------------------------------------------------------------
    // Continuously monitors the DUT interface:
    // - Samples signals on every clock edge
    // - Creates transaction items based on monitor type
    // - Broadcasts transactions via analysis port
    task run_phase(uvm_phase phase);
        fifo_seq_item tr;

        forever begin
            // Wait for clock edge to sample interface signals
            @(posedge vif.clk);

            // Create new transaction item
            tr = fifo_seq_item::type_id::create("tr");

            // Collect signals based on monitor type
            if(mon_type == INPUT_MONITOR) begin
                // Monitor input side: stimulus signals
                tr.w_enb = vif.w_enb ;
                tr.r_enb = vif.r_enb ;
                tr.din   = vif.din   ;
                `uvm_info("Monitor", $sformatf("Monitored Input - w_enb: %0b, r_enb: %0b, din: %0d", tr.w_enb, tr.r_enb, tr.din), UVM_MEDIUM)
            end
            else if(mon_type == OUTPUT_MONITOR) begin
                // Monitor output side: DUT response signals
                tr.dout  = vif.dout  ;
                tr.full  = vif.full  ;
                tr.empty = vif.empty ;
                `uvm_info("Monitor", $sformatf("Monitored Output - dout: %0d, full: %0b, empty: %0b", tr.dout, tr.full, tr.empty), UVM_MEDIUM)
            end
            else begin
                `uvm_error("Monitor", "Unknown monitor type specified")
            end

            // Broadcast transaction to subscribers (scoreboard, coverage, etc.)
            ap.write(tr);
        end

    endtask

endclass