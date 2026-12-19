
class buck_monitor extends uvm_monitor;

    `uvm_component_utils(buck_monitor)

    virtual buck_interface vif;

    uvm_analysis_port #(buck_transaction) analysis_port;


    function new(string name = "buck_monitor",
                 uvm_component parent = null);

        super.new(name, parent);

        analysis_port = new("analysis_port", this);

    endfunction


    // ==================================================
    // BUILD PHASE
    // ==================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual buck_interface)::get(
            this, "", "vif", vif))

            `uvm_fatal("MONITOR", "Virtual interface not found")

    endfunction


    // ==================================================
    // RUN PHASE
    // ==================================================

    task run_phase(uvm_phase phase);

        buck_transaction tr;

        forever begin

            @(vif.monitor_cb);

            tr = buck_transaction::type_id::create("tr");

            // ------------------------------------------
            // DUT COMMANDS
            // ------------------------------------------

            tr.rst_n = vif.monitor_cb.rst_n;
            tr.start = vif.monitor_cb.start;
            tr.vref  = vif.monitor_cb.vref;

            // ------------------------------------------
            // SCENARIO IDENTIFICATION
            // ------------------------------------------

            tr.scenario =
                buck_scenario_e'(vif.monitor_cb.scenario_id);

            // ------------------------------------------
            // INJECTION CONTROLS
            // ------------------------------------------

            tr.inject_vin_enable =
                vif.monitor_cb.inject_vin_enable;

            tr.inject_vin_value =
                vif.monitor_cb.inject_vin_value;

            tr.inject_vout_enable =
                vif.monitor_cb.inject_vout_enable;

            tr.inject_vout_value =
                vif.monitor_cb.inject_vout_value;

            tr.inject_il_enable =
                vif.monitor_cb.inject_il_enable;

            tr.inject_il_value =
                vif.monitor_cb.inject_il_value;

            // ------------------------------------------
            // MEASUREMENTS ACTUALLY SENT TO THE DUT
            // ------------------------------------------

            tr.vin_meas =
                vif.monitor_cb.inject_vin_enable
                ? vif.monitor_cb.inject_vin_value
                : vif.monitor_cb.vin_meas;

            tr.vout_meas =
                vif.monitor_cb.inject_vout_enable
                ? vif.monitor_cb.inject_vout_value
                : vif.monitor_cb.vout_meas;

            tr.il_meas =
                vif.monitor_cb.inject_il_enable
                ? vif.monitor_cb.inject_il_value
                : vif.monitor_cb.il_meas;

            // ------------------------------------------
            // DUT OUTPUTS
            // ------------------------------------------

            tr.pwm_out     = vif.monitor_cb.pwm_out;
            tr.fault       = vif.monitor_cb.fault;
            tr.state_debug = vif.monitor_cb.state_debug;
            tr.duty_debug  = vif.monitor_cb.duty_debug;

            // ------------------------------------------
            // SEND TRANSACTION TO SCOREBOARD
            // ------------------------------------------

            analysis_port.write(tr);

        end

    endtask

endclass

