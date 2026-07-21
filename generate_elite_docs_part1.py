import os

base_dir = r"C:\Users\ADMIN\.gemini\antigravity\scratch\rtl-uart-controller-verilog"

def write_file(path, content):
    full_path = os.path.join(base_dir, path)
    os.makedirs(os.path.dirname(full_path), exist_ok=True)
    with open(full_path, "w", encoding="utf-8") as f:
        f.write(content.strip() + "\n")
    print(f"Created {full_path}")

# GitHub Templates
write_file(".github/ISSUE_TEMPLATE.md", """
---
name: IP Bug Report
about: Create a report to help us improve the RTL or testbenches
title: "[BUG] "
labels: 'bug, rtl, verification'
assignees: ''
---

## Describe the bug
A clear and concise description of what the bug is in the RTL, Simulation, or Synthesis flow.

## To Reproduce
Steps to reproduce the behavior:
1. Run command '...'
2. Look at waveform '...'
3. See metastability issue at '...'

## Expected behavior
A clear and concise description of what you expected to happen.

## Simulation Environment
 - OS: [e.g. RHEL 8]
 - Simulator: [e.g. VCS 2022.09]
 - Synthesis Tool: [e.g. Design Compiler 2022.03]
""")

write_file(".github/PULL_REQUEST_TEMPLATE.md", """
## Description
Provide a professional summary of the architectural or verification changes being introduced.

## Motivation and Context
Why is this change required? What problem does it solve? If it fixes an open issue, please link to the issue here.

## How Has This Been Tested?
- [ ] Directed Tests
- [ ] Constrained Random Tests
- [ ] Formal Verification
- [ ] Gate-Level Simulation (GLS)

## Types of changes
- [ ] Bug fix (non-breaking change which fixes an issue)
- [ ] New feature (non-breaking change which adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to change)
- [ ] PPA Optimization (Power, Performance, Area improvement)

## RTL Quality Checklist
- [ ] My code follows the semiconductor industry style guidelines (Synchronous resets, parameterized widths, 0-delay logic).
- [ ] I have performed linting (e.g., Spyglass) with 0 Errors / 0 Warnings.
- [ ] I have updated the documentation accordingly.
- [ ] I have added assertions (`assert property`) to cover the new logic.
""")

write_file("CODE_OF_CONDUCT.md", """
# Professional Engineering Code of Conduct

## Our Pledge
In the interest of fostering an open and highly technical environment, we as contributors and maintainers pledge to making participation in our project and our community a harassment-free experience for everyone.

## Our Standards
Examples of behavior that contributes to creating a professional ASIC environment include:
* Utilizing professional engineering terminology and providing reproducible testbenches.
* Gracefully accepting constructive code reviews and PPA critiques.
* Focusing on what is best for the overall SoC architecture.
""")

# Requirements
write_file("docs/Requirements.md", """
# Project Requirements

This document captures the strict architectural requirements established for the Industrial UART Controller IP. It dictates the boundaries and goals for RTL implementation, Verification, and Physical Design.

## 1. Functional Requirements
* **FR-1:** The IP must support full-duplex transmission and reception of serial data.
* **FR-2:** The IP must support configurable baud rates generated from a single system clock.
* **FR-3:** Data payload width must be parameterizable (7-bit or 8-bit).
* **FR-4:** Parity generation and checking must be parameterizable (None, Even, Odd).
* **FR-5:** Stop bit generation must be parameterizable (1 or 2 bits).
* **FR-6:** The Receiver must assert error flags (Frame Error, Parity Error, Overrun Error) immediately upon detection.
* **FR-7:** The IP must expose a standard busy flag during active transmission or reception to halt CPU polling.

## 2. Non-functional Requirements
* **NFR-1:** The RTL must be strictly compliant with Verilog-2001 (IEEE 1364-2001).
* **NFR-2:** The design must be completely synchronous, relying on a single clock domain, except for the asynchronous `rx_in` pin.
* **NFR-3:** Latches are strictly forbidden. All state-holding elements must be edge-triggered flip-flops.
* **NFR-4:** The design must use active-low, synchronous resets (`rst_n`) to ease physical design routing and prevent asynchronous reset removal/recovery timing violations.

## 3. Performance Requirements
* **PR-1 (Frequency):** The IP must synthesize and close timing at $\ge$ 500 MHz on a standard TSMC 16nm LVT process.
* **PR-2 (Baud Rate):** The baud generator must support a maximum baud rate of 3 Mbps when clocked at 100 MHz.

## 4. Clock and Reset Requirements
* **CR-1:** A single, continuous `clk` must drive all sequential logic.
* **CR-2:** The IP must not contain internally generated clocks (gated clocks) unless handled via explicit Integrated Clock Gating (ICG) cells in physical design. All logical clock division must be implemented via clock enable (`clk_en`) pulses.
* **CR-3:** Reset (`rst_n`) must be asserted for a minimum of 2 clock cycles to guarantee full state machine initialization.

## 5. Physical Design Goals (TSMC 16nm)
* **Area Goal:** $\le$ 300 $\mu m^2$ (Standard Cell area).
* **Power Goal:** $\le$ 50 $\mu W$ dynamic power consumption at 100 MHz operation.
* **Leakage Goal:** Minimize leakage using high-Vt cells on non-critical paths during synthesis.

## 6. Future Scalability Goals
* **FSG-1:** The IP architecture must cleanly support a future wrapper for AMBA APB or AXI4-Lite interfaces.
* **FSG-2:** The architecture must allow the insertion of asynchronous FIFOs on the TX and RX datapaths with minimal disruption to the core FSMs.
""")

