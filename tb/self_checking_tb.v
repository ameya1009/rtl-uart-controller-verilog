/*
 * Copyright (c) 2026 NVIDIA / Simulated ASIC IP
 * Module: self_checking_tb
 * Description: Automated testbench for UART Controller using SV Assertions
 */
`timescale 1ns / 1ps

module self_checking_tb;

    // Parameters
    parameter CLK_FREQ   = 100_000_000;
    parameter BAUD_RATE  = 115200;
    parameter DATA_WIDTH = 8;
    parameter PARITY_EN  = 1;
    parameter PARITY_ODD = 0;
    parameter STOP_BITS  = 1;
    
    // Testbench Signals
    logic clk;
    logic rst_n;
    
    // TX Interfaces
    logic tx_start;
    logic [DATA_WIDTH-1:0] tx_data;
    logic tx_busy;
    logic tx_done;
    
    // RX Interfaces
    logic [DATA_WIDTH-1:0] rx_data;
    logic rx_done;
    logic rx_busy;
    
    // Serial Line
    logic serial_line;
    
    // Errors
    logic err_frame;
    logic err_parity;
    logic err_overrun;

    // DUT
    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_EN(PARITY_EN),
        .PARITY_ODD(PARITY_ODD),
        .STOP_BITS(STOP_BITS)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .rx(serial_line),
        .tx(serial_line), // loopback
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy),
        .err_frame(err_frame),
        .err_parity(err_parity),
        .err_overrun(err_overrun)
    );

    // Clock Generation
    initial clk = 0;
    always #5 clk = ~clk;

    // SystemVerilog Assertions
    property p_tx_busy_assertion;
        @(posedge clk) disable iff (!rst_n)
        $rose(tx_start) |=> tx_busy;
    endproperty
    assert property(p_tx_busy_assertion) else $error("TX failed to assert busy");

    property p_no_simultaneous_done;
        @(posedge clk) disable iff (!rst_n)
        not (tx_done && rx_done && tx_start);
    endproperty
    assert property(p_no_simultaneous_done) else $warning("TX and RX done simultaneously during start");

    // Test sequence
    integer errors = 0;
    
    initial begin
        $dumpfile("uart_waves.vcd");
        $dumpvars(0, self_checking_tb);
        
        // Init
        rst_n    = 0;
        tx_start = 0;
        tx_data  = 0;
        
        #100;
        rst_n = 1;
        #100;
        
        // Test Case 1: Send 0x55
        $display("[%t] TEST 1: Sending 0x55", $time);
        tx_data  = 8'h55;
        tx_start = 1;
        #10;
        tx_start = 0;
        
        // Wait for rx done
        @(posedge rx_done);
        #10;
        if (rx_data !== 8'h55) begin
            $display("ERROR: Expected 0x55, got 0x%h", rx_data);
            errors = errors + 1;
        end else begin
            $display("[%t] TEST 1 PASSED", $time);
        end
        
        // Test Case 2: Send 0xAA
        #1000;
        $display("[%t] TEST 2: Sending 0xAA", $time);
        tx_data  = 8'hAA;
        tx_start = 1;
        #10;
        tx_start = 0;
        
        @(posedge rx_done);
        #10;
        if (rx_data !== 8'hAA) begin
            $display("ERROR: Expected 0xAA, got 0x%h", rx_data);
            errors = errors + 1;
        end else begin
            $display("[%t] TEST 2 PASSED", $time);
        end
        
        if (errors == 0)
            $display("SIMULATION PASSED");
        else
            $display("SIMULATION FAILED with %0d errors", errors);
            
        $finish;
    end

endmodule
