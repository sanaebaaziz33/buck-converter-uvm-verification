class buck_env extends uvm_env;

    `uvm_component_utils(buck_env)

    buck_agent agent;
    buck_scoreboard scoreboard;

    function new(string name = "buck_env",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        agent = buck_agent::type_id::create(
            "agent", this);

        scoreboard = buck_scoreboard::type_id::create(
            "scoreboard", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        agent.monitor.analysis_port.connect(
            scoreboard.analysis_export);

    endfunction

endclass
