# Part C — Signed matrix multiplier

[Project overview](../README.md) · [Parts A and B](../Integer_Arithmetic/README.md)

Target Cyclone IV E EP4CE22F17C8. Open `quartus/matrix_multiplier.qpf` in Quartus Prime Lite. The top is `rtl/matrix_multiplier.sv`. No external libraries or instantiated vendor IP are required.

## Architecture

![Controller, input memories, skew buffers, MAC array and output row selection](docs/images/architecture.svg)

The [controller](rtl/matrix_controller.sv) reads column `k` of A and row `k` of B together. The [skew buffers](rtl/input_skew_buffer.sv) delay lane `i` by `i` enabled cycles. Once all N pairs have been read, the buffers shift in zeros while the remaining operands travel through the array.

### How the operands meet

![A moves right and B moves down through nine MACs. First operand pairs arrive on edges 1 through 5.](docs/images/array.svg)

Each cell in the [array](rtl/mac_array.sv) accumulates one output element. For example, `C[2,2]` receives `A[2,0]` and `B[0,2]` on edge 5. Each operand has spent two cycles in its skew buffer and two more crossing the array. The next two pairs arrive on edges 6 and 7.

### Inside one MAC

![Registered operands feed a signed multiplier, a product register and an adder with accumulator feedback](docs/images/mac.svg)

The [top level](rtl/matrix_multiplier.sv) enables the product register in every [MAC](rtl/mac.sv). For operands of width `W = DATA_WIDTH`, the multiplier produces a signed `2W`-bit product. The adder sign-extends that product to the accumulator width.

In the 3×3 example, the last pair enters the bottom-right MAC on edge 7. The product registers on edge 8 and the final sum becomes readable on edge 9. The [output memory](rtl/output_ram.sv) forwards the selected row during `done` and saves the full matrix on the following edge.

## Interface

- Set `ARRAY_SIZE` to 3, 5 or 7 at elaboration. Inputs are signed two's complement, 16 bits by default. Keep the default accumulator width of `2*DATA_WIDTH + $clog2(ARRAY_SIZE)` for full precision.
- Write A column k and B row k at address k. Lane 0 is the leftmost packed element. Complete writes before pulsing `start` when `busy` is low. Keep inputs in RAM unchanged during computation.
- Count the accepting edge as zero. On edge 3N, `done` pulses for one cycle and the selected row is available after combinational settling. Set `rd_matrix_id` to 0 through N-1. Results persist until the next completion or reset. A new start can be sampled on the edge ending the pulse.
- Assert `rst_n` low to abort. Release it synchronously. Reset does not initialize input RAM.

## Try custom matrices

Edit `N`, `DATA_WIDTH`, `A` and `B` in `tb/tb_custom.sv`. Enter both matrices by row using signed values that fit the selected width (1 to 16 bits). From this directory run `./scripts/custom.ps1` to print and check the product. Use `./scripts/custom.ps1 -DataWidth 8` to override the width for one simulation.

## Reproduce

From this directory in PowerShell with Questa and Quartus on PATH, run

```powershell
./scripts/test.ps1
./scripts/fit.ps1 -DataWidth 8
./scripts/fit.ps1 -DataWidth 16
```

The test script runs the unit and directed benches plus 50 random and four directed matrices per size at both 8 and 16 bits. It also checks restart, busy, done, reset and retained rows. The reference uses a wider signed accumulator.

The fit script accepts `-Quartus` with the full path to quartus_sh.exe. It creates isolated projects in `build/w<width>_n<size>/quartus`. Inspect `output_files/*.fit.summary`, `*.sta.summary` and `*.sta.rpt` for utilization, slack and Fmax. A completed compile can still have negative slack.

The 7 ns SDC is a core benchmark. Data and control ports are virtual and Quartus selects the clock pin. Board use requires a physical interface, pin assignments and I/O timing constraints.

## Quartus Lite 25.1 results

All six 8-bit and 16-bit builds met the 7 ns internal clock constraint. The tables use the slow 1200 mV 85 C corner.

### 8-bit post-fit results

| N | Cycles | Fmax (MHz) | Logic elements | Registers | 9-bit multipliers | RAM bits |
|---|---|---|---|---|---|---|
| 3 | 9 | 175.10 | 938 | 765 | 9 | 0 |
| 5 | 15 | 160.21 | 2547 | 2138 | 25 | 80 |
| 7 | 21 | 157.31 | 4964 | 4182 | 49 | 192 |

### 16-bit optimization

Both versions used identical benchmark constraints. Values show original to revised. Cycles count from start acceptance to the first readable row, excluding input loading and row transfer.

| N | Cycles | Fmax (MHz) | Logic elements | Registers | 9-bit multipliers | RAM bits |
|---|---|---|---|---|---|---|
| 3 | 10 to 9 | 118.58 to 155.28 | 1212 to 1802 | 1198 to 1485 | 18 | 0 |
| 5 | 16 to 15 | 113.17 to 154.75 | 3340 to 4840 | 3307 to 4106 | 50 | 160 |
| 7 | 22 to 21 | 113.68 to 152.00 | 6670 to 9577 | 6471 to 8038 | 98 | 384 |

The original done pulse preceded output capture by one cycle. Both versions assert done on edge 3N.
