onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /calculator_tb/clk
add wave -noupdate /calculator_tb/start
add wave -noupdate /calculator_tb/accept
add wave -noupdate /calculator_tb/reset
add wave -noupdate /calculator_tb/sw
add wave -noupdate /calculator_tb/result
add wave -noupdate /calculator_tb/stage
add wave -noupdate /calculator_tb/dut/a
add wave -noupdate /calculator_tb/dut/b
add wave -noupdate /calculator_tb/dut/op
add wave -noupdate /calculator_tb/dut/operand_num
add wave -noupdate /calculator_tb/dut/save_a
add wave -noupdate /calculator_tb/dut/save_b
add wave -noupdate /calculator_tb/dut/save_op
add wave -noupdate /calculator_tb/dut/selector/n
add wave -noupdate /calculator_tb/dut/selector/a
add wave -noupdate /calculator_tb/dut/selector/b
add wave -noupdate /calculator_tb/dut/selector/c
add wave -noupdate /calculator_tb/dut/selector/d
add wave -noupdate /calculator_tb/dut/selector/e
add wave -noupdate /calculator_tb/dut/selector/f
add wave -noupdate /calculator_tb/dut/selector/g
add wave -noupdate /calculator_tb/dut/selector/h
add wave -noupdate /calculator_tb/dut/selector/s
add wave -noupdate /calculator_tb/dut/selector/o
add wave -noupdate /calculator_tb/finished
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {290 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {140 ps} {1140 ps}
