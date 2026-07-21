/*
 * Copyright (c) 2026 NVIDIA / Simulated ASIC IP
 * Module: uart_rx
 * Description: UART Receiver with 16x oversampling, parity, and error detection.
 */
`timescale 1ns / 1ps

module uart_rx #(
    parameter DATA_WIDTH = 8,
    parameter PARITY_EN  = 1,
    parameter PARITY_ODD = 0,
    parameter STOP_BITS  = 1,
    parameter OVERSAMPLE = 16
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  rx_clk_en,
    input  wire                  rx_in,
    
    output reg  [DATA_WIDTH-1:0] rx_data,
    output reg                   rx_done,
    output reg                   rx_busy,
    output reg                   err_frame,
    output reg                   err_parity
);

    // Metastability Synchronizer
    reg rx_sync_1, rx_sync_2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) {rx_sync_2, rx_sync_1} <= 2'b11;
        else        {rx_sync_2, rx_sync_1} <= {rx_sync_1, rx_in};
    end

    localparam IDLE   = 3'b000;
    localparam START  = 3'b001;
    localparam DATA   = 3'b010;
    localparam PARITY = 3'b011;
    localparam STOP   = 3'b100;

    reg [2:0] state, next_state;
    reg [4:0] os_cnt, next_os_cnt;
    reg [2:0] bit_idx, next_bit_idx;
    reg [DATA_WIDTH-1:0] shift_reg, next_shift_reg;
    reg next_err_frame, next_err_parity;
    reg expected_parity, next_expected_parity;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            os_cnt     <= 0;
            bit_idx    <= 0;
            shift_reg  <= 0;
            rx_data    <= 0;
            err_frame  <= 0;
            err_parity <= 0;
        end else if (rx_clk_en) begin
            state      <= next_state;
            os_cnt     <= next_os_cnt;
            bit_idx    <= next_bit_idx;
            shift_reg  <= next_shift_reg;
            err_frame  <= next_err_frame;
            err_parity <= next_err_parity;
            
            if (next_state == IDLE && state == STOP)
                rx_data <= shift_reg;
        end
    end

    always @(*) begin
        next_state      = state;
        next_os_cnt     = os_cnt;
        next_bit_idx    = bit_idx;
        next_shift_reg  = shift_reg;
        next_err_frame  = err_frame;
        next_err_parity = err_parity;
        
        rx_busy = (state != IDLE);
        rx_done = 1'b0;

        case (state)
            IDLE: begin
                next_err_frame  = 1'b0;
                next_err_parity = 1'b0;
                if (rx_sync_2 == 1'b0) begin
                    next_state  = START;
                    next_os_cnt = 0;
                end
            end
            START: begin
                if (next_os_cnt == (OVERSAMPLE/2) - 1) begin
                    if (rx_sync_2 == 1'b0) begin
                        next_os_cnt = 0;
                        next_state  = DATA;
                        next_bit_idx = 0;
                    end else begin
                        next_state = IDLE;
                    end
                end else begin
                    next_os_cnt = os_cnt + 1;
                end
            end
            DATA: begin
                if (next_os_cnt == OVERSAMPLE - 1) begin
                    next_os_cnt = 0;
                    next_shift_reg = {rx_sync_2, shift_reg[DATA_WIDTH-1:1]};
                    if (bit_idx == DATA_WIDTH - 1) begin
                        next_state = PARITY_EN ? PARITY : STOP;
                        next_bit_idx = 0;
                    end else begin
                        next_bit_idx = bit_idx + 1;
                    end
                end else begin
                    next_os_cnt = os_cnt + 1;
                end
            end
            PARITY: begin
                if (next_os_cnt == OVERSAMPLE - 1) begin
                    next_os_cnt = 0;
                    if (PARITY_ODD)
                        next_err_parity = (rx_sync_2 == ^shift_reg);
                    else
                        next_err_parity = (rx_sync_2 != ^shift_reg);
                    next_state = STOP;
                end else begin
                    next_os_cnt = os_cnt + 1;
                end
            end
            STOP: begin
                if (next_os_cnt == OVERSAMPLE - 1) begin
                    next_os_cnt = 0;
                    if (rx_sync_2 == 1'b0)
                        next_err_frame = 1'b1;
                    
                    if (bit_idx == STOP_BITS - 1) begin
                        next_state = IDLE;
                        rx_done    = 1'b1;
                    end else begin
                        next_bit_idx = bit_idx + 1;
                    end
                end else begin
                    next_os_cnt = os_cnt + 1;
                end
            end
            default: next_state = IDLE;
        endcase
    end
endmodule
