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
