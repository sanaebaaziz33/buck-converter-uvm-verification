# compile.do
# QuestaSim 10.7c - Buck Converter RTL/RNM + UVM 1.1d
# Run this script from the repository root:
#   do sim/compile.do

transcript off
file mkdir results
file mkdir results/logs
file mkdir results/coverage
transcript file results/logs/compile.log

# Create the local work library
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# Design sources (RTL) and real-number model (RNM)
vlog -sv -work work \
    rtl/dpwm.sv \
    rtl/pid_ctrl.sv \
    rtl/protection_ctrl.sv \
    rtl/buck_ctrl.sv \
    rtl/adc_afe.sv \
    rtl/buck_top.sv \
    rnm/buck_plant.sv

# Verification sources, in dependency order:
# interface -> assertions/coverage modules -> UVM package -> testbench top
vlog -sv -work work -L mtiUvm +incdir+verification-uvm \
    verification-uvm/buck_interface.sv \
    verification-uvm/buck_assertions.sv \
    verification-uvm/buck_coverage.sv \
    verification-uvm/buck_uvm_pkg.sv \
    verification-uvm/tb_top.sv

transcript file
transcript on
echo "Compilation completed. Check results/logs/compile.log."
