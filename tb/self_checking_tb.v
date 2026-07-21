/*
 * Copyright (c) 2026 NVIDIA / Simulated ASIC IP
 * Module: self_checking_tb
 * Description: Automated testbench for UART Controller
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
    reg  clk;
    reg  rst_n;
    
    // TX Interfaces
    reg  tx_start;
    reg  [DATA_WIDTH-1:0] tx_data;
    wire tx_busy;
    wire tx_done;
    
    // RX Interfaces
    wire [DATA_WIDTH-1:0] rx_data;
    wire rx_done;
    wire rx_busy;
    
    // Serial Line
    wire serial_line;
    
    // Errors
    wire err_frame;
    wire err_parity;
    wire err_overrun;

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
