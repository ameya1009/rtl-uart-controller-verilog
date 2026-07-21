# Engineering Challenges

## 1. Metastability in Asynchronous Domains
The asynchronous nature of the UART protocol means the start bit can arrive at any phase relative to the internal receiver clock.
**Solution**: A robust two-flop synchronizer was placed directly on the `rx_in` pin to mitigate MTBF (Mean Time Between Failures). 

## 2. Timing Closure on Configurable Counters
Allowing the baud generator to support a wide range of frequencies (up to 3Mbps on a 100MHz clock) required wide arithmetic counters.
**Solution**: The counter logic was synthesized with TSMC 16nm LVT cells, ensuring the 32-bit adders easily met the 10ns clock period constraint.

## 3. Oversampling Alignment
Sampling data too early or too late in the bit period increases the bit error rate (BER) when clock drift occurs between TX and RX.
**Solution**: A 16x oversampling scheme triggers exactly at the 8th tick to sample exactly at the eye's maximum width.
