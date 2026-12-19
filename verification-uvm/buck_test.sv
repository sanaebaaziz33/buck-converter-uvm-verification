
class buck_test extends uvm_test;

    `uvm_component_utils(buck_test)

    buck_env env;

    function new(string name = "buck_test",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction


    // ==================================================
    // BUILD PHASE
    // ==================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env = buck_env::type_id::create("env", this);

    endfunction


    // ==================================================
    // RUN PHASE
    // ==================================================

    task run_phase(uvm_phase phase);

        buck_startup_sequence startup_seq;
        buck_uvp_sequence     uvp_seq;
        buck_ovp_sequence     ovp_seq;
        buck_ocp_sequence     ocp_seq;
        buck_uvlo_sequence    uvlo_seq;
        buck_reset_sequence   reset_seq;

        phase.raise_objection(this);


        // ==================================================
        // TEST 1: NOMINAL STARTUP
        // ==================================================

        `uvm_info("BUCK_TEST",
            "========================================",
            UVM_LOW)

        `uvm_info("BUCK_TEST",
            "TEST 1: NOMINAL STARTUP",
            UVM_LOW)

        startup_seq =
            buck_startup_sequence::type_id::create("startup_seq");

        startup_seq.start(env.agent.sequencer);


        // ==================================================
        // TEST 2: UVP
        // ==================================================

        `uvm_info("BUCK_TEST",
            "TEST 2: UNDERVOLTAGE PROTECTION",
            UVM_LOW)

        uvp_seq =
            buck_uvp_sequence::type_id::create("uvp_seq");

        uvp_seq.start(env.agent.sequencer);


        // ==================================================
        // TEST 3: OVP
        // ==================================================

        `uvm_info("BUCK_TEST",
            "TEST 3: OVERVOLTAGE PROTECTION",
            UVM_LOW)

        ovp_seq =
            buck_ovp_sequence::type_id::create("ovp_seq");

        ovp_seq.start(env.agent.sequencer);


        // ==================================================
        // TEST 4: OCP
        // ==================================================

        `uvm_info("BUCK_TEST",
            "TEST 4: OVERCURRENT PROTECTION",
            UVM_LOW)

        ocp_seq =
            buck_ocp_sequence::type_id::create("ocp_seq");

        ocp_seq.start(env.agent.sequencer);


        // ==================================================
        // TEST 5: UVLO
        // ==================================================

        `uvm_info("BUCK_TEST",
            "TEST 5: UNDERVOLTAGE LOCKOUT",
            UVM_LOW)

        uvlo_seq =
            buck_uvlo_sequence::type_id::create("uvlo_seq");

        uvlo_seq.start(env.agent.sequencer);


        // ==================================================
        // TEST 6: RESET AND RECOVERY
        // ==================================================

        `uvm_info("BUCK_TEST",
            "TEST 6: RESET AND RECOVERY",
            UVM_LOW)

        reset_seq =
            buck_reset_sequence::type_id::create("reset_seq");

        reset_seq.start(env.agent.sequencer);


        // ==================================================
        // END OF CAMPAIGN
        // ==================================================

        #100ns;

        `uvm_info("BUCK_TEST",
            "========================================",
            UVM_LOW)

        `uvm_info("BUCK_TEST",
            "ALL VERIFICATION SEQUENCES COMPLETED",
            UVM_LOW)

        `uvm_info("BUCK_TEST",
            "Scoreboard will generate final results",
            UVM_LOW)

        phase.drop_objection(this);

    endtask

endclass

