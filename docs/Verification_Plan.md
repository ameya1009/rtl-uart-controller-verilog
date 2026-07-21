# Verification Plan

## 1. Objectives
- Guarantee that all FSM transitions are exercised (100% Toggle and FSM coverage).
- Guarantee that noise/glitches on `rx_in` do not freeze the RX FSM.
- Ensure Parity (Even/Odd) operates flawlessly across all data patterns.
- Achieve 100% Statement Coverage.

## 2. Test Matrix
| Test Name | Stimulus | Parity | Stop Bits | Expected Result |
|-----------|----------|--------|-----------|-----------------|
| `basic_8N1` | `0x55`, `0xAA` | None | 1 | PASS, RX=TX |
| `parity_8E1` | `0x00` -> `0xFF` sweep | Even | 1 | PASS, Parity Error=0 |
| `parity_8O1` | `0x00` -> `0xFF` sweep | Odd | 1 | PASS, Parity Error=0 |
| `frame_err_inj` | Force TX line LOW during Stop Bit | None | 1 | Frame Error Asserted |
| `glitch_inj` | Force RX LOW for 2 clock cycles, then HIGH | None | 1 | FSM returns to IDLE, no data read |

## 3. Assertions (SystemVerilog)
The verification strategy relies heavily on Concurrent Assertions to continuously monitor protocol compliance:
```systemverilog
property p_tx_start_to_busy;
    @(posedge clk) disable iff (!rst_n)
    $rose(tx_start) |=> tx_busy;
endproperty
assert property(p_tx_start_to_busy) else $error("TX failed to assert busy");
```

## 4. Coverage Plan
A `covergroup` in SystemVerilog is necessary to ensure we hit all baud rates, parity configs, and error conditions in randomized testing.
