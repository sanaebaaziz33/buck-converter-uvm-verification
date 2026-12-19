# run.do
# QuestaSim 10.7c - Buck Converter RTL/RNM + UVM 1.1d
# Run this script from the repository root after compilation:
#   do sim/run.do
#
# The known top-level hierarchy from the previous simulations was
# tb_buck_rtl_rnm. If the module declared in verification/tb_top.sv
# has a different name, replace work.tb_buck_rtl_rnm below.

transcript off
file mkdir results
file mkdir results/logs
file mkdir results/coverage

transcript file results/logs/simulation.log

# Launch the UVM testbench.
vsim -voptargs=+acc -L mtiUvm work.tb_buck_rtl_rnm

# Record waveforms (optional; large WLF files should not be committed).
log -r /*
# Uncomment the next line if you want to open the waveform viewer:
# add wave -r /*

run -all

# Save functional/code coverage database when coverage is enabled.
coverage save results/coverage/buck_coverage.ucdb

transcript file
transcript on
echo "Simulation finished. Check results/logs/simulation.log and results/coverage/."
