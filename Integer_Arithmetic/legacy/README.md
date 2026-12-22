# Earlier MODE-based integer arithmetic

[Current integer project](../README.md) · [Part C](../../Matrix_Multiplier/README.md)

This earlier implementation has different ports, timing and division flags. Its worksheet is separate from the [six-architecture comparison](../Report.html).

`W` is the compile-time operand width (8, 16, 32, 64 or 128). `MODE` selects one architecture at elaboration. Each build contains only the selected datapath. No IP or arithmetic libraries are required. Multiplication of constants in width/index expressions is elaboration arithmetic. Only the testbench uses multiplication, division and modulo on operand values.

|Design|MODE|Method|Cycles after acceptance|
|---|---|---|---|
|A1|1|Shift and add, subtract sign-bit contribution|W|
|A2|2|Iterative modified Booth radix 4|W/2|
|A3|3|Parallel modified Booth with balanced binary adder tree|1|
|B1|1|Radix-2 restoring with multiplexer restoration|W+1|
|B2|2|Radix-2 non-restoring with final correction|W+1|
|B3|3|Radix-4 restoring with multiples D, 2D and 3D|W/2+1|

## Interface

Assert reset high across a rising clock edge. Pulse start with stable signed x and y on a rising edge while busy is low. This acceptance edge is cycle 0. Inputs can change afterwards. Sample outputs when done pulses high. A new request can be accepted on the following edge. Starts during busy are ignored. Outputs hold until the next completion or reset.

A returns the exact 2W-bit product. B divides x by y, truncating toward zero. Nonzero remainder has the sign of x. Division by zero returns quotient -1, remainder x and div_zero=1. MIN / -1 wraps to MIN with remainder 0 and overflow=1. Exceptions use normal latency.

## How the designs work

A1 accumulates shifted x for each set bit of y. The last bit contributes −x shifted by W−1. A2 examines overlapping triples of y with an appended zero. Codes 000 and 111 select zero, 001 and 010 select x, 011 selects 2x, 100 selects −2x and 101 and 110 select −x. Each step advances two bits. A3 generates all W/2 terms together and sums them in log2(W/2) levels. At W=128 that means 64 terms and six adder levels in one cycle.

B uses unsigned magnitudes internally. Each step shifts dividend bits out of q and quotient bits into q. B1 keeps the trial remainder when subtraction would go negative. B2 keeps a negative partial remainder and adds the divisor at the next step instead of subtracting. It corrects a final negative remainder by adding D. B3 brings down two bits and picks the largest digit 0 through 3 whose multiple of D fits. All dividers spend the last cycle correcting the result and applying signs.

## Simulation

From `Integer_Arithmetic/legacy`, run the shared [testbench](tb/tb.sv) in the Questa transcript.

```tcl
do scripts/run.do
```

For Verilator, run these commands from the same directory.

```sh
verilator --binary --top-module tb rtl/multiplier.sv rtl/divider.sv tb/tb.sv
./obj_dir/Vtb
```

Expect five width-specific `PASS` lines followed by `ALL PASSED`. The suite checks all six designs for each operand pair, including data, flags, busy and done timing. The [supplied log](analysis/results.txt) is from Verilator.

## Quartus comparison

From `Integer_Arithmetic/legacy/quartus`, run `quartus_sh -t build.tcl <part> <mode> <width>` in a Quartus command shell. For example, these commands select A3 at 32 bits and B1 at 64 bits.

```sh
quartus_sh -t build.tcl A 3 32
quartus_sh -t build.tcl B 1 64
```

The [build script](quartus/build.tcl) selects [multiplier.sv](rtl/multiplier.sv) or [divider.sv](rtl/divider.sv), targets the EP4CE22F17C8 and uses [a 20 ns clock](quartus/clock.sdc) with virtual data pins. Run each configuration from the same directory. The [comparison worksheet](analysis/comparison.csv) contains cycle counts and latency formulas. Fitter and timing fields are unfilled.

Record Fitter logic elements, registers and embedded multipliers, and slow-corner internal clock Fmax and setup slack. Check hold timing too. Use identical settings and seed. The clock constraint measures internal paths only. For a system-level benchmark include input registers upstream, especially for divider magnitude conversion, and constrain external I/O separately. Mark a design that exceeds capacity as non-fitting. Check that no multiplier blocks are inferred.

At 50 MHz use cycles × 20 ns only for designs meeting timing. For estimated minimum internal latency use cycles × 1000 / Fmax in MHz. At 32 bits B3 beats B1 when its Fmax exceeds 17/33 of B1's. Choose the lowest measured latency and lowest LE count separately at each width. A3 and B3 are the first speed candidates. A1 and B1 are area baselines. B2 can beat B1 if its simpler per-step selection outweighs the cost of correction. Final rankings require compilation.
