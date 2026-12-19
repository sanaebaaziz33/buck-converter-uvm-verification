module pid_ctrl #(
    parameter int DATA_WIDTH = 16,
    parameter int DUTY_WIDTH = 7,

    // Coefficients en format Q8
    parameter int KP = 16,
    parameter int KI = 1,
    parameter int KD = 0,

    parameter int MAX_DUTY = 100,

    // Soft-start : la consigne monte de SS_STEP counts tous les SS_DIV cycles
    // (1 count / 100 cycles = 0.01 V / 1 us -> 6 V en 600 us)
    parameter int SS_STEP = 1,
    parameter int SS_DIV  = 100,

    // CORRECTION : l'integrale n'est mise a jour que tous les INT_DIV cycles
    // (4000 cycles = 40 us avec une horloge de 10 ns)
    parameter int INT_DIV = 4000
)(
    input  logic clk,
    input  logic rst_n,
    input  logic enable,

    input  logic signed [DATA_WIDTH-1:0] vref,
    input  logic signed [DATA_WIDTH-1:0] vout,

    output logic [DUTY_WIDTH-1:0] duty_cmd,
    output logic valid
);

    localparam int FRAC_BITS = 8;

    // Limite de l'integrale = ce qui correspond a MAX_DUTY
    localparam int INT_LIMIT = (KI > 0) ? ((MAX_DUTY << FRAC_BITS) / KI) : 0;

    localparam logic signed [47:0] KP_CONST = KP;
    localparam logic signed [47:0] KI_CONST = KI;
    localparam logic signed [47:0] KD_CONST = KD;

    logic signed [DATA_WIDTH:0] error;
    logic signed [DATA_WIDTH:0] previous_error;

    // Consigne en rampe (soft-start)
    logic signed [DATA_WIDTH-1:0] vref_ramp;
    logic [$clog2(SS_DIV+1)-1:0]  ss_counter;

    // CORRECTION : cadence de mise a jour de l'integrale
    logic [$clog2(INT_DIV+1)-1:0] int_counter;
    logic                         int_tick;

    logic signed [47:0] integral;
    logic signed [47:0] integral_next;

    logic signed [47:0] proportional;
    logic signed [47:0] integral_term;
    logic signed [47:0] derivative_term;
    logic signed [47:0] pid_result;
    logic signed [47:0] pid_scaled;
    logic signed [47:0] error_diff;

    assign int_tick = (int_counter >= INT_DIV-1);

    always_comb begin
        error = $signed(vref_ramp) - $signed(vout);

        error_diff = error - previous_error;

        integral_next = integral + error;

        proportional    = KP_CONST * error;
        integral_term   = KI_CONST * integral;
        derivative_term = KD_CONST * error_diff;

        pid_result = proportional + integral_term + derivative_term;

        pid_scaled = pid_result >>> FRAC_BITS;
    end

    // Rampe de consigne
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vref_ramp  <= '0;
            ss_counter <= '0;
        end
        else if (!enable) begin
            vref_ramp  <= '0;
            ss_counter <= '0;
        end
        else if (vref_ramp < vref) begin
            if (ss_counter >= SS_DIV-1) begin
                ss_counter <= '0;
                if ((vref - vref_ramp) > SS_STEP)
                    vref_ramp <= vref_ramp + SS_STEP;
                else
                    vref_ramp <= vref;
            end
            else begin
                ss_counter <= ss_counter + 1'b1;
            end
        end
        else begin
            vref_ramp <= vref;   // suit vref si elle est modifiee
        end
    end

    // PID
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            previous_error <= '0;
            integral       <= '0;
            int_counter    <= '0;
            duty_cmd       <= '0;
            valid          <= 1'b0;
        end
        else if (!enable) begin
            previous_error <= '0;
            integral       <= '0;
            int_counter    <= '0;
            duty_cmd       <= '0;
            valid          <= 1'b0;
        end
        else begin
            previous_error <= error;
            valid <= 1'b1;

            // Compteur de cadence de l'integrale
            if (int_tick)
                int_counter <= '0;
            else
                int_counter <= int_counter + 1'b1;

            // Integrale mise a jour seulement sur int_tick, avec anti-windup
            if (int_tick) begin
                if (integral_next > INT_LIMIT)
                    integral <= INT_LIMIT;
                else if (integral_next < -INT_LIMIT)
                    integral <= -INT_LIMIT;
                else
                    integral <= integral_next;
            end

            // Saturation de la commande PWM
            if (pid_scaled < 0)
                duty_cmd <= 0;
            else if (pid_scaled > MAX_DUTY)
                duty_cmd <= MAX_DUTY;
            else
                duty_cmd <= pid_scaled[DUTY_WIDTH-1:0];
        end
    end

endmodule
