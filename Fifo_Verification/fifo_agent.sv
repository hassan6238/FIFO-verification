class fifo_agent extends uvm_agent;

    `uvm_component_utils(fifo_agent)
    fifo_driver m_driver ;
    fifo_monitor m_monitor ;
    fifo_seqr m_sequencer ;
    uvm_active_passive_enum m_active_passive;
    monitor_type_e m_monitor_type;
    virtual fifo_inf vif;

    function new(string name , uvm_component parent);
        super.new(name , parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual fifo_inf)::get(this,"", "fifo_inf", vif))
            begin
                `uvm_fatal("Agent", "Failed to fetch Virtual interface")
            end
        uvm_config_db#(virtual fifo_inf)::set(this, "m_driver", "fifo_inf", vif);
        uvm_config_db#(virtual fifo_inf)::set(this, "m_monitor", "fifo_inf", vif);
        if(!uvm_config_db#(uvm_active_passive_enum)::get(this,"", "active_agent", m_active_passive)) begin
            m_active_passive = UVM_ACTIVE;
        end
        if(m_active_passive == UVM_ACTIVE) begin
            m_sequencer = fifo_seqr::type_id::create("m_sequencer", this);
            m_driver    = fifo_driver::type_id::create("m_driver", this);
            uvm_config_db#(monitor_type_e)::set(this, "m_monitor", "monitor_type", INPUT_MONITOR);

        end
        else begin
            uvm_config_db#(monitor_type_e)::set(this, "m_monitor", "monitor_type", OUTPUT_MONITOR);
        end
        m_monitor   = fifo_monitor::type_id::create("m_monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        if(m_active_passive == UVM_ACTIVE) begin
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
        end
    endfunction

endclass