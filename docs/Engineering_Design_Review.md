# Engineering Design Review

## Problem Statement
Design an ultra-reliable, minimal-area Universal Asynchronous Receiver-Transmitter (UART) intellectual property (IP) block capable of being synthesized into any modern ASIC or FPGA without modification, achieving zero Total Negative Slack (TNS) at high frequencies.

## Engineering Goals
- **Deterministic Latency:** Zero wait-state translation from serial to parallel.
- **Robustness:** 100% immunity to single-cycle glitch noise on the RX pin.
- **Portability:** Strictly parameterizable Verilog-2001. No proprietary vendor primitives (e.g., Xilinx DSPs or Altera ALMs).

## Alternative Architectures Evaluated

### Alternative 1: Fractional Baud Rate Generation
* **Concept:** Use a fractional-N divider to generate a mathematically perfect baud clock, eliminating integer division truncation errors.
* **Decision:** **REJECTED.** Fractional dividers require complex accumulators and phase interpolators, drastically increasing area. For standard UART baud rates (up to 3Mbps) operating on standard SoC clocks (e.g., 100MHz), the integer division error is $\le 1\%$, which is easily absorbed by the 16x oversampling scheme.

### Alternative 2: Gated Clocking for Low Power
* **Concept:** Generate actual clock signals for TX and RX using standard logic gates, shutting them off during IDLE to save power.
* **Decision:** **REJECTED.** Gated clocks implemented at the RTL level create horrific clock tree synthesis (CTS) issues, massive clock skew, and hold-time violations. We selected a strictly synchronous architecture using `clk_en` pulses, leaving clock gating to the synthesis tool's automated Integrated Clock Gating (ICG) cell insertion.

## Selected Architecture
A fully synchronous design divided into three explicit modules:
1. `baud_generator`: A free-running dual-counter system issuing 1-cycle enable pulses.
2. `uart_tx`: A shift-register fed by a parameterized FSM.
3. `uart_rx`: A 16x oversampling FSM fed by a 2-stage metastability synchronizer.

## Risk Assessment
* **Metastability:** `rx_in` is asynchronous to the SoC clock. 
  * *Mitigation:* A standard, aggressively placed 2-Flop synchronizer. In physical design, these two flops must be placed contiguously without logical interference to minimize MTBF (Mean Time Between Failures).
* **Reset Recovery:** 
  * *Mitigation:* The design mandates synchronous resets (`rst_n`). This eliminates reset-recovery timing violations across clock domains entirely.
