
# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_project(dut):
    dut._log.info("Testing MOD10 multimode counter")

    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 2)
    dut.rst_n.value = 1

    async def reset_counter():
        dut.rst_n.value = 0
        await ClockCycles(dut.clk, 2)
        dut.rst_n.value = 1

    async def check(mode, expected):
        dut.ui_in.value = mode
        await ClockCycles(dut.clk, 1)
        actual = int(dut.uo_out.value)
        assert actual == expected, (
            f"Mode {mode:03b}: expected {expected}, got {actual}"
        )

    # Mode 000: force zero
    for _ in range(5):
        await check(1, _ + 1)
    await check(0, 0)

    # Mode 001: count up by 1
    await reset_counter()
    for value in [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]:
        await check(1, value)

    # Mode 010: count down by 1
    await reset_counter()
    for value in [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]:
        await check(2, value)

    # Mode 011: count up by 2
    await reset_counter()
    for value in [2, 4, 6, 8, 0]:
        await check(3, value)

    # Mode 100: count down by 2
    await reset_counter()
    for value in [8, 6, 4, 2, 0]:
        await check(4, value)

    # Mode 101: count up by 3
    await reset_counter()
    for value in [3, 6, 9, 2, 5, 8, 1, 4, 7, 0]:
        await check(5, value)

    # Mode 110: count down by 3
    await reset_counter()
    for value in [7, 4, 1, 8, 5, 2, 9, 6, 3, 0]:
        await check(6, value)

    # Mode 111: hold current value
    await reset_counter()
    await check(1, 1)
    await check(1, 2)
    await check(1, 3)
    for _ in range(5):
        await check(7, 3)

    dut._log.info("All MOD10 counter tests passed!")
