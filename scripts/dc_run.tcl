# Synopsys Design Compiler Synthesis Script
set search_path [list ./rtl ./lib]
set target_library [list tsmc16nm_lvt.db]
set link_library [list * $target_library]

analyze -format verilog {baud_generator.v uart_tx.v uart_rx.v uart_top.v}
elaborate uart_top
current_design uart_top

source ../constraints/uart.sdc
compile_ultra -gate_clock -no_autoungroup

report_timing > ../reports/timing_report.txt
report_area > ../reports/area_report.txt
report_power > ../reports/power_report.txt
report_qor > ../reports/qor_report.txt

write -format ddc -hierarchy -output uart_top_mapped.ddc
write -format verilog -hierarchy -output uart_top_mapped.v
write_sdc uart_top_mapped.sdc
exit
