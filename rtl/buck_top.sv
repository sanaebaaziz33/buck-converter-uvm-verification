module buck_top #(
    parameter int PERIOD = 100,
    parameter int DUTY_WIDTH = 7,
    parameter int DATA_WIDTH = 16,

    parameter int STARTUP_CYCLES = 100,

    // Delai UVP : 500000 cycles = 5 ms avec une horloge de 10 ns
    parameter int UVP_TIMEOUT_CYCLES = 500000,

    parameter int OCP_LIMIT  = 1000,
    parameter int OVP_LIMIT  = 700,
    parameter int UVP_LIMIT  = 400,
    parameter int UVLO_LIMIT = 900
)(
    input  logic clk,
    input  logic rst_n,
    input  logic start,

    input  logic [DATA_WIDTH-1:0] vref,
    input  logic [DATA_WIDTH-1:0] vout_meas,
    input  logic [DATA_WIDTH-1:0] il_meas,
    input  logic [DATA_WIDTH-1:0] vin_meas,

    output logic pwm_out,
    output logic fault,
    output logic [1:0] state_debug,
    output logic [DUTY_WIDTH-1:0] duty_debug
);

    logic pwm_enable;
    logic [DUTY_WIDTH-1:0] duty_cycle;

    // Controleur principal
    buck_ctrl #(
        .DATA_WIDTH(DATA_WIDTH),
        .DUTY_WIDTH(DUTY_WIDTH),
        .STARTUP_CYCLES(STARTUP_CYCLES),
        .UVP_TIMEOUT_CYCLES(UVP_TIMEOUT_CYCLES),

        .OCP_LIMIT(OCP_LIMIT),
        .OVP_LIMIT(OVP_LIMIT),
        .UVP_LIMIT(UVP_LIMIT),
        .UVLO_LIMIT(UVLO_LIMIT)
    ) u_controller (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .vref(vref),
        .vout_meas(vout_meas),
        .il_meas(il_meas),
        .vin_meas(vin_meas),

        .duty_cycle(duty_cycle),
        .pwm_enable(pwm_enable),

        .fault(fault),
        .state_debug(state_debug)
    );

    // Generateur PWM
    dpwm #(
        .PERIOD(PERIOD),
        .DUTY_WIDTH(DUTY_WIDTH)
    ) u_dpwm (
        .clk(clk),
        .rst_n(rst_n),
        .enable(pwm_enable),
        .duty_cycle(duty_cycle),
        .pwm_out(pwm_out)
    );

    assign duty_debug = duty_cycle;

endmodule
