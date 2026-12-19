
typedef enum bit [2:0] {
    SCENARIO_NOMINAL = 3'd0,
    SCENARIO_UVP     = 3'd1,
    SCENARIO_OVP     = 3'd2,
    SCENARIO_OCP     = 3'd3,
    SCENARIO_UVLO    = 3'd4,
    SCENARIO_RESET   = 3'd5
} buck_scenario_e;


class buck_transaction extends uvm_sequence_item;

    // -------------------------------
    // Stimuli
    // -------------------------------
    rand bit rst_n;
    rand bit start;
    rand bit [15:0] vref;

    // Scenario de verification
    buck_scenario_e scenario;

    // Injection des mesures
    bit inject_vin_enable;
    bit [15:0] inject_vin_value;

    bit inject_vout_enable;
    bit [15:0] inject_vout_value;

    bit inject_il_enable;
    bit [15:0] inject_il_value;

    // -------------------------------
    // Observations
    // -------------------------------
    bit [15:0] vin_meas;
    bit [15:0] vout_meas;
    bit [15:0] il_meas;

    bit pwm_out;
    bit fault;
    bit [1:0] state_debug;
    bit [6:0] duty_debug;

    // -------------------------------
    // UVM registration
    // -------------------------------
    `uvm_object_utils_begin(buck_transaction)

        `uvm_field_int(rst_n, UVM_ALL_ON)
        `uvm_field_int(start, UVM_ALL_ON)
        `uvm_field_int(vref, UVM_ALL_ON)

        `uvm_field_enum(buck_scenario_e, scenario, UVM_ALL_ON)

        `uvm_field_int(inject_vin_enable, UVM_ALL_ON)
        `uvm_field_int(inject_vin_value, UVM_ALL_ON)

        `uvm_field_int(inject_vout_enable, UVM_ALL_ON)
        `uvm_field_int(inject_vout_value, UVM_ALL_ON)

        `uvm_field_int(inject_il_enable, UVM_ALL_ON)
        `uvm_field_int(inject_il_value, UVM_ALL_ON)

        `uvm_field_int(vin_meas, UVM_ALL_ON)
        `uvm_field_int(vout_meas, UVM_ALL_ON)
        `uvm_field_int(il_meas, UVM_ALL_ON)

        `uvm_field_int(pwm_out, UVM_ALL_ON)
        `uvm_field_int(fault, UVM_ALL_ON)
        `uvm_field_int(state_debug, UVM_ALL_ON)
        `uvm_field_int(duty_debug, UVM_ALL_ON)

    `uvm_object_utils_end


    constraint vref_limit {
        vref inside {[0:1200]};
    }


    function new(string name = "buck_transaction");
        super.new(name);

        scenario = SCENARIO_NOMINAL;

        inject_vin_enable  = 0;
        inject_vout_enable = 0;
        inject_il_enable   = 0;

        inject_vin_value  = 0;
        inject_vout_value = 0;
        inject_il_value   = 0;
    endfunction

endclass

