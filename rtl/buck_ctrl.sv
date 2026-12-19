
module buck_ctrl #(
    parameter int DATA_WIDTH = 16,
    parameter int DUTY_WIDTH = 7,
    parameter int STARTUP_CYCLES = 100,

    // Delai maximal avant activation de la protection UVP
    // 500000 cycles = 5 ms avec une horloge de 10 ns
    parameter int UVP_TIMEOUT_CYCLES = 500000,

    parameter int OCP_LIMIT  = 1000,
    parameter int OVP_LIMIT  = 700,
    parameter int UVP_LIMIT  = 400,
    parameter int UVLO_LIMIT = 900,

    parameter int KP = 16,
    parameter int KI = 1,
    parameter int KD = 0
)(
    input logic clk,
    input logic rst_n,
    input logic start,

    input logic [DATA_WIDTH-1:0] vref,
    input logic [DATA_WIDTH-1:0] vout_meas,
    input logic [DATA_WIDTH-1:0] il_meas,
    input logic [DATA_WIDTH-1:0] vin_meas,

    output logic [DUTY_WIDTH-1:0] duty_cycle,
    output logic pwm_enable,
    output logic fault,
    output logic [1:0] state_debug
);

    localparam logic [1:0] IDLE    = 2'b00;
    localparam logic [1:0] STARTUP = 2'b01;
    localparam logic [1:0] RUN     = 2'b10;
    localparam logic [1:0] FAULT   = 2'b11;

    logic [1:0] current_state, next_state;

    logic [DUTY_WIDTH-1:0] pid_duty;
    logic pid_valid;

    logic ocp_fault, ovp_fault, uvp_fault, uvlo_fault;
    logic fault_raw;

    logic protection_enable;
    logic uvp_enable;

    logic [$clog2(STARTUP_CYCLES+1)-1:0] startup_counter;
    logic [$clog2(UVP_TIMEOUT_CYCLES+1)-1:0] uvp_timer;

    logic vout_good;

    // Activation des protections
    assign protection_enable =
        (current_state == STARTUP) ||
        (current_state == RUN);

    // UVP active apres validation de Vout ou expiration du delai
    assign uvp_enable =
        (current_state == RUN) &&
        (vout_good || (uvp_timer >= UVP_TIMEOUT_CYCLES));

    // Gestion du delai UVP
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            uvp_timer <= '0;
            vout_good <= 1'b0;
        end
        else if (current_state != RUN) begin
            uvp_timer <= '0;
            vout_good <= 1'b0;
        end
        else begin
            if (uvp_timer < UVP_TIMEOUT_CYCLES)
                uvp_timer <= uvp_timer + 1'b1;

            if (vout_meas >= UVP_LIMIT)
                vout_good <= 1'b1;
        end
    end

    // Controleur PID
    pid_ctrl #(
        .DATA_WIDTH(DATA_WIDTH),
        .DUTY_WIDTH(DUTY_WIDTH),
        .KP(KP),
        .KI(KI),
        .KD(KD)
    ) u_pid (
        .clk(clk),
        .rst_n(rst_n),
        .enable(current_state == RUN),
        .vref(vref),
        .vout(vout_meas),
        .duty_cmd(pid_duty),
        .valid(pid_valid)
    );

    // Bloc de protections
    protection_ctrl #(
        .DATA_WIDTH(DATA_WIDTH),
        .OCP_LIMIT(OCP_LIMIT),
        .OVP_LIMIT(OVP_LIMIT),
        .UVP_LIMIT(UVP_LIMIT),
        .UVLO_LIMIT(UVLO_LIMIT)
    ) u_protection (
        .clk(clk),
        .rst_n(rst_n),
        .protection_enable(protection_enable),
        .uvp_enable(uvp_enable),

        .il_meas(il_meas),
        .vout_meas(vout_meas),
        .vin_meas(vin_meas),

        .ocp_fault(ocp_fault),
        .ovp_fault(ovp_fault),
        .uvp_fault(uvp_fault),
        .uvlo_fault(uvlo_fault),
        .fault(fault_raw)
    );

    // Indication du defaut
    assign fault = fault_raw || (current_state == FAULT);

    // Registre d'etat
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // Machine a etats
    always_comb begin
        next_state = current_state;

        case (current_state)

            IDLE: begin
                if (start)
                    next_state = STARTUP;
            end

            STARTUP: begin
                if (fault)
                    next_state = FAULT;
                else if (startup_counter >= STARTUP_CYCLES-1)
                    next_state = RUN;
            end

            RUN: begin
                if (fault)
                    next_state = FAULT;
            end

            FAULT: begin
                if (!start)
                    next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // Compteur de demarrage
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            startup_counter <= '0;
        else if (current_state != STARTUP)
            startup_counter <= '0;
        else if (startup_counter < STARTUP_CYCLES)
            startup_counter <= startup_counter + 1'b1;
    end

    // Commande du DPWM
    always_comb begin
        if ((current_state == RUN) && !fault) begin
            duty_cycle = pid_duty;
            pwm_enable = 1'b1;
        end
        else begin
            duty_cycle = '0;
            pwm_enable = 1'b0;
        end
    end

    assign state_debug = current_state;

endmodule

