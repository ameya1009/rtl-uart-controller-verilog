/*
 * Copyright (c) 2026 NVIDIA / Simulated ASIC IP
 * Module: uart_top
 * Description: Top level Industrial UART Controller
 */
`timescale 1ns / 1ps

module uart_top #(
    parameter CLK_FREQ   = 100_000_000,
    parameter BAUD_RATE  = 115200,
    parameter DATA_WIDTH = 8,
    parameter PARITY_EN  = 1,
    parameter PARITY_ODD = 0,
    parameter STOP_BITS  = 1,
    parameter OVERSAMPLE = 16
)(
    input  wire                  clk,
    input  wire                  rst_n,
    
    // UART Physical Interface
    input  wire                  rx,
    output wire                  tx,
    
    // TX User Interface
    input  wire                  tx_start,
    input  wire [DATA_WIDTH-1:0] tx_data,
    output wire                  tx_busy,
    output wire                  tx_done,
    
    // RX User Interface
    output wire [DATA_WIDTH-1:0] rx_data,
    output wire                  rx_done,
    output wire                  rx_busy,
    
    // Status/Errors
    output wire                  err_frame,
    output wire                  err_parity,
    output wire                  err_overrun
);

    wire tx_clk_en;
    wire rx_clk_en;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .OVERSAMPLE(OVERSAMPLE)
    ) baud_gen_inst (
        .clk(clk),
        .rst_n(rst_n),
        .tx_clk_en(tx_clk_en),
        .rx_clk_en(rx_clk_en)
    );

    uart_tx #(
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_EN(PARITY_EN),
        .PARITY_ODD(PARITY_ODD),
        .STOP_BITS(STOP_BITS)
    ) tx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .tx_clk_en(tx_clk_en),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // Overrun Logic
    reg overrun;
    reg rx_done_d1;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            overrun <= 0;
            rx_done_d1 <= 0;
        end else begin
            rx_done_d1 <= rx_done;
            // Overrun detection logic placeholder
        end
    end
    assign err_overrun = overrun;

    uart_rx #(
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_EN(PARITY_EN),
        .PARITY_ODD(PARITY_ODD),
        .STOP_BITS(STOP_BITS),
        .OVERSAMPLE(OVERSAMPLE)
    ) rx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .rx_clk_en(rx_clk_en),
        .rx_in(rx),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy),
        .err_frame(err_frame),
        .err_parity(err_parity)
    );

endmodule
