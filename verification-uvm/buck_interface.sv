
interface buck_interface(input logic clk);

    // -----------------------------------------
    // UVM Driver controls
    // -----------------------------------------
    logic rst_n;
    logic start;
    logic [15:0] vref;

    // Scenario metadata (0 to 5)
    logic [2:0] scenario_id;

    // -----------------------------------------
    // Fault injection controls
    // -----------------------------------------
    logic inject_vin_enable;
    logic [15:0] inject_vin_value;

    logic inject_vout_enable;
    logic [15:0] inject_vout_value;

    logic inject_il_enable;
    logic [15:0] inject_il_value;

    // -----------------------------------------
    // Measurements
    // -----------------------------------------
    logic [15:0] vin_meas;
    logic [15:0] vout_meas;
    logic [15:0] il_meas;

    // -----------------------------------------
    // DUT outputs
    // -----------------------------------------
    logic pwm_out;
    logic fault;
    logic [1:0] state_debug;
    logic [6:0] duty_debug;

    // -----------------------------------------
    // Driver clocking block
    // -----------------------------------------
    clocking driver_cb @(posedge clk);

        default input #1step output #1step;

        output rst_n;
        output start;
        output vref;

        output scenario_id;

        output inject_vin_enable;
        output inject_vin_value;

        output inject_vout_enable;
        output inject_vout_value;

        output inject_il_enable;
        output inject_il_value;

        input pwm_out;
        input fault;
        input state_debug;
        input duty_debug;

    endclocking

    // -----------------------------------------
    // Monitor clocking block
    // -----------------------------------------
    clocking monitor_cb @(posedge clk);

        default input #1step;

        input rst_n;
        input start;
        input vref;

        input scenario_id;

        input inject_vin_enable;
        input inject_vin_value;

        input inject_vout_enable;
        input inject_vout_value;

        input inject_il_enable;
        input inject_il_value;

        input vin_meas;
        input vout_meas;
        input il_meas;

        input pwm_out;
        input fault;
        input state_debug;
        input duty_debug;

    endclocking

endinterface

