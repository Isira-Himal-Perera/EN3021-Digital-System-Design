# Matrix multiplier commands

Run these PowerShell commands from `Matrix_Multiplier` with Questa and Quartus on PATH.

| Command | Purpose |
| --- | --- |
| `./scripts/custom.ps1 -DataWidth 8` | Print and check the [custom matrices](../tb/tb_custom.sv) |
| `./scripts/test.ps1` | Run the unit tests and 8-bit and 16-bit regressions |
| `./scripts/fit.ps1 -DataWidth 16` | Compile all three sizes and report resource use and timing |

The [fit script](fit.ps1) also accepts `-Quartus` with the full path to `quartus_sh.exe`.

[Matrix multiplier guide](../README.md)
