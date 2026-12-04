
 // SPDX-FileCopyrightText: © 2026 Adrian Estrella
 // SPDX-License-Identifier: Apache-2.0

module tt_um_star18_sclfknap (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       ena,
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe
);

    reg  [3:0] count;
    reg  [3:0] next_count;
    wire [2:0] mode;
    wire [6:0] segments;

    assign mode = ui_in[2:0];

    // Logica combinacional del contador MOD10
    always @(*) begin
        next_count = count;

        // Recuperacion si el estado no es valido
        if (count > 9) begin
            next_count = 4'd0;
        end
        else begin
            case (mode)

                3'b000: next_count = 4'd0;

                3'b001: begin
                    if (count == 9)
                        next_count = 4'd0;
                    else
                        next_count = count + 4'd1;
                end

                3'b010: begin
                    if (count == 0)
                        next_count = 4'd9;
                    else
                        next_count = count - 4'd1;
                end

                3'b011: begin
                    if (count >= 8)
                        next_count = count - 4'd8;
                    else
                        next_count = count + 4'd2;
                end

                3'b100: begin
                    if (count < 2)
                        next_count = count + 4'd8;
                    else
                        next_count = count - 4'd2;
                end

                3'b101: begin
                    if (count >= 7)
                        next_count = count - 4'd7;
                    else
                        next_count = count + 4'd3;
                end

                3'b110: begin
                    if (count < 3)
                        next_count = count + 4'd7;
                    else
                        next_count = count - 4'd3;
                end

                3'b111: next_count = count;

                default: next_count = 4'd0;

            endcase
        end
    end

    // Registro sincrono con reset asincrono activo en bajo
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            count <= 4'd0;
        else if (ena)
            count <= next_count;
    end

    // Decodificador para display de catodo comun
    // segments[6:0] = {a,b,c,d,e,f,g}
    function [6:0] decode7;
        input [3:0] digit;
        begin
            case (digit)
                4'd0: decode7 = 7'b1111110;
                4'd1: decode7 = 7'b0110000;
                4'd2: decode7 = 7'b1101101;
                4'd3: decode7 = 7'b1111001;
                4'd4: decode7 = 7'b0110011;
                4'd5: decode7 = 7'b1011011;
                4'd6: decode7 = 7'b1011111;
                4'd7: decode7 = 7'b1110000;
                4'd8: decode7 = 7'b1111111;
                4'd9: decode7 = 7'b1111011;
                default: decode7 = 7'b0000000;
            endcase
        end
    endfunction

    assign segments = decode7(count);

    // Salidas Tiny Tapeout
    assign uo_out = {1'b0, segments};

    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

endmodule
