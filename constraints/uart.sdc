# Standard Synopsys Design Constraints (SDC)
set sdc_version 2.0
set_units -time ns -resistance kOhm -capacitance pF -voltage V -current mA

# Clock Definition (100MHz = 10ns period)
create_clock -name "clk" -period 10.0 [get_ports clk]
set_clock_uncertainty 0.2 [get_clocks clk]
set_clock_transition 0.1 [get_clocks clk]

# Inputs
set_input_delay -clock clk -max 2.0 [get_ports {tx_start tx_data rx rst_n}]
set_input_delay -clock clk -min 0.5 [get_ports {tx_start tx_data rx rst_n}]

# Outputs
set_output_delay -clock clk -max 2.0 [get_ports {tx tx_busy tx_done rx_data rx_done rx_busy err_frame err_parity err_overrun}]
set_output_delay -clock clk -min 0.5 [get_ports {tx tx_busy tx_done rx_data rx_done rx_busy err_frame err_parity err_overrun}]

# Design Rules
set_max_transition 0.5 [current_design]
set_max_fanout 20 [current_design]
set_max_capacitance 0.5 [current_design]