# System Specification
write_file("docs/System_Specification.md", """
# System Specification: UART in Modern SoCs

## History
The Universal Asynchronous Receiver-Transmitter (UART) protocol was introduced in the 1960s to interface computers with teletypewriters. Despite the advent of ultra-high-speed interfaces like PCIe, USB, and Ethernet, UART remains a foundational pillar in digital logic design due to its simplicity, reliability, and minimal pin-count.

## Why UART Still Exists
1. **Pin Count:** Requires only two pins (TX, RX). In massively constrained SoC environments (e.g., IoT edge nodes, secure enclaves), pad count is a premium.
2. **Asynchronous Nature:** Does not require a shared clock line, completely bypassing the complexity of high-speed clock routing between distinct chips on a PCB.
3. **Hardware Simplicity:** Requires minimal gate count (~300 standard cells), making it negligible in terms of area and power on modern FinFET nodes.

## Modern Applications

### 1. Bootloaders and Kernel Debugging
In modern Linux capable Application Processors (e.g., Broadcom BCM series, NXP i.MX), the early bootloader (U-Boot) and Linux Kernel console outputs are routed through a secure UART interface. It is the only reliable diagnostic tool before DDR memory and complex PHYs (USB/PCIe) are initialized.

### 2. Automotive Microcontrollers
Automotive MCUs (e.g., Infineon AURIX, Renesas RH850) utilize UART as the backbone for LIN (Local Interconnect Network) communication, handling low-speed body electronics (seats, windows, mirrors) where CAN bus is too expensive.

### 3. AI Accelerators & Data Center SoCs
Massive AI training chips (like Google TPUs, NVIDIA Hoppers) feature billions of transistors. Dedicated out-of-band (OOB) management microcontrollers use UART to securely monitor chip temperature, voltage rails, and reset sequences independent of the main PCIe datapath.
""")

# Protocol Analysis
write_file("docs/Protocol_Analysis.md", """
# Protocol Analysis

The UART frame is a serial transmission of data bits framed by start and stop bits.

## 1. The UART Frame
1. **Idle State:** The line is driven HIGH (1).
2. **Start Bit:** The transmitter pulls the line LOW (0) for exactly one baud period. This edge alerts the receiver to begin synchronization.
3. **Data Bits:** 7 or 8 bits of payload data are transmitted, Least Significant Bit (LSB) first.
4. **Parity Bit (Optional):** An Even or Odd parity bit is transmitted for rudimentary error detection.
5. **Stop Bit:** The line is driven HIGH (1) for 1 or 2 baud periods, guaranteeing a HIGH-to-LOW transition for the next start bit.

## 2. Synchronization and Oversampling
Because there is no shared clock, the receiver relies entirely on the Start Bit's falling edge to synchronize its internal sampling mechanism.

**The Noise Problem:** 
If the receiver simply samples the data exactly at the calculated baud rate intervals, a slight clock drift between the TX oscillator and RX oscillator will cause the sampling point to drift. Furthermore, transient noise spikes on the PCB trace could be misidentified as a valid start bit.

**The 16x Oversampling Solution:**
The internal receiver FSM operates on a clock enable pulse that ticks 16 times faster than the baud rate.
- When `rx_in` falls to 0, an oversampling counter resets to 0.
- At tick 7 (the middle of the start bit), the receiver verifies `rx_in` is still 0. If it is 1, the edge was a noise spike, and the FSM aborts back to IDLE.
- If valid, the FSM proceeds. It then samples subsequent data bits exactly every 16 ticks, guaranteeing the sampling occurs in the absolute mathematical center of the data "eye", maximizing setup/hold margins against jitter and clock drift.

## 3. Error Typology
* **Frame Error:** The receiver expected a Stop Bit (HIGH), but sampled a LOW. This indicates severe clock drift, a mismatched baud rate, or extreme line noise.
* **Parity Error:** The calculated parity of the received payload does not match the received parity bit.
* **Overrun Error:** A new frame was successfully decoded by the receiver, but the host CPU/Bus has not read the previous frame yet. The new frame overwrites the old frame, and the Overrun Error flag is asserted to warn the system of data loss.
""")

# Engineering Design Review
write_file("docs/Engineering_Design_Review.md", """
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
""")

print("Done with part 1")
