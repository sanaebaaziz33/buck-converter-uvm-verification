
module adc_afe #(
    parameter int DATA_WIDTH = 16,
    parameter int VOLT_SCALE = 100,
    parameter int CURRENT_SCALE = 1000
)(
    input logic clk,
    input logic rst_n,

    input real vin_analog,
    input real vout_analog,
    input real il_analog,

    output logic [DATA_WIDTH-1:0] vin_meas,
    output logic [DATA_WIDTH-1:0] vout_meas,
    output logic [DATA_WIDTH-1:0] il_meas
);

    // Echantillonnage sur le front descendant
    // pour stabiliser les mesures avant le prochain front montant RTL.
    always_ff @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vin_meas  <= '0;
            vout_meas <= '0;
            il_meas   <= '0;
        end
        else begin

            // Conversion de Vin
            if (vin_analog <= 0.0)
                vin_meas <= '0;
            else if (vin_analog >= 65535.0 / VOLT_SCALE)
                vin_meas <= '1;
            else
                vin_meas <= $rtoi(vin_analog * VOLT_SCALE);

            // Conversion de Vout
            if (vout_analog <= 0.0)
                vout_meas <= '0;
            else if (vout_analog >= 65535.0 / VOLT_SCALE)
                vout_meas <= '1;
            else
                vout_meas <= $rtoi(vout_analog * VOLT_SCALE);

            // Conversion de IL
            if (il_analog <= 0.0)
                il_meas <= '0;
            else if (il_analog >= 65535.0 / CURRENT_SCALE)
                il_meas <= '1;
            else
                il_meas <= $rtoi(il_analog * CURRENT_SCALE);

        end
    end

endmodule

