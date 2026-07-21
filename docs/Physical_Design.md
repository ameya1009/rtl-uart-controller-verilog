# Physical Design (RTL-to-GDSII)

This IP block is architected specifically with physical implementation (Synthesis, Place & Route) in mind.

## 1. Floorplanning and Power Grid
* **Area:** The UART logic is exceptionally small (~300 standard cells). It is typically placed as a soft-macro near the physical IO pads to minimize routing delay on the asynchronous `rx_in` pin.
* **Power Grid:** A standard M8/M9 mesh for VDD/VSS. No specialized power gating is applied directly to the macro, as leakage power is negligible ( $< 2 \mu W$ ).

## 2. Clock Tree Synthesis (CTS)
* Since we use `clk_en` for baud generation, the clock tree only routes to the `CK` pins, while the `CE` pins on the flip-flops are driven by the combinational logic of the baud generator. This prevents extreme clock skew that plagues designs using derived/gated clocks.

## 3. Timing Closure (PrimeTime)
* **Setup Checks:** Max path delay from `tx_shift_reg` to `tx` pin. Easily meets 10ns constraint.
* **Hold Checks:** Resolved automatically by the router (ICC2/Innovus) via delay buffer insertion.
* **WNS (Worst Negative Slack):** Targeted > +0.20ns.
* **TNS (Total Negative Slack):** Targeted exactly 0.00ns.

## 4. Antenna Rules and DRC
* The `rx_in` and `tx` pins are susceptible to antenna effects if routed on top-level metals for long distances to the IO pads. The physical design flow inserts antenna diodes near the UART RX synchronizer if metal area ratios exceed PDK limits.
