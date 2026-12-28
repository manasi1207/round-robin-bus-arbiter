file mkdir build
vlib work
vlog -sv rtl/round_robin_arbiter.sv tb/tb_round_robin.sv
vsim work.tb_round_robin
add wave -r /*
run -all
