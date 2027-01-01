set root [file dirname [file normalize [info script]]]
cd $root
if {![file exists work]} {vlib work}
if {![file exists estrutural_lib]} {vlib estrutural_lib}
if {![file exists comportamental_lib]} {vlib comportamental_lib}
vmap work work
vmap estrutural_lib estrutural_lib
vmap comportamental_lib comportamental_lib

vcom -2008 -work estrutural_lib Estrutural/ExponentialSearch_pkg.vhd
vcom -2008 -work estrutural_lib Estrutural/Util_pkg.vhd
vcom -2008 -work estrutural_lib Estrutural/FlipFlopD.vhd
vcom -2008 -work estrutural_lib Estrutural/RegisterNbits.vhd
vcom -2008 -work estrutural_lib Estrutural/FullAdder.vhd
vcom -2008 -work estrutural_lib Estrutural/Adder_nbits.vhd
vcom -2008 -work estrutural_lib Estrutural/ControlPath.vhd
vcom -2008 -work estrutural_lib Estrutural/DataPath.vhd
vcom -2008 -work estrutural_lib Estrutural/ExponentialSearch.vhd

vcom -2008 -work comportamental_lib Comportamental/ExponentialSearch.vhd
vcom -2008 -work work Memoria/Util_pkg.vhd
vcom -2008 -work work Memoria/Memory.vhd
vcom -2008 -work work ExponentialSearch_tb.vhd
puts "Compilacao concluida. Simule work.ExponentialSearch_tb."
