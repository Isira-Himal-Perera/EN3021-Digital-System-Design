# Six signed arithmetic architectures

Each file defines its own top-level module. Set `W` to 8, 16, 32, 64 or 128 at elaboration. Cycles count from acceptance to completion for nonzero divisors.

| Module | Operation | Cycles |
| --- | --- | --- |
| [A1](A1.sv) | Shift-and-add multiplication of magnitudes | W |
| [A2](A2.sv) | Iterative radix-4 Booth multiplication | W/2 |
| [A3](A3.sv) | Parallel Booth multiplication with a Wallace tree | 1 |
| [B1](B1.sv) | Restoring division | W |
| [B2](B2.sv) | Non-restoring division | W |
| [B3](B3.sv) | Radix-4 division | W/2 |

Multipliers return the full product in `y`. Dividers pack the remainder in the upper half of `y` and the quotient in the lower half. Division by zero completes on acceptance with remainder `a` and quotient −1.

[Project instructions](../README.md) · [Shared testbench](../tb/tb.sv) · [Results](../results.csv)
