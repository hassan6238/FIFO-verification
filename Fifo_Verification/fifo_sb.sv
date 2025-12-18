// Declare custom analysis import suffixes
`uvm_analysis_imp_decl(_input)
`uvm_analysis_imp_decl(_output)
`uvm_analysis_imp_decl(_exp)

class fifo_sb extends uvm_scoreboard;


    uvm_analysis_imp_input#(fifo_seq_item , fifo_sb) ap_in;
    uvm_analysis_imp_output#(fifo_seq_item , fifo_sb) ap_out;
    uvm_analysis_imp_exp#(fifo_seq_item , fifo_sb) ap_exp;
    int passed = 0;
    int failed = 0;
    ref_model_fifo ref_model;
    fifo_seq_item exp_queue[$];
    int rd_reg = 1;

    `uvm_component_utils(fifo_sb)
    
    function new( string name = "fifo_sb" , uvm_component parent);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ref_model  = ref_model_fifo::type_id::create("ref_model", this);
        ap_in  = new ("ap_in"  , this);
        ap_out = new ("ap_out" , this);
        ap_exp = new ("ap_exp" , this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        ref_model.ap_out.connect(ap_exp);
    endfunction

    function void write_exp(fifo_seq_item tr);
        `uvm_info("SCOREBOARD", $sformatf("Received Expected: %s", tr.sprint()), UVM_MEDIUM)
        exp_queue.push_back(tr);
    
    endfunction

    function void write_input(fifo_seq_item tr);
        `uvm_info("SCOREBOARD", $sformatf("Received Input: %s", tr.sprint()), UVM_MEDIUM)
            ref_model.write_input(tr);
    endfunction

    function void write_output(fifo_seq_item tr);
        fifo_seq_item exp;
        `uvm_info("SCOREBOARD", $sformatf("Recieved output: %s", tr.sprint()), UVM_MEDIUM)
        if(exp_queue.size() == 0  ) begin
            return;
        end
        exp = exp_queue.pop_front();
            if( tr.compare(exp)) 
                begin
                    passed++;
                    `uvm_info("SCOREBOARD", "PASS: Match!", UVM_LOW)
                end
            else begin
                failed++;
                `uvm_error("SCOREBOARD", $sformatf("FAIL: Mismatch!\nExpected: %s\nActual: %s", exp.sprint(), tr.sprint()))
            end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD", $sformatf("Results: Passed=%0d, Failed=%0d", passed, failed), UVM_MEDIUM)
    endfunction

endclass