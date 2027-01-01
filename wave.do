onerror {resume}
view wave
quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {ESTIMULOS COMPARTILHADOS}
add wave -noupdate -label clk /ExponentialSearch_tb/clk
add wave -noupdate -label rst /ExponentialSearch_tb/rst
add wave -noupdate -label data_av /ExponentialSearch_tb/data_av
add wave -noupdate -label data -radix hexadecimal /ExponentialSearch_tb/data
add wave -noupdate -label teste -radix decimal /ExponentialSearch_tb/teste

add wave -noupdate -divider {PROCESSADOR ESTRUTURAL}
add wave -noupdate -label currentState /ExponentialSearch_tb/PROCESSADOR_ESTRUTURAL/CONTROL_PATH/currentState
add wave -noupdate -label i -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_ESTRUTURAL/DATA_PATH/i_q
add wave -noupdate -label left -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_ESTRUTURAL/DATA_PATH/left_q
add wave -noupdate -label right -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_ESTRUTURAL/DATA_PATH/right_q
add wave -noupdate -label mid -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_ESTRUTURAL/DATA_PATH/mid_q
add wave -noupdate -label address -radix hexadecimal /ExponentialSearch_tb/address_str
add wave -noupdate -label pos -radix hexadecimal /ExponentialSearch_tb/pos_str
add wave -noupdate -label done /ExponentialSearch_tb/done_str

add wave -noupdate -divider {RAM1 - ESTRUTURAL}
add wave -noupdate -label word -radix hexadecimal /ExponentialSearch_tb/word_str
add wave -noupdate -label memoryArray -radix hexadecimal /ExponentialSearch_tb/RAM1/memoryArray

add wave -noupdate -divider {PROCESSADOR COMPORTAMENTAL}
add wave -noupdate -label currentState /ExponentialSearch_tb/PROCESSADOR_COMPORTAMENTAL/currentState
add wave -noupdate -label i -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_COMPORTAMENTAL/i
add wave -noupdate -label left -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_COMPORTAMENTAL/left
add wave -noupdate -label right -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_COMPORTAMENTAL/right
add wave -noupdate -label mid -radix hexadecimal /ExponentialSearch_tb/PROCESSADOR_COMPORTAMENTAL/mid
add wave -noupdate -label address -radix hexadecimal /ExponentialSearch_tb/address_comp
add wave -noupdate -label pos -radix hexadecimal /ExponentialSearch_tb/pos_comp
add wave -noupdate -label done /ExponentialSearch_tb/done_comp

add wave -noupdate -divider {RAM2 - COMPORTAMENTAL}
add wave -noupdate -label word -radix hexadecimal /ExponentialSearch_tb/word_comp
add wave -noupdate -label memoryArray -radix hexadecimal /ExponentialSearch_tb/RAM2/memoryArray

add wave -noupdate -divider {FINALIZACAO}
add wave -noupdate -label terminado /ExponentialSearch_tb/terminado

configure wave -namecolwidth 180
configure wave -valuecolwidth 110
configure wave -justifyvalue left
configure wave -signalnamewidth 1
update
wave zoom full
