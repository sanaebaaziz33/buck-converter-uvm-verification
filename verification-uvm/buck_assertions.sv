`timescale 1ns/1ps
`include "uvm_macros.svh"

module buck_assertions (
    input logic       clk,
    input logic       rst_n,
    input logic [2:0] scenario_id,
    input logic [1:0] state,
    input logic       fault,
    input logic       pwm_out,
    input logic       fault_raw,
    input logic [3:0] flags        // {uvlo, ocp, ovp, uvp}
);
    import uvm_pkg::*;

    localparam logic [1:0] IDLE = 0, STARTUP = 1, RUN = 2, FAULT = 3;

    logic [3:0] expected;

    always_comb
        case (scenario_id)
            3'd1:    expected = 4'b0001; // UVP
            3'd2:    expected = 4'b0010; // OVP
            3'd3:    expected = 4'b0100; // OCP
            3'd4:    expected = 4'b1000; // UVLO
            default: expected = 4'b0000;
        endcase

    // 1. Chaque scenario declenche la bonne protection
    a_bonne_protection: assert property (
        @(posedge clk) disable iff (!rst_n)
        $rose(fault_raw) |-> flags == expected)
    else `uvm_error("SVA", "Mauvaise protection declenchee")

    // 2. Securite : pas de PWM pendant un defaut
    a_pwm_coupe: assert property (
        @(posedge clk) disable iff (!rst_n)
        fault |-> !pwm_out)
    else `uvm_error("SVA", "PWM actif pendant un defaut")

    // 3. Transitions autorisees de la FSM
    a_fsm: assert property (
        @(posedge clk) disable iff (!rst_n)
        1'b1 |=> (state == $past(state)) ||
                 ($past(state) == IDLE    && state == STARTUP) ||
                 ($past(state) == STARTUP && (state == RUN || state == FAULT)) ||
                 ($past(state) == RUN     && state == FAULT) ||
                 ($past(state) == FAULT   && state == IDLE))
    else `uvm_error("SVA", "Transition FSM interdite")

    // 4. Chaque reset (verifie sur front descendant, signaux stables)
    a_reset: assert property (
        @(negedge clk)
        !rst_n |-> (state == IDLE && !pwm_out && !fault))
    else `uvm_error("SVA", "Reset non respecte")

endmodule
