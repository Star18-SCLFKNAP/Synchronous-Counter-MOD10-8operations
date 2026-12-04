/*
 * Copyright (c) 2026 Adrian Estrella
 * SPDX-License-Identifier: Apache-2.0
 */


`timescale 1ns / 1ps

`default_nettype none

module tt_um_example (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    wire [3:0] q;

    contador_mod10_multimodo contador (
        .clk(clk),
        .rst_n(rst_n),
        .modo(ui_in[2:0]),
        .q(q)
    );

    assign uo_out = {4'b0000, q};
    assign uio_out = 8'b00000000;
    assign uio_oe = 8'b00000000;

    wire _unused = &{ena, uio_in, 1'b0};

endmodule


module contador_mod10_multimodo (
    input wire clk,
    input wire rst_n,
    input wire [2:0] modo,
    output reg [3:0] q
);

    reg [3:0] d_next;

    always @(*) begin
        d_next = 4'd0;

        if (q > 4'd9) begin
            d_next = 4'd0;
        end else begin
            case (modo)

                3'b000: d_next = 4'd0;

                3'b001:
                    d_next = (q == 4'd9) ? 4'd0 : q + 4'd1;

                3'b010:
                    d_next = (q == 4'd0) ? 4'd9 : q - 4'd1;

                3'b011:
                    d_next = (q >= 4'd8) ?
                             (q + 4'd2 - 4'd10) : q + 4'd2;

                3'b100:
                    d_next = (q <= 4'd1) ?
                             (q + 4'd8) : q - 4'd2;

                3'b101:
                    d_next = (q >= 4'd7) ?
                             (q + 4'd3 - 4'd10) : q + 4'd3;

                3'b110:
                    d_next = (q <= 4'd2) ?
                             (q + 4'd7) : q - 4'd3;

                3'b111:
                    d_next = q;

                default:
                    d_next = 4'd0;

            endcase
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            q <= 4'd0;
        else
            q <= d_next;
    end

endmodule

`default_nettype wire
