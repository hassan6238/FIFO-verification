class fifo_env extends uvm_env;
    
    `uvm_component_utils(fifo_env)

    fifo_agent active_agent;
    fifo_agent passive_agent;
    fifo_v_seqr p_sequencer;
    fifo_sb m_scoreboard;
    virtual fifo_inf vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual fifo_inf)::get(this, "", "fifo_inf", vif))
            begin
                `uvm_fatal("Env", "Failed to fetch Virtual interface")
            end
        uvm_config_db#(virtual fifo_inf)::set(this, "active_agent", "fifo_inf", vif);
        uvm_config_db#(virtual fifo_inf)::set(this, "passive_agent", "fifo_inf", vif);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "active_agent", "active_agent", UVM_ACTIVE);
        active_agent = fifo_agent::type_id::create("active_agent", this);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "passive_agent", "active_agent", UVM_PASSIVE);
        passive_agent = fifo_agent::type_id::create("passive_agent", this);
        p_sequencer  = fifo_v_seqr::type_id::create("p_sequencer", this);
        m_scoreboard = fifo_sb::type_id::create("m_scoreboard", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        p_sequencer.v_seqr_A = active_agent.m_sequencer;
        active_agent.m_monitor.ap.connect(m_scoreboard.ap_in);
        passive_agent.m_monitor.ap.connect(m_scoreboard.ap_out);
    endfunction


endclass