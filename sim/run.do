# run.do
# QuestaSim 10.7c - Buck Converter RTL/RNM + UVM 1.1d
# Run this script from the repository root after compilation:
#   do sim/run.do

transcript off
file mkdir results
file mkdir results/logs
file mkdir results/coverage
transcript file results/logs/simulation.log

# Launch the UVM testbench (top-level module: tb_top, test: buck_test)
vsim -coverage -voptargs=+acc -L mtiUvm work.tb_top

# Record waveforms (large WLF files should not be committed)
log -r /*

run -all

# Reports (written to the log and to results/)
assertion report -verbose -r /tb_top/*
coverage save results/coverage/buck_coverage.ucdb
coverage report -detail -cvg -file results/coverage_report.txt

transcript file
transcript on
echo "Simulation finished. Check results/logs/simulation.log and results/coverage/."
