// ============================================================================
// FIFO Environment Class
// ============================================================================
// The environment is the top-level container that instantiates and connects
// all verification components:
// - Active agent (drives stimulus to DUT input)
// - Passive agent (monitors DUT output)
// - Virtual sequencer (coordinates test sequences)
// - Scoreboard (compares actual vs expected results)
// ============================================================================

class fifo_env extends uvm_env;

    `uvm_component_utils(fifo_env)

    // Environment components
    fifo_agent  active_agent;   // Active agent for input stimulus generation
    fifo_agent  passive_agent;  // Passive agent for output monitoring
    fifo_v_seqr p_sequencer;    // Virtual sequencer for test coordination
    fifo_sb     m_scoreboard;   // Scoreboard for result checking
    virtual fifo_inf vif;       // Virtual interface handle

    // ------------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------------
    // Initializes the environment component
    // @param name   - Instance name of the environment
    // @param parent - Parent component in the UVM hierarchy
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // ------------------------------------------------------------------------
    // Build Phase
    // ------------------------------------------------------------------------
    // Configures and creates all environment components:
    // - Retrieves virtual interface
    // - Configures and creates active agent (for stimulus)
    // - Configures and creates passive agent (for monitoring)
    // - Creates virtual sequencer and scoreboard
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Retrieve virtual interface from config database
        if(!uvm_config_db#(virtual fifo_inf)::get(this, "", "fifo_inf", vif))
            begin
                `uvm_fatal("Env", "Failed to fetch Virtual interface")
            end

        // Propagate virtual interface to both agents
        uvm_config_db#(virtual fifo_inf)::set(this, "active_agent", "fifo_inf", vif);
        uvm_config_db#(virtual fifo_inf)::set(this, "passive_agent", "fifo_inf", vif);

        // Configure and create active agent (drives stimulus)
        uvm_config_db#(uvm_active_passive_enum)::set(this, "active_agent", "active_agent", UVM_ACTIVE);
        active_agent = fifo_agent::type_id::create("active_agent", this);

        // Configure and create passive agent (monitors output)
        uvm_config_db#(uvm_active_passive_enum)::set(this, "passive_agent", "active_agent", UVM_PASSIVE);
        passive_agent = fifo_agent::type_id::create("passive_agent", this);

        // Create virtual sequencer for test sequence coordination
        p_sequencer  = fifo_v_seqr::type_id::create("p_sequencer", this);

        // Create scoreboard for checking results
        m_scoreboard = fifo_sb::type_id::create("m_scoreboard", this);
    endfunction

    // ------------------------------------------------------------------------
    // Connect Phase
    // ------------------------------------------------------------------------
    // Establishes TLM connections between environment components:
    // - Connects virtual sequencer to active agent's sequencer
    // - Connects active monitor (input) to scoreboard
    // - Connects passive monitor (output) to scoreboard
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Connect virtual sequencer to active agent's sequencer
        p_sequencer.v_seqr_A = active_agent.m_sequencer;

        // Connect input monitor to scoreboard's input port
        active_agent.m_monitor.ap.connect(m_scoreboard.ap_in);

        // Connect output monitor to scoreboard's output port
        passive_agent.m_monitor.ap.connect(m_scoreboard.ap_out);
    endfunction


endclass