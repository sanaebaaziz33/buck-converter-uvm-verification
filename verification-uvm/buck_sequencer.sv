
class buck_sequencer extends uvm_sequencer #(buck_transaction);

    `uvm_component_utils(buck_sequencer)

    function new(string name = "buck_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

