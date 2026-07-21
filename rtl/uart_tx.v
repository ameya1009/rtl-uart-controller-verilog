/*
 * Copyright (c) 2026 NVIDIA / Simulated ASIC IP
 * Module: uart_tx
 * Description: UART Transmitter with configurable parity and stop bits.
 */
`timescale 1ns / 1ps

module uart_tx #(
    parameter DATA_WIDTH = 8,
    parameter PARITY_EN  = 1,
    parameter PARITY_ODD = 0,
    parameter STOP_BITS  = 1
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  tx_clk_en,
    input  wire                  tx_start,
    input  wire [DATA_WIDTH-1:0] tx_data,
    
    output reg                   tx,
    output reg                   tx_busy,
    output reg                   tx_done
);

    localparam IDLE   = 3'b000;
    localparam START  = 3'b001;
    localparam DATA   = 3'b010;
    localparam PARITY = 3'b011;
    localparam STOP   = 3'b100;

    reg [2:0] state, next_state;
    reg [2:0] bit_idx, next_bit_idx;
    reg [DATA_WIDTH-1:0] tx_shift_reg, next_tx_shift_reg;
    reg parity_bit, next_parity_bit;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= IDLE;
            bit_idx      <= 0;
            tx_shift_reg <= 0;
            parity_bit   <= 0;
        end else if (tx_clk_en) begin
            state        <= next_state;
            bit_idx      <= next_bit_idx;
            tx_shift_reg <= next_tx_shift_reg;
            parity_bit   <= next_parity_bit;
        end
    end

    always @(*) begin
        next_state        = state;
        next_bit_idx      = bit_idx;
        next_tx_shift_reg = tx_shift_reg;
        next_parity_bit   = parity_bit;
        
        tx      = 1'b1;
        tx_busy = 1'b1;
        tx_done = 1'b0;

        case (state)
            IDLE: begin
                tx      = 1'b1;
                tx_busy = 1'b0;
                if (tx_start) begin
                    next_state        = START;
                    next_tx_shift_reg = tx_data;
                    if (PARITY_EN)
                        next_parity_bit = (PARITY_ODD) ? ~(^tx_data) : (^tx_data);
                end
            end
            START: begin
                tx         = 1'b0;
                next_state = DATA;
                next_bit_idx = 0;
            end
            DATA: begin
                tx = tx_shift_reg[0];
                next_tx_shift_reg = {1'b0, tx_shift_reg[DATA_WIDTH-1:1]};
                if (bit_idx == DATA_WIDTH - 1) begin
                    next_state = PARITY_EN ? PARITY : STOP;
                    next_bit_idx = 0;
                end else begin
                    next_bit_idx = bit_idx + 1;
                end
            end
            PARITY: begin
                tx = parity_bit;
                next_state = STOP;
            end
            STOP: begin
                tx = 1'b1;
                if (bit_idx == STOP_BITS - 1) begin
                    next_state = IDLE;
                    tx_done    = 1'b1;
                end else begin
                    next_bit_idx = bit_idx + 1;
                end
            end
            default: next_state = IDLE;
        endcase
    end

endmodule
