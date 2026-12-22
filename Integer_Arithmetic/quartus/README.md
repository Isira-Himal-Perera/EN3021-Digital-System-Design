# Integer arithmetic builds

Run `quartus_sh -t build.tcl A 3 32` from this folder for the 32-bit parallel Booth multiplier. Replace `A` with `B` for division, then choose a mode from 1 to 3 and a supported width.

[build.tcl](build.tcl) targets the EP4CE22F17C8 with virtual data pins and a [20 ns clock](clock.sdc).

[Integer arithmetic guide](../README.md)
