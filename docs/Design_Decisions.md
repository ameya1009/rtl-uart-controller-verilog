# Design Decisions

## Why UART?
UART remains the ubiquitous standard for low-speed debug, sensor interfaces, and firmware bootloaders. Its minimal 2-pin requirement makes it ideal for highly constrained pinout scenarios.

## Why FSM?
A state-machine based approach cleanly separates the datapath (shift registers) from the control path. It uses less power than a purely counter-based shift mechanism and is easier to read, verify, and maintain.

## Trade-offs
- **Area vs. Robustness**: We chose 16x oversampling over 8x oversampling. This requires a larger counter and slightly more dynamic power, but greatly improves noise immunity in noisy industrial environments.
