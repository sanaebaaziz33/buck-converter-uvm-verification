`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    import buck_uvm_pkg::*;

    // ==================================================
    // CLOCK
    // ==================================================

    logic clk = 0;

    always #5 clk = ~clk;

    // ==================================================
    // UVM INTERFACE
    // ==================================================

    buck_interface vif(clk);

    // ==================================================
    // ANALOG SIGNALS - BUCK RNM
    // ==================================================

    real vin_analog;
    real vout_analog;
    real il_analog;

    // ==================================================
    // EFFECTIVE MEASUREMENTS SENT TO THE DUT
    // ==================================================

    logic [15:0] vin_to_dut;
    logic [15:0] vout_to_dut;
    logic [15:0] il_to_dut;

    // ==================================================
    // INPUT INJECTION MULTIPLEXERS
    // ==================================================

    // Vin: normal ADC measurement or injected value
    assign vin_to_dut =
        vif.inject_vin_enable
        ? vif.inject_vin_value
        : vif.vin_meas;

    // Vout: normal ADC measurement or injected value
    assign vout_to_dut =
        vif.inject_vout_enable
        ? vif.inject_vout_value
        : vif.vout_meas;

    // Inductor current: normal ADC measurement or injected value
    assign il_to_dut =
        vif.inject_il_enable
        ? vif.inject_il_value
        : vif.il_meas;

    // ==================================================
    // INITIALIZATION
    // ==================================================

    initial begin

        vif.rst_n = 0;
        vif.start = 0;
        vif.vref  = 0;

        vif.scenario_id = 0;

        // Disable all injections initially
        vif.inject_vin_enable  = 0;
        vif.inject_vin_value   = 0;

        vif.inject_vout_enable = 0;
        vif.inject_vout_value  = 0;

        vif.inject_il_enable   = 0;
        vif.inject_il_value    = 0;

        // Input voltage of the Buck plant
        vin_analog = 12.0;

    end

    // ==================================================
    // DUT - DIGITAL BUCK CONTROLLER
    // ==================================================

    buck_top #(

        .PERIOD(100),
        .DUTY_WIDTH(7),
        .DATA_WIDTH(16),

        .STARTUP_CYCLES(10),
        .UVP_TIMEOUT_CYCLES(500000),

        .OCP_LIMIT(2000),
        .OVP_LIMIT(700),
        .UVP_LIMIT(400),
        .UVLO_LIMIT(900)

    ) dut (

        .clk(clk),
        .rst_n(vif.rst_n),
        .start(vif.start),
        .vref(vif.vref),

        .vin_meas(vin_to_dut),
        .vout_meas(vout_to_dut),
        .il_meas(il_to_dut),

        .pwm_out(vif.pwm_out),
        .fault(vif.fault),
        .state_debug(vif.state_debug),
        .duty_debug(vif.duty_debug)

    );

    // ==================================================
    // BUCK PLANT - REAL NUMBER MODEL
    // ==================================================

    buck_plant u_buck (

        .clk(clk),
        .rst_n(vif.rst_n),

        .pwm_in(vif.pwm_out),

        .vout(vout_analog),
        .il(il_analog)

    );

    // ==================================================
    // ADC / AFE
    // ==================================================

    adc_afe #(

        .DATA_WIDTH(16),
        .VOLT_SCALE(100),
        .CURRENT_SCALE(1000)

    ) u_adc_afe (

        .clk(clk),
        .rst_n(vif.rst_n),

        .vin_analog(vin_analog),
        .vout_analog(vout_analog),
        .il_analog(il_analog),

        .vin_meas(vif.vin_meas),
        .vout_meas(vif.vout_meas),
        .il_meas(vif.il_meas)

    );

    // ==================================================
    // UVM CONFIGURATION AND TEST START
    // ==================================================

    initial begin

        uvm_config_db#(virtual buck_interface)::set(
            null,
            "*",
            "vif",
            vif
        );

        run_test("buck_test");

    end

    // ==================================================
    // ASSERTIONS ET COUVERTURE
    // ==================================================

    logic [3:0] flags;

    assign flags = {dut.u_controller.uvlo_fault, dut.u_controller.ocp_fault,
                    dut.u_controller.ovp_fault,  dut.u_controller.uvp_fault};

    buck_assertions u_assertions (
        .clk(clk),
        .rst_n(vif.rst_n),
        .scenario_id(vif.scenario_id),
        .state(vif.state_debug),
        .fault(vif.fault),
        .pwm_out(vif.pwm_out),
        .fault_raw(dut.u_controller.fault_raw),
        .flags(flags)
    );

    buck_coverage u_coverage (
        .clk(clk),
        .rst_n(vif.rst_n),
        .scenario_id(vif.scenario_id),
        .state(vif.state_debug),
        .fault_raw(dut.u_controller.fault_raw),
        .flags(flags),
        .vout_good(dut.u_controller.vout_good)
    );

endmodule
