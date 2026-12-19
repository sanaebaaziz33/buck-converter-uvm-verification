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

# Compile design sources.
# Keep the filenames and paths synchronized with the actual repository.
vlog -sv -work work \
    rtl/dpwm.sv \
    rtl/pid_ctrl.sv \
    rtl/protection_ctrl.sv \
    rtl/buck_ctrl.sv \
    rtl/adc_afe.sv \
    rtl/buck_top.sv \
    rnm/buck_plant.sv

# Compile the verification interface and UVM package.
vlog -sv -work work -L mtiUvm verification/interface/buck_interface.sv
vlog -sv -work work -L mtiUvm verification/packages/buck_uvm_pkg.sv

# Compile the testbench top last.
vlog -sv -work work -L mtiUvm verification/tb_top.sv

transcript file
transcript on
echo "Compilation completed. Check results/logs/compile.log."
