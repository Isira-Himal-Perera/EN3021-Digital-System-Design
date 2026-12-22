# EN3021 Digital System Design

The individual project covers three signed arithmetic designs in SystemVerilog for the Cyclone IV E EP4CE22F17C8.

| Part | Design | Configurations | Goal |
| --- | --- | --- | --- |
| A | [Integer multiplier](Integer_Arithmetic/rtl/multiplier.sv) | 8, 16, 32, 64 or 128 bits | Compare latency and logic use across three architectures |
| B | [Integer divider](Integer_Arithmetic/rtl/divider.sv) | 8, 16, 32, 64 or 128 bits | Compare latency and logic use across three architectures |
| C | [Matrix multiplier](Matrix_Multiplier/rtl/matrix_multiplier.sv) | 3×3, 5×5 or 7×7 with signed inputs up to 16 bits | Minimize time to the first readable result |

## Getting started

- **[Parts A and B](Integer_Arithmetic/README.md)** share a testbench and Quartus build script. Select the width with `W` and the architecture with `MODE`. The [simulation log](Integer_Arithmetic/analysis/results.txt) and [hardware comparison worksheet](Integer_Arithmetic/analysis/comparison.csv) are separate records. The worksheet has no fitted measurements yet.
- **[Part C](Matrix_Multiplier/README.md)** includes a custom matrix testbench, regression scripts and post-fit results for 8-bit and 16-bit inputs. Open [the Quartus project](Matrix_Multiplier/quartus/matrix_multiplier.qpf) or run the PowerShell scripts from `Matrix_Multiplier`.

Each project guide gives the working directory and commands for simulation and synthesis. Both projects use virtual data pins for core benchmarks. Board integration requires separate pin and I/O timing assignments.
