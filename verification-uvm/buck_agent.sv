class buck_agent extends uvm_agent;

    `uvm_component_utils(buck_agent)

    buck_sequencer sequencer;
    buck_driver driver;
    buck_monitor monitor;

    function new(string name = "buck_agent",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        sequencer = buck_sequencer::type_id::create(
            "sequencer", this);

        driver = buck_driver::type_id::create(
            "driver", this);

        monitor = buck_monitor::type_id::create(
            "monitor", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        driver.seq_item_port.connect(
            sequencer.seq_item_export);

    endfunction

endclass
