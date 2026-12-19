`timescale 1ns/1ps

module buck_coverage (
    input logic       clk,
    input logic       rst_n,
    input logic [2:0] scenario_id,
    input logic [1:0] state,
    input logic       fault_raw,
    input logic [3:0] flags,       // {uvlo, ocp, ovp, uvp}
    input logic       vout_good
);
    // Scenarios, etats et transitions
    covergroup cg_fsm @(posedge clk);
        option.per_instance = 1;

        cp_scenario: coverpoint scenario_id {
            bins nominal = {0};
            bins uvp     = {1};
            bins ovp     = {2};
            bins ocp     = {3};
            bins uvlo    = {4};
            bins reset   = {5};
        }

        cp_etat: coverpoint state {
            bins idle    = {0};
            bins startup = {1};
            bins run     = {2};
            bins fault   = {3};
        }

        cp_transition: coverpoint state {
            bins idle_startup  = (0 => 1);
            bins startup_run   = (1 => 2);
            bins startup_fault = (1 => 3);
            bins run_fault     = (2 => 3);
            bins fault_idle    = (3 => 0);
            bins run_reset     = (2 => 0);
        }
    endgroup

    // Echantillonne une fois par defaut
    covergroup cg_protection;
        option.per_instance = 1;

        cp_protection: coverpoint flags {
            bins uvp  = {4'b0001};
            bins ovp  = {4'b0010};
            bins ocp  = {4'b0100};
            bins uvlo = {4'b1000};
        }

        // Comment l'UVP a ete armee
        cp_armement_uvp: coverpoint vout_good iff (flags[0]) {
            bins par_vout_good = {1};
            bins par_delai_5ms = {0};
        }
    endgroup

    cg_fsm        c_fsm  = new();
    cg_protection c_prot = new();

    logic fault_prec;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            fault_prec <= 1'b0;
        else begin
            if (fault_raw && !fault_prec)
                c_prot.sample();
            fault_prec <= fault_raw;
        end
    end

endmodule
