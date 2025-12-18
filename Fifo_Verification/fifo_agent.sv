// ============================================================================
// FIFO Agent Class
// ============================================================================
// The agent encapsulates the driver, sequencer, and monitor components.
// It can operate in two modes:
//   - ACTIVE:  Includes driver and sequencer for stimulus generation
//   - PASSIVE: Only includes monitor for observation (no stimulus)
// The monitor type is configured based on the agent's active/passive mode.
// ============================================================================

class fifo_agent extends uvm_agent;

    `uvm_component_utils(fifo_agent)

    // Agent sub-components
    fifo_driver  m_driver;      // Drives stimulus to DUT (ACTIVE mode only)
    fifo_monitor m_monitor;     // Monitors DUT interface
    fifo_seqr    m_sequencer;   // Coordinates sequences (ACTIVE mode only)

    // Agent configuration
    uvm_active_passive_enum m_active_passive;  // Agent operating mode
    monitor_type_e m_monitor_type;             // Monitor configuration
    virtual fifo_inf vif;                      // Virtual interface handle

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the agent component
    // @param name   - Instance name of the agent
    // @param parent - Parent component in the UVM hierarchy
    function new(string name , uvm_component parent);
        super.new(name , parent);
    endfunction

    // ------------------------------------------------------------------------
    // Build Phase
    // ------------------------------------------------------------------------
    // Configures and creates agent components based on active/passive mode:
    // - ACTIVE:  Creates driver, sequencer, monitor (INPUT monitoring)
    // - PASSIVE: Creates only monitor (OUTPUT monitoring)
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Retrieve virtual interface from config database
        if(!uvm_config_db#(virtual fifo_inf)::get(this,"", "fifo_inf", vif))
            begin
                `uvm_fatal("Agent", "Failed to fetch Virtual interface")
            end

        // Propagate virtual interface to sub-components
        uvm_config_db#(virtual fifo_inf)::set(this, "m_driver", "fifo_inf", vif);
        uvm_config_db#(virtual fifo_inf)::set(this, "m_monitor", "fifo_inf", vif);

        // Determine agent mode - defaults to ACTIVE if not configured
        if(!uvm_config_db#(uvm_active_passive_enum)::get(this,"", "active_agent", m_active_passive)) begin
            m_active_passive = UVM_ACTIVE;
        end

        // Create components based on agent mode
        if(m_active_passive == UVM_ACTIVE) begin
            // ACTIVE: Create driver and sequencer for stimulus generation
            m_sequencer = fifo_seqr::type_id::create("m_sequencer", this);
            m_driver    = fifo_driver::type_id::create("m_driver", this);
            // Configure monitor to observe inputs (stimulus side)
            uvm_config_db#(monitor_type_e)::set(this, "m_monitor", "monitor_type", INPUT_MONITOR);

        end
        else begin
            // PASSIVE: No driver/sequencer, only monitor
            // Configure monitor to observe outputs (response side)
            uvm_config_db#(monitor_type_e)::set(this, "m_monitor", "monitor_type", OUTPUT_MONITOR);
        end

        // Create monitor (common to both modes)
        m_monitor   = fifo_monitor::type_id::create("m_monitor", this);
    endfunction

    // ------------------------------------------------------------------------
    // Connect Phase
    // ------------------------------------------------------------------------
    // Establishes connections between components:
    // - In ACTIVE mode: Connects driver to sequencer via TLM port
    function void connect_phase(uvm_phase phase);
        if(m_active_passive == UVM_ACTIVE) begin
            // Connect driver's sequence item port to sequencer's export
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
        end
    endfunction

endclass