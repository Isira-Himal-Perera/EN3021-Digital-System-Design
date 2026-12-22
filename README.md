# EN3021 Digital System Design

The individual project covers three signed arithmetic designs in SystemVerilog for the Cyclone IV E EP4CE22F17C8.

| Part | Design | Configurations | Goal |
| --- | --- | --- | --- |
| A | [Integer multiplier](Integer_Arithmetic/rtl/README.md) | 8, 16, 32, 64 or 128 bits | Compare latency and logic use across three architectures |
| B | [Integer divider](Integer_Arithmetic/rtl/README.md) | 8, 16, 32, 64 or 128 bits | Compare latency and logic use across three architectures |
| C | [Matrix multiplier](Matrix_Multiplier/rtl/matrix_multiplier.sv) | 3×3, 5×5 or 7×7 with signed inputs up to 16 bits | Minimize time to the first readable result |

## Getting started

- **[Parts A and B](Integer_Arithmetic/README.md)** compare [A1](Integer_Arithmetic/rtl/A1.sv), [A2](Integer_Arithmetic/rtl/A2.sv) and [A3](Integer_Arithmetic/rtl/A3.sv) for multiplication and [B1](Integer_Arithmetic/rtl/B1.sv), [B2](Integer_Arithmetic/rtl/B2.sv) and [B3](Integer_Arithmetic/rtl/B3.sv) for division. See the [Questa log](Integer_Arithmetic/sim/verification.log), [30 Quartus projects](Integer_Arithmetic/runs/README.md) and [measured results](Integer_Arithmetic/results.csv). Open [Report.html](Integer_Arithmetic/Report.html) locally for the full comparison. The [earlier MODE-based implementation](Integer_Arithmetic/legacy/README.md) is retained separately.
- **[Part C](Matrix_Multiplier/README.md)** includes a custom matrix testbench, regression scripts and post-fit results for 8-bit and 16-bit inputs. Open [the Quartus project](Matrix_Multiplier/quartus/matrix_multiplier.qpf) or run the PowerShell scripts from `Matrix_Multiplier`.

Each project guide gives the working directory and commands for simulation and synthesis. Both projects use virtual data pins for core benchmarks. Board integration requires separate pin and I/O timing assignments.
