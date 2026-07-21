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
