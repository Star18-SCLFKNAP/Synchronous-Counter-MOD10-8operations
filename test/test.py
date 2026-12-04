
# SPDX-FileCopyrightText: © 2026
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


# Patrones del display de catodo comun.
# Orden de bits: a, b, c, d, e, f, g
SEGMENTS = [
    0b1111110,  # 0
    0b0110000,  # 1
    0b1101101,  # 2
    0b1111001,  # 3
    0b0110011,  # 4
    0b1011011,  # 5
    0b1011111,  # 6
    0b1110000,  # 7
    0b1111111,  # 8
    0b1111011,  # 9
]


@cocotb.test()
async def test_mod10_display(dut):

    dut._log.info("Iniciando pruebas del contador MOD10")

    # Reloj de 100 kHz
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Configuracion inicial
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 2)
    dut.rst_n.value = 1
    await Timer(1, unit="ns")

    # Reiniciar el contador
    async def reset_counter():
        dut.rst_n.value = 0
        await ClockCycles(dut.clk, 2)
        dut.rst_n.value = 1
        await Timer(1, unit="ns")

    # Avanzar un ciclo y comprobar el display
    async def check(mode, expected):
        dut.ui_in.value = mode

        await ClockCycles(dut.clk, 1)
        await Timer(1, unit="ns")

        actual = int(dut.uo_out.value)
        expected_output = SEGMENTS[expected]

        assert actual == expected_output, (
            f"Modo {mode:03b}: numero esperado {expected}, "
            f"salida esperada {expected_output:08b}, "
            f"salida obtenida {actual:08b}"
        )

    # MODO 000: reiniciar a cero
    dut.ui_in.value = 1
    for value in range(1, 6):
        await ClockCycles(dut.clk, 1)
        await Timer(1, unit="ns")

    await check(0, 0)

    # MODO 001: ascendente +1
    await reset_counter()
    for value in [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]:
        await check(1, value)

    # MODO 010: descendente -1
    await reset_counter()
    for value in [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]:
        await check(2, value)

    # MODO 011: ascendente +2
    await reset_counter()
    for value in [2, 4, 6, 8, 0]:
        await check(3, value)

    # MODO 100: descendente -2
    await reset_counter()
    for value in [8, 6, 4, 2, 0]:
        await check(4, value)

    # MODO 101: ascendente +3
    await reset_counter()
    for value in [3, 6, 9, 2, 5, 8, 1, 4, 7, 0]:
        await check(5, value)

    # MODO 110: descendente -3
    await reset_counter()
    for value in [7, 4, 1, 8, 5, 2, 9, 6, 3, 0]:
        await check(6, value)

    # MODO 111: mantener el numero actual
    await reset_counter()

    for value in [1, 2, 3]:
        await check(1, value)

    for _ in range(5):
        await check(7, 3)

    # Comprobar salidas auxiliares
    assert int(dut.uio_out.value) == 0
    assert int(dut.uio_oe.value) == 0

    dut._log.info("Todas las pruebas del contador MOD10 finalizaron correctamente")
