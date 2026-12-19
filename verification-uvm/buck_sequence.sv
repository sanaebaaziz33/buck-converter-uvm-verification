
// ======================================================
// SCENARIO ENUMERATION
// Must match buck_transaction.sv
// ======================================================

// SCENARIO_NOMINAL = 0
// SCENARIO_UVP     = 1
// SCENARIO_OVP     = 2
// SCENARIO_OCP     = 3
// SCENARIO_UVLO    = 4
// SCENARIO_RESET   = 5


// ======================================================
// BASE SEQUENCE
// ======================================================

class buck_base_sequence extends uvm_sequence #(buck_transaction);

    `uvm_object_utils(buck_base_sequence)

    function new(string name = "buck_base_sequence");
        super.new(name);
    endfunction

    task send_item(
        bit rst,
        bit start_cmd,
        bit [15:0] ref_value,
        buck_scenario_e scen,
        bit vin_en,
        bit [15:0] vin_value,
        bit vout_en,
        bit [15:0] vout_value,
        bit il_en,
        bit [15:0] il_value
    );

        buck_transaction tr;

        tr = buck_transaction::type_id::create("tr");

        start_item(tr);

        tr.rst_n = rst;
        tr.start = start_cmd;
        tr.vref  = ref_value;

        tr.scenario = scen;

        tr.inject_vin_enable  = vin_en;
        tr.inject_vin_value   = vin_value;

        tr.inject_vout_enable = vout_en;
        tr.inject_vout_value  = vout_value;

        tr.inject_il_enable   = il_en;
        tr.inject_il_value    = il_value;

        finish_item(tr);

    endtask


    // ==================================================
    // RESET CONVERTER
    // ==================================================

    task reset_converter();

        repeat (5) begin

            send_item(
                0, 0, 0,
                SCENARIO_RESET,
                0, 0,
                0, 0,
                0, 0
            );

        end

    endtask


    // ==================================================
    // START CONVERTER
    // ==================================================

    task start_converter();

        send_item(
            1, 0, 600,
            SCENARIO_NOMINAL,
            0, 0,
            0, 0,
            0, 0
        );

        send_item(
            1, 1, 600,
            SCENARIO_NOMINAL,
            0, 0,
            0, 0,
            0, 0
        );

        send_item(
            1, 0, 600,
            SCENARIO_NOMINAL,
            0, 0,
            0, 0,
            0, 0
        );

    endtask


    // ==================================================
    // NORMAL OPERATION
    // ==================================================

    task normal_operation(int unsigned cycles);

        repeat (cycles) begin

            send_item(
                1, 0, 600,
                SCENARIO_NOMINAL,
                0, 0,
                0, 0,
                0, 0
            );

        end

    endtask

endclass


// ======================================================
// STARTUP / NOMINAL SEQUENCE
// ======================================================

class buck_startup_sequence extends buck_base_sequence;

    `uvm_object_utils(buck_startup_sequence)

    function new(string name = "buck_startup_sequence");
        super.new(name);
    endfunction

    virtual task body();

        reset_converter();

        start_converter();

        // 12 ms nominal operation
        // Assumption: one transaction per 10 ns clock cycle
        normal_operation(1200000);

    endtask

endclass


// ======================================================
// UVP SEQUENCE
// Undervoltage Protection
// ======================================================

class buck_uvp_sequence extends buck_base_sequence;

    `uvm_object_utils(buck_uvp_sequence)

    function new(string name = "buck_uvp_sequence");
        super.new(name);
    endfunction

    virtual task body();

        reset_converter();

        start_converter();

        // Wait 2 ms for Vout to exceed 4 V
        normal_operation(200000);

        // Inject Vout = 3.00 V for 10 cycles
        repeat (10) begin

            send_item(
                1, 0, 600,
                SCENARIO_UVP,
                0, 0,
                1, 300,
                0, 0
            );

        end

    endtask

endclass


// ======================================================
// OVP SEQUENCE
// Overvoltage Protection
// ======================================================

class buck_ovp_sequence extends buck_base_sequence;

    `uvm_object_utils(buck_ovp_sequence)

    function new(string name = "buck_ovp_sequence");
        super.new(name);
    endfunction

    virtual task body();

        reset_converter();

        start_converter();

        normal_operation(100000);

        // Inject Vout = 8.00 V for 10 cycles
        repeat (10) begin

            send_item(
                1, 0, 600,
                SCENARIO_OVP,
                0, 0,
                1, 800,
                0, 0
            );

        end

    endtask

endclass


// ======================================================
// OCP SEQUENCE
// Overcurrent Protection
// ======================================================

class buck_ocp_sequence extends buck_base_sequence;

    `uvm_object_utils(buck_ocp_sequence)

    function new(string name = "buck_ocp_sequence");
        super.new(name);
    endfunction

    virtual task body();

        reset_converter();

        start_converter();

        normal_operation(100000);

        // Inject IL = 2.50 A for 10 cycles
        repeat (10) begin

            send_item(
                1, 0, 600,
                SCENARIO_OCP,
                0, 0,
                0, 0,
                1, 2500
            );

        end

    endtask

endclass


// ======================================================
// UVLO SEQUENCE
// Undervoltage Lockout
// ======================================================

class buck_uvlo_sequence extends buck_base_sequence;

    `uvm_object_utils(buck_uvlo_sequence)

    function new(string name = "buck_uvlo_sequence");
        super.new(name);
    endfunction

    virtual task body();

        reset_converter();

        start_converter();

        normal_operation(100000);

        // Inject Vin = 8.00 V for 10 cycles
        repeat (10) begin

            send_item(
                1, 0, 600,
                SCENARIO_UVLO,
                1, 800,
                0, 0,
                0, 0
            );

        end

    endtask

endclass


// ======================================================
// RESET SEQUENCE
// ======================================================

class buck_reset_sequence extends buck_base_sequence;

    `uvm_object_utils(buck_reset_sequence)

    function new(string name = "buck_reset_sequence");
        super.new(name);
    endfunction

    virtual task body();

        reset_converter();

        start_converter();

        normal_operation(1000);

        // Assert reset during operation
        reset_converter();

    endtask

endclass

