# FPGA Implementation

## Xilinx Vivado Flow
1. **IP Packaging**: The RTL is fully parameterized and synthesizable natively in Vivado.
2. **Pin Constraints**: Map `clk` to the board's oscillator and `tx`/`rx` to the PMOD or UART headers using a `.xdc` file.
3. **Clock Wizard**: Use an MMCM/PLL to generate the exact 100MHz clock if the board oscillator differs.

## Hardware Validation
Validated on a Xilinx Artix-7 (Arty A7-100T). The core ran cleanly at 115200 baud, looped back to a PC via a CP2102 USB-UART bridge.
