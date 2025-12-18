class fifo_seq_item extends uvm_sequence_item;

rand bit w_enb; // Write enable
rand bit r_enb; // Read enable
rand bit [15:0] din; // Data input


bit [15:0] dout; // Data output
bit empty; // FIFO empty flag
bit full; // FIFO full flag

// Factory registration
`uvm_object_utils_begin(fifo_seq_item)
    `uvm_field_int(w_enb ,UVM_ALL_ON | UVM_NOCOMPARE)
    `uvm_field_int(r_enb ,UVM_ALL_ON | UVM_NOCOMPARE)
    `uvm_field_int(din   ,UVM_ALL_ON | UVM_NOCOMPARE)
    `uvm_field_int(dout  ,UVM_ALL_ON)
    `uvm_field_int(empty ,UVM_ALL_ON)
    `uvm_field_int(full  ,UVM_ALL_ON)
`uvm_object_utils_end

    function new(string name= " fifo_seq_item");
        super.new(name);
    endfunction

    constraint valid_enables
    {
       w_enb != r_enb; // Prevent simultaneous read and write 
    }

    constraint valid_data {
        din inside {[0:15]}; // Limit data input range
    }

endclass