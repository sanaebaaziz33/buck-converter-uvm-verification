
module dpwm #(
    parameter int PERIOD = 100,
    parameter int DUTY_WIDTH = 7
)(
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  enable,
    input  logic [DUTY_WIDTH-1:0] duty_cycle,

    output logic                  pwm_out
);

    // Compteur interne du DPWM
    localparam int COUNTER_WIDTH =
        (PERIOD <= 1) ? 1 : $clog2(PERIOD);

    logic [COUNTER_WIDTH-1:0] counter;

    // Compteur synchrone avec reset asynchrone actif à 0
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            counter <= '0;
        end

        else if (!enable) begin
            counter <= '0;
        end

        else begin
            if (counter >= PERIOD - 1)
                counter <= '0;
            else
                counter <= counter + 1'b1;
        end

    end

    // Génération du signal PWM
    assign pwm_out = rst_n && enable &&
                     (counter < duty_cycle);

endmodule

