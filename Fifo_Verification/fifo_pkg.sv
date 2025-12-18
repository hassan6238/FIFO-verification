package fifo_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Define monitor type enum
    typedef enum {INPUT_MONITOR, OUTPUT_MONITOR} monitor_type_e;

    // Include all verification components in dependency order

    // 1. Transaction/Sequence Item
    `include "fifo_seq_item.sv"

    // 2. Sequences
    `include "fifo_seq.sv"

    // 3. Sequencer
    `include "fifo_seqr.sv"

    // 4. Driver
    `include "fifo_driver.sv"

    // 5. Monitor
    `include "fifo_monitor.sv"

    // 6. Reference Model
    `include "ref_model.sv"

    // 7. Scoreboard
    `include "fifo_sb.sv"

    // 8. Agent
    `include "fifo_agent.sv"

    // 9. Virtual Sequencer
    `include "fifo_v_seqr.sv"

    // 10. Virtual Sequences
    `include "fifo_v_seq.sv"

    // 11. Environment
    `include "fifo_env.sv"

    // 12. Test
    `include "fifo_test.sv"

endpackage
