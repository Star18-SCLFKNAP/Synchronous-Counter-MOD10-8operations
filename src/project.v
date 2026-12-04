/*
 * Copyright (c) 2026 Adrian Estrella
 * SPDX-License-Identifier: Apache-2.0
 */

`timescale 1ns / 1ps

module tt_um_example (
    input  wire       clk,    // Reloj principal
    input  wire       rst_n,  // Reset asincrono activo en bajo (0 = reset a 0)
    input  wire [2:0] modo,   // {M2, M1, M0}
    output reg  [3:0] q       // Estado actual {Q3, Q2, Q1, Q0} (0 a 9)
);

    // Logica de estado siguiente (equivale a las entradas D3..D0 de Flip-Flops D)
    reg [3:0] d_next;

    always @(*) begin
        // Valor por defecto seguro
        d_next = 4'd0;

        // Si el estado presente cayera fuera de 0..9, regresar a 0
        if (q > 4'd9) begin
            d_next = 4'd0;
        end else begin
            case (modo)
                3'b000: begin
                    // 000: Forzar estado "0"
                    d_next = 4'd0;
                end

                3'b001: begin
                    // 001: Ascendente de 1 en 1 (0..9, MOD-10)
                    d_next = (q == 4'd9) ? 4'd0 : (q + 4'd1);
                end

                3'b010: begin
                    // 010: Descendente de 1 en 1 (0..9, MOD-10)
                    d_next = (q == 4'd0) ? 4'd9 : (q - 4'd1);
                end

                3'b011: begin
                    // 011: Ascendente de 2 en 2 (MOD-10: 0->2->4->6->8->0 y 1->3->5->7->9->1)
                    d_next = (q >= 4'd8) ? (q + 4'd2 - 4'd10) : (q + 4'd2);
                end

                3'b100: begin
                    // 100: Descendente de 2 en 2 (MOD-10: 0->8->6->4->2->0 y 9->7->5->3->1->9)
                    d_next = (q <= 4'd1) ? (q + 4'd8) : (q - 4'd2);
                end

                3'b101: begin
                    // 101: Ascendente de 3 en 3 (MOD-10: 0->3->6->9->2->5->8->1->4->7->0)
                    d_next = (q >= 4'd7) ? (q + 4'd3 - 4'd10) : (q + 4'd3);
                end

                3'b110: begin
                    // 110: Descendente de 3 en 3 (MOD-10: 0->7->4->1->8->5->2->9->6->3->0)
                    d_next = (q <= 4'd2) ? (q + 4'd7) : (q - 4'd3);
                end

                3'b111: begin
                    // 111: Detenerse en el mismo numero
                    d_next = q;
                end

                default: begin
                    d_next = 4'd0;
                end
            endcase
        end
    end

    // Registro sincrono con Flip-Flops tipo D
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q <= 4'd0;
        end else begin
            q <= d_next;
        end
    end

endmodule
