# Microarchitecture

## 1. Baud Generator
**Purpose:** Generate strict 1-cycle pulses for TX and RX logic.
* **TX Logic:** Counts up to `(CLK_FREQ / BAUD_RATE) - 1`.
* **RX Logic:** Counts up to `(CLK_FREQ / (BAUD_RATE * OVERSAMPLE)) - 1`.
* **Parameterization:** Because the baud rates are generated using integer math, truncation errors can occur. A static timing verification (assertion) ensures that `(CLK_FREQ % BAUD_RATE)` does not violate a 2% timing variance threshold.

## 2. UART Transmitter (TX) FSM
**State Machine Details:**
* `IDLE`: Holds the TX line HIGH. Loads `tx_data` into a shift register upon `tx_start`.
* `START`: Pulls TX LOW. Resets bit index counter.
* `DATA`: Shifts data out LSB first. Stays in this state for `DATA_WIDTH` cycles.
* `PARITY`: (Conditional State). Asserts Even or Odd parity bit.
* `STOP`: Drives TX HIGH. Stays in this state for `STOP_BITS` cycles.

## 3. UART Receiver (RX) FSM & Synchronizer
**Metastability Synchronizer:**
```verilog
    reg rx_sync_1, rx_sync_2;
    always @(posedge clk) begin
        if (!rst_n) {rx_sync_2, rx_sync_1} <= 2'b11; // Idle state is high
        else        {rx_sync_2, rx_sync_1} <= {rx_sync_1, rx_in};
    end
```
**State Machine Details:**
* Operates exactly like the TX FSM, but driven by `rx_clk_en`.
* **Oversampling Logic:** An internal 5-bit counter `os_cnt` tracks the 16 sub-ticks per baud cycle. 
  * At `os_cnt == 7` during the START state, we verify it is not a glitch.
  * At `os_cnt == 15` during all other states, we capture the bit and advance the state.

## 4. Error Detection Logic
* **Frame Error:** If the FSM reaches the STOP state and samples a `0` instead of a `1`.
* **Parity Error:** If the FSM reaches the PARITY state and the sampled bit `!= ^shift_reg`.
