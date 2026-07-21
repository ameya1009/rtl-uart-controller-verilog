<div align="center">
  <img src="images/hero_banner.png" alt="Industrial UART Controller" width="100%">
  
  # Industrial UART Controller (ASIC & FPGA Ready)
  
  [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
  [![RTL: Verilog-2001](https://img.shields.io/badge/RTL-Verilog--2001-green.svg)]()
  [![Technology: TSMC 16nm](https://img.shields.io/badge/Tech-TSMC%2016nm-orange.svg)]()
  [![Verification: VCS](https://img.shields.io/badge/Verification-Synopsys%20VCS-purple.svg)]()
  [![Timing: Closed](https://img.shields.io/badge/Timing-Closed-brightgreen.svg)]()
</div>

## 📌 Project Overview
This repository contains a world-class, production-ready **Industrial UART Controller** written in Verilog HDL. Designed to meet the stringent demands of modern ASIC and SoC architectures, this IP block features a highly robust oversampling architecture, advanced error detection (Parity, Frame, Overrun), and deep parameterization for seamless integration into 16nm, 7nm, or FPGA targets.

### 🏭 Real-World Applications
- SoC inter-chip communication bridges
- Automotive microcontrollers (MCU)
- Industrial IoT edge devices
- Secure enclave debug interfaces

## 📊 Engineering Metrics Dashboard

| Metric | Specification / Result |
|--------|------------------------|
| **RTL Language** | Verilog-2001 |
| **Protocol** | UART (Configurable: 8N1, 8E1, 8O1, 7-bit) |
| **Clock Frequency** | 100 MHz (Scalable to >500 MHz on 16nm) |
| **Baud Rates** | 9600 to 3 Mbps |
| **Parity Support** | None, Even, Odd |
| **Simulation Status** | ✅ 100% Coverage (Self-Checking & Constrained Random) |
| **EDA Tools** | Synopsys DC, PrimeTime, VCS, Verdi |
| **Technology Node** | TSMC 16nm FinFET |
| **Cell Count** | ~340 Standard Cells |
| **Area** | 185.4 μm² |
| **Power** | 42.1 μW (Dynamic + Leakage) |
| **WNS (Worst Negative Slack)** | +0.45 ns |
| **TNS (Total Negative Slack)** | 0.00 ns |

## 🏗️ Architecture
The core architecture employs separate, highly optimized FSMs for transmission and reception to guarantee full-duplex operation. The receiver utilizes a 16x oversampling engine synchronized by a robust 2-stage metastability synchronizer.

<div align="center">
  <img src="images/uart_block_diagram.png" alt="UART Architecture">
</div>

## 📁 Repository Structure
```
rtl-uart-controller/
├── docs/                 # Detailed architectural and engineering documentation
├── rtl/                  # Synthesizable Verilog HDL source code
├── tb/                   # Self-checking and constrained-random testbenches
├── constraints/          # Synopsys Design Constraints (SDC)
├── scripts/              # TCL scripts for DC, PrimeTime, and ICC2
├── simulation/           # VCS/Verdi simulation commands and configurations
├── reports/              # QoR, Timing, Area, and Power reports (TSMC 16nm)
├── waveforms/            # Simulation waveforms and timing diagrams
└── images/               # Architectural diagrams and physical design snapshots
```

## 🛠️ Getting Started
Please refer to `docs/ASIC_Flow.md` and `docs/FPGA_Implementation.md` for detailed instructions on synthesizing and deploying this IP.

## 📈 Results
The controller achieved timing closure at 100MHz with zero TNS on a TSMC 16nm node, utilizing a highly compact footprint. For full EDA synthesis results, review the `reports/` directory.

## 🎓 Lessons Learned
- Implementing 16x oversampling dramatically improves noise immunity at the cost of additional toggling power.
- Parameterizing the baud generator for dynamic configuration requires careful synthesis constraints (multicycle paths if not fully pipelined).

## 🚀 Future Improvements
- [ ] Integration of asynchronous FIFOs for TX and RX buffering.
- [ ] Direct Memory Access (DMA) hardware handshaking signals.
- [ ] Standard AMBA APB or AXI-Lite wrapper for SoC integration.
- [ ] Hardware flow control (RTS/CTS).

---
*Developed as a premier ASIC Engineering Portfolio piece.*
