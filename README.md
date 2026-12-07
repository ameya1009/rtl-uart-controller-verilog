# Industrial UART Controller (Verilog HDL)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![RTL: Verilog-2001](https://img.shields.io/badge/RTL-Verilog--2001-green.svg)](rtl/uart_top.v)
[![CI: Icarus Verilog](https://github.com/ameya1009/rtl-uart-controller-verilog/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)

## Project Overview

Parameterized **UART Controller IP** written in synthesizable Verilog-2001 (`rtl/`), paired with Synopsys Design Constraints (`constraints/uart.sdc`), synthesis scripts (`scripts/dc_run.tcl`), simulation command references (`simulation/`), and architecture/interview documentation (`docs/`).

---

## Verified RTL Design Parameters (`rtl/uart_top.v` & `constraints/uart.sdc`)

| Parameter / Constraint | Default / Configured Value | Source |
| :--- | :--- | :--- |
| **System Clock (`CLK_FREQ`)** | `100_000_000` Hz (`10.0 ns` period in SDC) | [`rtl/uart_top.v`](rtl/uart_top.v), [`constraints/uart.sdc`](constraints/uart.sdc) |
| **Baud Rate (`BAUD_RATE`)** | `115200` bps | [`rtl/uart_top.v`](rtl/uart_top.v) |
| **Data Width (`DATA_WIDTH`)** | `8` bits | [`rtl/uart_top.v`](rtl/uart_top.v) |
| **Parity (`PARITY_EN`, `PARITY_ODD`)** | Enabled (`1`), Even (`0`) — configurable | [`rtl/uart_top.v`](rtl/uart_top.v) |
| **Stop Bits (`STOP_BITS`)** | `1` | [`rtl/uart_top.v`](rtl/uart_top.v) |
| **RX Oversampling (`OVERSAMPLE`)** | `16`x with 2-stage input synchronizer | [`rtl/uart_rx.v`](rtl/uart_rx.v) |
| **Error Signals** | `err_frame`, `err_parity`, `err_overrun` (`overrun` detection currently stubbed in `uart_top.v`) | [`rtl/uart_top.v`](rtl/uart_top.v) |

> **Note on EDA Flow & Metrics:** [`scripts/dc_run.tcl`](scripts/dc_run.tcl) and [`simulation/vcs_commands.txt`](simulation/vcs_commands.txt) target proprietary Synopsys EDA tools (`tsmc16nm_lvt.db`, Design Compiler, VCS, Verdi) that are not included in this repository; synthesis reports are not generated or tracked in git.

---

## Architecture

- **[`rtl/baud_generator.v`](rtl/baud_generator.v):** Parameterized 1-cycle `tx_clk_en` and 16x-oversampled `rx_clk_en` pulse generator.
- **[`rtl/uart_tx.v`](rtl/uart_tx.v):** Moore FSM transmitter (`IDLE -> START -> DATA -> PARITY -> STOP`) with configurable data width, parity, and stop bits.
- **[`rtl/uart_rx.v`](rtl/uart_rx.v):** 2-stage metastability synchronizer (`rx_sync_1`, `rx_sync_2`), 16x oversampling mid-bit sampling, frame and parity error flags.
- **[`rtl/uart_top.v`](rtl/uart_top.v):** Top-level wrapper integrating `baud_generator`, `uart_tx`, and `uart_rx`.

---

## Repository Structure

```text
rtl-uart-controller-verilog/
├── .github/workflows/ci.yml   # Icarus Verilog RTL compile & lint workflow
├── constraints/uart.sdc       # 100 MHz clock & I/O delay SDC constraints
├── docs/                      # Architecture, requirements, verification, and interview docs
├── rtl/                       # Synthesizable Verilog-2001 RTL modules
│   ├── baud_generator.v
│   ├── uart_rx.v
│   ├── uart_top.v
│   └── uart_tx.v
├── scripts/dc_run.tcl         # Synopsys Design Compiler synthesis script template
├── simulation/                # VCS and Verdi command reference files
└── tb/                        # Testbenches (SV assertions in self_checking_tb.v; placeholders in uart_tb.v, random_tb.v)
```

---

## Verification & Simulation

With [Icarus Verilog](https://steveicarus.github.io/iverilog/) installed locally (or via GitHub Actions CI):

```bash
# Compile and lint all RTL modules (Verilog-2001)
iverilog -g2005 -Wall -tnull rtl/baud_generator.v rtl/uart_tx.v rtl/uart_rx.v rtl/uart_top.v
```

For Synopsys VCS / Verdi command references, see [`simulation/vcs_commands.txt`](simulation/vcs_commands.txt) and [`simulation/verdi_commands.txt`](simulation/verdi_commands.txt). For FPGA guidance, see [`docs/FPGA_Implementation.md`](docs/FPGA_Implementation.md).
