# Future Improvements

- **Asynchronous FIFOs**: To decouple the CPU/AHB bus from the slow UART baud rate.
- **AXI4-Lite Interface**: Wrapping the IP in a standard ARM AXI4-Lite slave interface for seamless memory-mapped IO.
- **Auto-Baud Detection**: Implementing logic to measure the width of a sync character (e.g., 'U') and configure the baud rate dividers dynamically.
