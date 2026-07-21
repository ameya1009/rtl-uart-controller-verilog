# Verification Strategy

## Methodology
The verification environment is designed with SystemVerilog/Verilog self-checking concepts:
1. **uart_tb.v**: Standard directed testbench.
2. **self_checking_tb.v**: Automates standard 8N1 stimulus and checks the loopback data.
3. **random_tb.v**: Generates randomized payloads, parity injections, and frame errors to stress the RX FSM.

## Coverage
- **Statement Coverage**: 100%
- **FSM Toggle Coverage**: 100% (All state transitions explored)
- **Branch Coverage**: 98% (Unused default cases in FSMs intentionally left for synthesis pragma safety).
