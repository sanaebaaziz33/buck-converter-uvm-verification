
class buck_scoreboard extends uvm_subscriber #(buck_transaction);

    `uvm_component_utils(buck_scoreboard)

    // ==================================================
    // GLOBAL COUNTERS
    // ==================================================

    int transaction_count;
    int error_count;
    int run_count;

    // ==================================================
    // NOMINAL SCENARIO
    // ==================================================

    int nominal_count;
    bit nominal_run_seen;
    bit nominal_fault_seen;
    bit [15:0] last_nominal_vout;

    // 10 ms continuous RUN before checking regulation
    localparam int SETTLE_CYCLES = 1000000;

    int nominal_run_cycles;
    int settled_count;
    int settled_bad_count;

    // ==================================================
    // RESET SCENARIO
    // ==================================================

    int reset_count;
    bit reset_seen;
    bit reset_idle_seen;

    // ==================================================
    // UVP SCENARIO
    // ==================================================

    int uvp_count;
    bit uvp_injection_valid;
    bit uvp_fault_seen;
    bit uvp_fault_state_seen;

    // ==================================================
    // OVP SCENARIO
    // ==================================================

    int ovp_count;
    bit ovp_injection_valid;
    bit ovp_fault_seen;
    bit ovp_fault_state_seen;

    // ==================================================
    // OCP SCENARIO
    // ==================================================

    int ocp_count;
    bit ocp_injection_valid;
    bit ocp_fault_seen;
    bit ocp_fault_state_seen;

    // ==================================================
    // UVLO SCENARIO
    // ==================================================

    int uvlo_count;
    bit uvlo_injection_valid;
    bit uvlo_fault_seen;
    bit uvlo_fault_state_seen;

    // ==================================================
    // COMMON OUTPUT CHECKS
    // ==================================================

    bit pwm_during_fault;

    bit last_rst_n;
    bit last_fault;
    bit last_pwm;

    bit [1:0] last_state;
    bit [15:0] last_vout;

    // ==================================================
    // FSM VERIFICATION
    // ==================================================

    bit fsm_previous_valid;
    bit [1:0] fsm_previous_state;

    int fsm_transition_count;


    // ==================================================
    // CONSTRUCTOR
    // ==================================================

    function new(
        string name = "buck_scoreboard",
        uvm_component parent = null
    );

        super.new(name, parent);

        transaction_count = 0;
        error_count = 0;
        run_count = 0;

        nominal_count = 0;
        nominal_run_seen = 0;
        nominal_fault_seen = 0;
        last_nominal_vout = 0;

        nominal_run_cycles = 0;
        settled_count = 0;
        settled_bad_count = 0;

        reset_count = 0;
        reset_seen = 0;
        reset_idle_seen = 0;

        uvp_count = 0;
        uvp_injection_valid = 0;
        uvp_fault_seen = 0;
        uvp_fault_state_seen = 0;

        ovp_count = 0;
        ovp_injection_valid = 0;
        ovp_fault_seen = 0;
        ovp_fault_state_seen = 0;

        ocp_count = 0;
        ocp_injection_valid = 0;
        ocp_fault_seen = 0;
        ocp_fault_state_seen = 0;

        uvlo_count = 0;
        uvlo_injection_valid = 0;
        uvlo_fault_seen = 0;
        uvlo_fault_state_seen = 0;

        pwm_during_fault = 0;

        last_rst_n = 0;
        last_fault = 0;
        last_pwm = 0;
        last_state = 0;
        last_vout = 0;

        fsm_previous_valid = 0;
        fsm_previous_state = 2'b00;
        fsm_transition_count = 0;

    endfunction


    // ==================================================
    // FSM TRANSITION CHECK
    // ==================================================

    function void check_fsm(buck_transaction t);

        if (!t.rst_n) begin

            if (t.state_debug != 2'b00) begin

                `uvm_error("FSM",
                    $sformatf(
                        "FSM must be IDLE during reset. Observed state=%b",
                        t.state_debug
                    )
                )

                error_count++;

            end

            fsm_previous_state = 2'b00;
            fsm_previous_valid = 1;

        end

        else if (!fsm_previous_valid) begin

            fsm_previous_state = t.state_debug;
            fsm_previous_valid = 1;

        end

        else if (t.state_debug != fsm_previous_state) begin

            fsm_transition_count++;

            case (fsm_previous_state)

                // IDLE -> STARTUP

                2'b00: begin

                    if (t.state_debug != 2'b01) begin

                        `uvm_error("FSM",
                            $sformatf(
                                "Illegal transition: IDLE -> %b",
                                t.state_debug
                            )
                        )

                        error_count++;

                    end

                    else begin

                        `uvm_info("FSM",
                            "Valid transition: IDLE -> STARTUP",
                            UVM_LOW)

                    end

                end


                // STARTUP -> RUN or FAULT

                2'b01: begin

                    if ((t.state_debug != 2'b10) &&
                        (t.state_debug != 2'b11)) begin

                        `uvm_error("FSM",
                            $sformatf(
                                "Illegal transition: STARTUP -> %b",
                                t.state_debug
                            )
                        )

                        error_count++;

                    end

                    else if (t.state_debug == 2'b10) begin

                        `uvm_info("FSM",
                            "Valid transition: STARTUP -> RUN",
                            UVM_LOW)

                    end

                    else begin

                        `uvm_info("FSM",
                            "Valid transition: STARTUP -> FAULT",
                            UVM_LOW)

                    end

                end


                // RUN -> FAULT

                2'b10: begin

                    if (t.state_debug != 2'b11) begin

                        `uvm_error("FSM",
                            $sformatf(
                                "Illegal transition: RUN -> %b",
                                t.state_debug
                            )
                        )

                        error_count++;

                    end

                    else begin

                        `uvm_info("FSM",
                            "Valid transition: RUN -> FAULT",
                            UVM_LOW)

                    end

                end


                // FAULT -> IDLE

                2'b11: begin

                    if ((t.state_debug != 2'b00) || t.start) begin

                        `uvm_error("FSM",
                            $sformatf(
                                "Illegal FAULT recovery: state=%b start=%b",
                                t.state_debug,
                                t.start
                            )
                        )

                        error_count++;

                    end

                    else begin

                        `uvm_info("FSM",
                            "Valid transition: FAULT -> IDLE",
                            UVM_LOW)

                    end

                end


                default: begin

                    `uvm_error("FSM",
                        "Unknown previous FSM state")

                    error_count++;

                end

            endcase

            fsm_previous_state = t.state_debug;

        end

    endfunction


    // ==================================================
    // WRITE FUNCTION
    // ==================================================

    function void write(buck_transaction t);

        transaction_count++;

        // Save latest outputs

        last_rst_n = t.rst_n;
        last_fault = t.fault;
        last_pwm = t.pwm_out;
        last_state = t.state_debug;
        last_vout = t.vout_meas;

        // FSM verification

        check_fsm(t);


        // ==================================================
        // NOMINAL REGULATION CHECK
        // ==================================================

        if (!t.rst_n ||
            t.state_debug != 2'b10 ||
            t.scenario != SCENARIO_NOMINAL) begin

            nominal_run_cycles = 0;

        end

        else begin

            nominal_run_cycles++;

        end


        if (nominal_run_cycles > SETTLE_CYCLES) begin

            settled_count++;

            last_nominal_vout = t.vout_meas;

            if (t.vout_meas < 570 ||
                t.vout_meas > 630) begin

                settled_bad_count++;

            end

        end


        // ==================================================
        // COMMON RUN OBSERVATION
        // ==================================================

        if (t.rst_n && t.state_debug == 2'b10)
            run_count++;


        // ==================================================
        // COMMON FAULT/PWM CHECK
        // ==================================================

        if (t.fault && t.pwm_out)
            pwm_during_fault = 1;


        // ==================================================
        // SCENARIO CLASSIFICATION
        // ==================================================

        case (t.scenario)

            // NOMINAL

            SCENARIO_NOMINAL: begin

                nominal_count++;

                if (t.rst_n && t.state_debug == 2'b10) begin

                    nominal_run_seen = 1;

                    if (nominal_count <= 20 ||
                        nominal_count % 10000 == 0) begin

                        `uvm_info("NOMINAL_DEBUG",
                            $sformatf(
                                "Time=%0t | Sample=%0d | Vout=%0d (%.2f V) | State=%b | Fault=%b | PWM=%b",
                                $time,
                                nominal_count,
                                t.vout_meas,
                                t.vout_meas / 100.0,
                                t.state_debug,
                                t.fault,
                                t.pwm_out
                            ),
                            UVM_LOW)

                    end

                    if (t.fault)
                        nominal_fault_seen = 1;

                end

            end


            // RESET

            SCENARIO_RESET: begin

                reset_count++;

                if (!t.rst_n) begin

                    reset_seen = 1;

                    if (t.state_debug == 2'b00)
                        reset_idle_seen = 1;

                end

            end


            // UVP

            SCENARIO_UVP: begin

                uvp_count++;

                if (t.inject_vout_enable &&
                    t.inject_vout_value < 400)

                    uvp_injection_valid = 1;

                if (t.fault)
                    uvp_fault_seen = 1;

                if (t.fault && t.state_debug == 2'b11)
                    uvp_fault_state_seen = 1;

            end


            // OVP

            SCENARIO_OVP: begin

                ovp_count++;

                if (t.inject_vout_enable &&
                    t.inject_vout_value > 700)

                    ovp_injection_valid = 1;

                if (t.fault)
                    ovp_fault_seen = 1;

                if (t.fault && t.state_debug == 2'b11)
                    ovp_fault_state_seen = 1;

            end


            // OCP

            SCENARIO_OCP: begin

                ocp_count++;

                if (t.inject_il_enable &&
                    t.inject_il_value > 2000)

                    ocp_injection_valid = 1;

                if (t.fault)
                    ocp_fault_seen = 1;

                if (t.fault && t.state_debug == 2'b11)
                    ocp_fault_state_seen = 1;

            end


            // UVLO

            SCENARIO_UVLO: begin

                uvlo_count++;

                if (t.inject_vin_enable &&
                    t.inject_vin_value < 900)

                    uvlo_injection_valid = 1;

                if (t.fault)
                    uvlo_fault_seen = 1;

                if (t.fault && t.state_debug == 2'b11)
                    uvlo_fault_state_seen = 1;

            end


            default: begin

                `uvm_error("SCOREBOARD",
                    $sformatf(
                        "Unknown scenario ID: %0d",
                        t.scenario
                    )
                )

                error_count++;

            end

        endcase

    endfunction


    // ==================================================
    // PROTECTION REPORT HELPER
    // ==================================================

    function void report_protection(
        string scenario_name,
        int sample_count,
        bit injection_valid,
        bit fault_seen,
        bit fault_state_seen
    );

        if (sample_count == 0) begin

            `uvm_info("SCOREBOARD",
                $sformatf("%s: NOT RUN", scenario_name),
                UVM_LOW)

        end

        else begin

            `uvm_info("SCOREBOARD",
                $sformatf("%s samples: %0d",
                          scenario_name, sample_count),
                UVM_LOW)

            if (!injection_valid) begin

                `uvm_error("SCOREBOARD",
                    $sformatf(
                        "%s: Invalid or missing fault injection",
                        scenario_name
                    )
                )

                error_count++;

            end

            if (!fault_seen) begin

                `uvm_error("SCOREBOARD",
                    $sformatf(
                        "%s: Fault was not detected",
                        scenario_name
                    )
                )

                error_count++;

            end

            if (!fault_state_seen) begin

                `uvm_error("SCOREBOARD",
                    $sformatf(
                        "%s: DUT did not reach FAULT state",
                        scenario_name
                    )
                )

                error_count++;

            end

            if (injection_valid &&
                fault_seen &&
                fault_state_seen) begin

                `uvm_info("SCOREBOARD",
                    $sformatf("%s: CHECKS PASSED",
                              scenario_name),
                    UVM_LOW)

            end

        end

    endfunction


    // ==================================================
    // REPORT PHASE
    // ==================================================

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("SCOREBOARD",
            "==========================================",
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            "       FINAL FUNCTIONAL VERIFICATION",
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            "==========================================",
            UVM_LOW)


        // NOMINAL CHECKS

        if (nominal_count == 0) begin

            `uvm_info("SCOREBOARD",
                "NOMINAL: NOT RUN",
                UVM_LOW)

        end

        else begin

            if (!nominal_run_seen) begin

                `uvm_error("SCOREBOARD",
                    "NOMINAL: DUT never reached RUN state")

                error_count++;

            end

            if (nominal_fault_seen) begin

                `uvm_error("SCOREBOARD",
                    "NOMINAL: Unexpected fault during RUN")

                error_count++;

            end

            if (settled_count == 0) begin

                `uvm_error("SCOREBOARD",
                    "NOMINAL: run too short to check regulation")

                error_count++;

            end

            else if (settled_bad_count > 0) begin

                `uvm_error("SCOREBOARD",
                    $sformatf(
                        "NOMINAL: %0d of %0d settled samples out of range",
                        settled_bad_count,
                        settled_count
                    )
                )

                error_count++;

            end

            else begin

                `uvm_info("SCOREBOARD",
                    $sformatf(
                        "NOMINAL: Vout = %0d (%.2f V), settled samples=%0d",
                        last_nominal_vout,
                        last_nominal_vout / 100.0,
                        settled_count
                    ),
                    UVM_LOW)

            end

        end


        // RESET CHECKS

        if (reset_count == 0) begin

            `uvm_info("SCOREBOARD",
                "RESET: NOT RUN",
                UVM_LOW)

        end

        else begin

            if (!reset_seen) begin

                `uvm_error("SCOREBOARD",
                    "RESET: Reset was not observed")

                error_count++;

            end

            if (!reset_idle_seen) begin

                `uvm_error("SCOREBOARD",
                    "RESET: DUT did not return to IDLE")

                error_count++;

            end

            if (reset_seen && reset_idle_seen) begin

                `uvm_info("SCOREBOARD",
                    "RESET: CHECKS PASSED",
                    UVM_LOW)

            end

        end


        // PROTECTION CHECKS

        report_protection(
            "UVP",
            uvp_count,
            uvp_injection_valid,
            uvp_fault_seen,
            uvp_fault_state_seen
        );

        report_protection(
            "OVP",
            ovp_count,
            ovp_injection_valid,
            ovp_fault_seen,
            ovp_fault_state_seen
        );

        report_protection(
            "OCP",
            ocp_count,
            ocp_injection_valid,
            ocp_fault_seen,
            ocp_fault_state_seen
        );

        report_protection(
            "UVLO",
            uvlo_count,
            uvlo_injection_valid,
            uvlo_fault_seen,
            uvlo_fault_state_seen
        );


        // FSM REPORT

        `uvm_info("FSM",
            $sformatf(
                "FSM transitions observed: %0d",
                fsm_transition_count
            ),
            UVM_LOW)


        // PWM SAFETY CHECK

        if (pwm_during_fault) begin

            `uvm_error("SCOREBOARD",
                "PWM was active while FAULT was asserted")

            error_count++;

        end

        else begin

            `uvm_info("SCOREBOARD",
                "PWM safety check: PASSED",
                UVM_LOW)

        end


        // FINAL SUMMARY

        `uvm_info("SCOREBOARD",
            $sformatf(
                "Transactions observed: %0d",
                transaction_count
            ),
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            $sformatf(
                "RUN observations: %0d",
                run_count
            ),
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            $sformatf(
                "Final state: %b",
                last_state
            ),
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            $sformatf(
                "Final Vout: %0d",
                last_vout
            ),
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            $sformatf(
                "Errors detected: %0d",
                error_count
            ),
            UVM_LOW)

        `uvm_info("SCOREBOARD",
            "==========================================",
            UVM_LOW)

    endfunction

endclass

