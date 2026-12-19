
module buck_plant #(
    parameter real VIN    = 12.0,
    parameter real L      = 100.0e-6,
    parameter real C      = 100.0e-6,
    parameter real R_LOAD = 10.0,
    parameter real DT     = 10.0e-9
)(
    input  logic clk,
    input  logic rst_n,
    input  logic pwm_in,

    output real vout,
    output real il
);

    real vL;
    real il_next;
    real vout_next;

    // Modèle comportemental du convertisseur Buck
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            il   = 0.0;
            vout = 0.0;
        end

        else begin

            // Tension aux bornes de l'inductance
            if (pwm_in)
                vL = VIN - vout;
            else if (il > 0.0)
                vL = -vout;
            else
                vL = 0.0;

            // Calcul du courant inducteur
            il_next = il + (vL / L) * DT;

            // Diode idéale : courant non négatif
            if (il_next < 0.0)
                il_next = 0.0;

            // Calcul de la tension de sortie
            vout_next = vout +
                ((il - vout / R_LOAD) / C) * DT;

            if (vout_next < 0.0)
                vout_next = 0.0;

            // Mise à jour des grandeurs
            il   = il_next;
            vout = vout_next;

        end
    end

endmodule

