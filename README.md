# Buck Converter IP – AMS/UVM Verification

## 1. Project Overview

This project focuses on the **functional verification of a digital Buck Converter IP** using SystemVerilog and the UVM methodology.

The main objective is to verify the correct behavior of the controller under normal operating conditions and fault scenarios, using a verification environment that combines RTL and a Real Number Model (RNM).

The project emphasizes verification planning, UVM testbench development, functional coverage, assertions, and simulation-based debugging.

## 2. Architecture Overview

The verification environment is organized around three main elements:

- **RTL Design:** Digital buck controller, including control logic, PID controller, DPWM, and protection mechanisms.
- **RNM Model:** Behavioral model of the buck power stage, representing the converter's electrical behavior using real-number signals.
- **UVM Testbench:** Environment responsible for stimulus generation, signal monitoring, checking expected behavior, and collecting functional coverage.

## 3. UVM Verification Architecture

The UVM environment includes:

- **Sequence Item:** Defines the transactions used by the testbench.
- **Sequence:** Generates verification scenarios.
- **Sequencer:** Controls transaction flow.
- **Driver:** Applies stimulus to the DUT through the interface.
- **Monitor:** Observes DUT activity.
- **Agent:** Groups the driver, sequencer, and monitor.
- **Environment:** Integrates the verification components.
- **Scoreboard:** Checks expected behavior.
- **Tests:** Configure and execute verification scenarios.

### UVM Architecture Diagram

**[SCREENSHOT PLACEHOLDER – UVM Verification Architecture]**

## 4. Verification Strategy

The verification strategy is based on scenario-driven testing to check the controller's behavior in different operating conditions.

| Test Scenario | Verification Objective |
|---|---|
| Nominal | Verify normal startup and regulation behavior. |
| UVP | Verify Under-Voltage Protection. |
| OVP | Verify Over-Voltage Protection. |
| OCP | Verify Over-Current Protection. |
| UVLO | Verify Under-Voltage Lockout. |
| Reset | Verify correct reset behavior. |

## 5. Functional Coverage

Functional coverage is used to evaluate whether the main verification scenarios and FSM behaviors have been exercised.

The coverage model includes:

- **Scenario Coverage:** Nominal, UVP, OVP, OCP, UVLO, and Reset.
- **FSM State Coverage:** Idle, Startup, Run, and Fault.
- **FSM Transition Coverage:** State transitions, including startup-to-fault behavior.
- **Protection Coverage:** Protection mechanisms and UVP arming conditions.

### Current Coverage Results

**Overall Functional Coverage: 84.72%**

| Coverage Item | Result |
|---|---:|
| FSM Covergroup | 94.44% |
| Protection Covergroup | 75.00% |
| Scenario Coverpoint | 100% |
| FSM State Coverpoint | 100% |
| FSM Transition Coverpoint | 83.33% |
| Protection Coverpoint | 100% |
| UVP Arming Coverpoint | 50% |

**Remaining uncovered bins:**
- `startup_fault` transition.
- `par_delai_5ms` UVP arming condition.

These uncovered bins are retained as part of the current verification status.

### Functional Coverage Report

**[SCREENSHOT PLACEHOLDER – Functional Coverage Report]**

## 6. Simulation Results and Waveform Analysis

Simulation is performed using QuestaSim to execute the verification scenarios and analyze the behavior of the DUT.

### 6.1 Nominal Scenario

**[SCREENSHOT PLACEHOLDER – Nominal Simulation Waveform]**

### 6.2 Protection Scenarios

**[SCREENSHOT PLACEHOLDER – Protection Scenario Waveform]**

### 6.3 Simulation Output

**[SCREENSHOT PLACEHOLDER – QuestaSim Transcript / Test Results]**

## 7. Tools and Technologies

- **HDL:** Verilog, SystemVerilog
- **Verification Methodology:** UVM 1.1d
- **Simulation Tool:** QuestaSim 10.7c
- **Verification Techniques:** Scenario-Based Verification, Functional Coverage, Assertions, Scoreboarding
- **Modeling:** Real Number Modeling (RNM)

## 8. Repository Structure

```text
buck-converter-uvm-verification/
│
├── rtl/
│   └── RTL design files
│
├── rnm/
│   └── Buck converter RNM model
│
├── verification/
│   ├── interface/
│   ├── packages/
│   ├── transactions/
│   ├── sequences/
│   ├── agent/
│   ├── environment/
│   ├── tests/
│   ├── assertions/
│   ├── coverage/
│   └── tb_top.sv
│
├── sim/
│   ├── compile.do
│   └── run.do
│
├── results/
│   ├── logs/
│   ├── coverage/
│   └── screenshots/
│
├── README.md
└── .gitignore
```

## 9. Running the Simulation

The project uses QuestaSim do-files to automate compilation and simulation.

From the repository root directory, run the following commands in the QuestaSim Transcript:

**Compilation:**

```tcl
do sim/compile.do
```

**Simulation:**

```tcl
do sim/run.do
```

Run the simulation only after successful compilation. The scripts must match the actual source file names and testbench hierarchy.

## 10. Project Objectives

- Develop a structured UVM-based verification environment.
- Verify normal operating behavior and protection mechanisms.
- Exercise FSM states and transitions.
- Implement functional coverage to measure verification progress.
- Analyze simulation waveforms and debug unexpected behavior.
- Evaluate verification completeness using coverage results.

## 11. Current Project Status

The UVM verification environment and the main verification scenarios have been developed and simulated.

The current functional coverage result is **84.72%**. Further investigation is required to exercise the remaining uncovered coverage bins.

---

**Project:** Buck Converter IP – AMS/UVM Verification  
**Focus:** Functional Verification | UVM | SystemVerilog | RNM
