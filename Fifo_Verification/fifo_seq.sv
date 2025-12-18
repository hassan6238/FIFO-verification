// FIFO Sequence Class
// This sequence generates random FIFO transactions for verification
// Extends uvm_sequence with fifo_seq_item as the transaction type
class fifo_seq1 extends uvm_sequence#(fifo_seq_item);
    // Register this sequence with the UVM factory for flexibility
    `uvm_object_utils(fifo_seq1)

    // Constructor: Initializes the sequence with a given name
    // @param name - Name identifier for this sequence instance
    function new(string name =  "fifo_seq" );
        super.new(name);
    endfunction

    // Main body task: Defines the sequence behavior
    // Generates 10 randomized FIFO transactions
    task body();

        // Declare sequence item handle
        fifo_seq_item seq1;
        fifo_seq_item seq2;
        fifo_seq_item seq3;

        // Log sequence start
        `uvm_info("SEQUENCE", "Sequence 1 starting" , UVM_MEDIUM)

        // Generate 10 random FIFO transactions
        repeat(10) begin

            // Create a new sequence item using UVM factory
            seq1 = fifo_seq_item::type_id::create("seq1");

            // Request permission from driver to send item
            start_item(seq1);

            // Randomize the sequence item fields
            assert(seq1.randomize());

            // Send the randomized item to the driver
            finish_item(seq1);

        end
        
      // Generate 10 random FIFO transactions
     repeat(10) begin
   
         // Create a new sequence item using UVM factory
         seq2 = fifo_seq_item::type_id::create("seq2");
   
         // Disable only the constraint that prevents simultaneous read/write
         // valid_data constraint remains active
         seq2.valid_enables.constraint_mode(0);
   
         // Request permission from driver to send item
         start_item(seq2);
   
         // Randomize the sequence item fields
         // din will still be constrained to [0:15]
         assert(seq2.randomize());
   
         // Send the randomized item to the driver
         finish_item(seq2);

     end

     // Generate 10 random FIFO transactions with r_enb == w_enb
     repeat(10) begin

         // Create a new sequence item using UVM factory
         seq3 = fifo_seq_item::type_id::create("seq3");

         // Disable the constraint that prevents simultaneous read/write
         seq3.valid_enables.constraint_mode(0);

         // Request permission from driver to send item
         start_item(seq3);

         // Randomize with constraint: r_enb == w_enb
         // This will generate either both read and write, or both idle
         assert(seq3.randomize() with {
             r_enb == w_enb;
         });

         // Send the randomized item to the driver
         finish_item(seq3);

     end

        // Log sequence completion
        `uvm_info("SEQUENCE", "Sequence 1 End" , UVM_MEDIUM)

    endtask

endclass