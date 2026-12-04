<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## MOD10 8-Mode Synchronous Counter

This project implements a 4-bit MOD10 synchronous counter with eight operating modes and an integrated decoder for a common cathode 7-segment display.

## How it works

The circuit uses three selection inputs (ui_in[2:0]) to choose one of the eight operating modes.

The counter works with decimal numbers from 0 to 9 and uses a clock signal to update its state.

The operating modes are:

| Inputs | Operation |

----------|-----------|

000 | Reset to 0 |

001 | Count up by 1 |

010 | Count down by 1 |
| 011 | Count up by 2s |

| 100 | Count down by 2s |

| 101 | Count up by 3s |

| 110 | Count down by 3s |

| 111 | Hold the value 

The counter is cyclical: after 9, it resets to 0 when counting up, and after 0, it resets to 9 when counting down.

The circuit incorporates a BCD-to-7-segment decoder. The outputs are uo_ou

The display uses active-high logic, corresponding to a common cathode display.

The rst_n input allows the counter to be reset asynchronously and actively low.

## How to test

1. 1. Resetting the counter.

2. Counting up by one.

3. Counting down by one.

4. Counting up by two.

5. Counting down by two.

6. counting upwards in increments of 3
   
7. Counting down in increments of 3

8. stop in the same place
