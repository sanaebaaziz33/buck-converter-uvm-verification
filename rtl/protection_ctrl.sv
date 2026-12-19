
module protection_ctrl #(
    parameter int DATA_WIDTH = 16,

    parameter int OCP_LIMIT  = 1000,
    parameter int OVP_LIMIT  = 700,
    parameter int UVP_LIMIT  = 400,
    parameter int UVLO_LIMIT = 900
)(
    input  logic clk,
    input  logic rst_n,

    input  logic protection_enable,
    input  logic uvp_enable,

    input  logic [DATA_WIDTH-1:0] il_meas,
    input  logic [DATA_WIDTH-1:0] vout_meas,
    input  logic [DATA_WIDTH-1:0] vin_meas,

    output logic ocp_fault,
    output logic ovp_fault,
    output logic uvp_fault,
    output logic uvlo_fault,

    output logic fault
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ocp_fault  <= 1'b0;
            ovp_fault  <= 1'b0;
            uvp_fault  <= 1'b0;
            uvlo_fault <= 1'b0;
        end
        else if (!protection_enable) begin
            ocp_fault  <= 1'b0;
            ovp_fault  <= 1'b0;
            uvp_fault  <= 1'b0;
            uvlo_fault <= 1'b0;
        end
        else begin
            ocp_fault  <= (il_meas > OCP_LIMIT);
            ovp_fault  <= (vout_meas > OVP_LIMIT);

            if (uvp_enable)
                uvp_fault <= (vout_meas < UVP_LIMIT);
            else
                uvp_fault <= 1'b0;

            uvlo_fault <= (vin_meas < UVLO_LIMIT);
        end
    end

    assign fault = ocp_fault |
                   ovp_fault |
                   uvp_fault |
                   uvlo_fault;

endmodule

