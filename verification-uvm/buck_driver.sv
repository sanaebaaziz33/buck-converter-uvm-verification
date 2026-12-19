
class buck_driver extends uvm_driver #(buck_transaction);

    `uvm_component_utils(buck_driver)

    virtual buck_interface vif;

    function new(string name = "buck_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual buck_interface)::get(
            this, "", "vif", vif))
            `uvm_fatal("DRIVER", "Virtual interface not found")

    endfunction


    task run_phase(uvm_phase phase);

        buck_transaction tr;

        forever begin

            seq_item_port.get_next_item(tr);

            @(vif.driver_cb);

            // ---------------------------------
            // Normal DUT commands
            // ---------------------------------

            vif.driver_cb.rst_n <= tr.rst_n;
            vif.driver_cb.start <= tr.start;
            vif.driver_cb.vref  <= tr.vref;

            // ---------------------------------
            // Scenario identification
            // ---------------------------------

            vif.driver_cb.scenario_id <= tr.scenario;

            // ---------------------------------
            // Vin injection
            // ---------------------------------

            vif.driver_cb.inject_vin_enable <=
                tr.inject_vin_enable;

            vif.driver_cb.inject_vin_value <=
                tr.inject_vin_value;

            // ---------------------------------
            // Vout injection
            // ---------------------------------

            vif.driver_cb.inject_vout_enable <=
                tr.inject_vout_enable;

            vif.driver_cb.inject_vout_value <=
                tr.inject_vout_value;

            // ---------------------------------
            // Inductor current injection
            // ---------------------------------

            vif.driver_cb.inject_il_enable <=
                tr.inject_il_enable;

            vif.driver_cb.inject_il_value <=
                tr.inject_il_value;

            seq_item_port.item_done();

        end

    endtask

endclass

