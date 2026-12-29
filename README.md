# EN3021 Digital System Design

The individual project covers three signed arithmetic designs in SystemVerilog for the Cyclone IV E EP4CE22F17C8.

| Part | Design | Configurations | Goal |
| --- | --- | --- | --- |
| A | [Integer multiplier](Integer_Arithmetic/rtl/README.md) | 8, 16, 32, 64 or 128 bits | Compare latency and logic use across three architectures |
| B | [Integer divider](Integer_Arithmetic/rtl/README.md) | 8, 16, 32, 64 or 128 bits | Compare latency and logic use across three architectures |
| C | [Matrix multiplier](Matrix_Multiplier/rtl/matrix_multiplier.sv) | 3×3, 5×5 or 7×7 with signed inputs up to 16 bits | Minimize time to the first readable result |

## Project tree

Open [EN3021.code-workspace](EN3021.code-workspace) in VS Code to hide local build caches and simulator files. Parts A and B share the same verification and synthesis scripts. Keep the RTL paths stable because all 30 Quartus projects reference them.

```text
Integer_Arithmetic/                    Parts A and B
  rtl/                                 A1–A3 multipliers and B1–B3 dividers
  tb/                                  Shared regression for all six architectures
  custom/                              Configurable Quartus project and custom testbench
  runs/                                One Quartus project per architecture and width
  sim/                                 Verification transcript
  results.csv, Report.html             Measurements and comparison
Matrix_Multiplier/                     Part C
  rtl/                                 Matrix datapath and controller
  tb/                                  Unit and full matrix tests
  quartus/                             FPGA project
  scripts/                             Simulation and synthesis automation
  docs/                                Design documentation
```

## Getting started

- **[Parts A and B](Integer_Arithmetic/README.md)** compare [A1](Integer_Arithmetic/rtl/A1.sv), [A2](Integer_Arithmetic/rtl/A2.sv) and [A3](Integer_Arithmetic/rtl/A3.sv) for multiplication and [B1](Integer_Arithmetic/rtl/B1.sv), [B2](Integer_Arithmetic/rtl/B2.sv) and [B3](Integer_Arithmetic/rtl/B3.sv) for division. See the [Questa log](Integer_Arithmetic/sim/verification.log), [30 Quartus projects](Integer_Arithmetic/runs/README.md) and [measured results](Integer_Arithmetic/results.csv). Open [Report.html](Integer_Arithmetic/Report.html) locally for the full comparison.
- **[Part C](Matrix_Multiplier/README.md)** includes a custom matrix testbench, regression scripts and post-fit results for 8-bit and 16-bit inputs. Open [the Quartus project](Matrix_Multiplier/quartus/matrix_multiplier.qpf) or run the PowerShell scripts from `Matrix_Multiplier`.

Each project guide gives the working directory and commands for simulation and synthesis. Both projects use virtual data pins for core benchmarks. Board integration requires separate pin and I/O timing assignments.

## Testbenches

| Design | Self-checking regression | Custom inputs |
| --- | --- | --- |
| Integer arithmetic | [tb.sv](Integer_Arithmetic/tb/tb.sv) checks all six architectures at all five widths. | [custom_tb.sv](Integer_Arithmetic/custom/custom_tb.sv) selects one architecture, width and operand pair. |
| Matrix multiplication | [test.ps1](Matrix_Multiplier/scripts/test.ps1) runs the MAC, skew buffer, directed and randomised tests. | [tb_custom.sv](Matrix_Multiplier/tb/tb_custom.sv) accepts matrices A and B by row. |

Run `python verify.py` from `Integer_Arithmetic` or `./scripts/test.ps1` from `Matrix_Multiplier`. Both use Questa. See the project guides for tool paths and synthesis commands.

## Repository contents

Git keeps the RTL, testbenches, project settings and benchmark reports. The local `Submission/` folder contains the upload files and working copies. Git ignores it along with simulator caches and programming files.
