set root [file dirname [file normalize [info script]]]
cd $root
do compilar.do
vsim -voptargs=+acc work.ExponentialSearch_tb
do wave.do
run -all
wave zoom full
