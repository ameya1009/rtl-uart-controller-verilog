/*
 * Copyright (c) 2026 NVIDIA / Simulated ASIC IP
 * All rights reserved.
 *
 * Module: baud_generator
 * Description: Generates baud rate enable pulses for TX and RX (oversampled).
 *
 * Parameterization:
 *  CLK_FREQ   - System clock frequency in Hz
 *  BAUD_RATE  - Desired baud rate in bps
 *  OVERSAMPLE - Oversampling factor for RX (default 16)
 */

`timescale 1ns / 1ps

module baud_generator #(
    parameter integer CLK_FREQ   = 100_000_000,
    parameter integer BAUD_RATE  = 115200,
    parameter integer OVERSAMPLE = 16
)(
    input  wire clk,
    input  wire rst_n,
    
    // Enables are strictly 1-cycle pulses
    output wire tx_clk_en,
    output wire rx_clk_en
);

    // Calculate maximum counter values based on frequencies
    localparam integer RX_MAX = CLK_FREQ / (BAUD_RATE * OVERSAMPLE);
    localparam integer TX_MAX = CLK_FREQ / BAUD_RATE;

    // Determine widths needed for counters
    localparam integer RX_WIDTH = $clog2(RX_MAX);
    localparam integer TX_WIDTH = $clog2(TX_MAX);

    reg [RX_WIDTH-1:0] rx_counter;
    reg [TX_WIDTH-1:0] tx_counter;
    
    reg rx_en_reg;
    reg tx_en_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_counter <= {RX_WIDTH{1'b0}};
            rx_en_reg  <= 1'b0;
        end else begin
            if (rx_counter == RX_MAX - 1) begin
                rx_counter <= {RX_WIDTH{1'b0}};
                rx_en_reg  <= 1'b1;
            end else begin
                rx_counter <= rx_counter + 1'b1;
                rx_en_reg  <= 1'b0;
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_counter <= {TX_WIDTH{1'b0}};
            tx_en_reg  <= 1'b0;
        end else begin
            if (tx_counter == TX_MAX - 1) begin
                tx_counter <= {TX_WIDTH{1'b0}};
                tx_en_reg  <= 1'b1;
            end else begin
                tx_counter <= tx_counter + 1'b1;
                tx_en_reg  <= 1'b0;
            end
        end
    end

    assign rx_clk_en = rx_en_reg;
    assign tx_clk_en = tx_en_reg;

endmodule
