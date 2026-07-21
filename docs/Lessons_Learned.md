# Lessons Learned

## Protocol Implementation
While UART is conceptually simple, implementing edge-case handling (e.g., noise spikes masquerading as a start bit) requires a state machine that can abort and return to IDLE gracefully.

## CDC Considerations
Never skip standard Clock Domain Crossing (CDC) checks. Even if the environment is "mostly synchronous," external interfaces are always asynchronous. Linting and CDC tools (e.g., SpyGlass) are essential.
