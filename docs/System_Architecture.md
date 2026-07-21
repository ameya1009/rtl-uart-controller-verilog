# System Architecture

## Overview
The architecture is aggressively partitioned into three core sub-modules, tied together by a top-level wrapper. This modularity ensures that the FSMs can be verified independently of the clock-divider logic.

## Signal Flow Diagram

```mermaid
graph TD
    subgraph SoC_Interface
        clk(System Clock)
        rst_n(System Reset)
        tx_data(TX Data [7:0])
        tx_start(TX Start)
        rx_data(RX Data [7:0])
        status(Busy/Done/Error Flags)
    end

    subgraph UART_Top
        B[Baud Generator]
        TX[UART Transmitter]
        RX[UART Receiver]
    end

    subgraph Physical_Interface
        tx_pin(TX Pin)
        rx_pin(RX Pin)
    end

    clk --> B
    rst_n --> B
    clk --> TX
    clk --> RX
    
    tx_start --> TX
    tx_data --> TX
    
    B -- tx_clk_en --> TX
    B -- rx_clk_en --> RX
    
    TX -- tx --> tx_pin
    rx_pin -- rx --> RX
    
    RX -- rx_data --> rx_data
    RX -- rx_done, rx_busy, err --> status
    TX -- tx_busy, tx_done --> status
```

## Clock and Reset Tree
* **Clock Tree:** The `clk` pin routes directly to the clock pins of every flip-flop. There are no clock dividers in the physical clock path. The Baud Generator purely drives logical enables (`tx_clk_en`, `rx_clk_en`) which feed into the `CE` (Clock Enable) pins of standard cells during physical design.
* **Reset Tree:** The `rst_n` pin routes directly to the asynchronous/synchronous clear pins of the flip-flops. We enforce a strictly synchronous active-low reset methodology to guarantee deterministic reset de-assertion timing.
