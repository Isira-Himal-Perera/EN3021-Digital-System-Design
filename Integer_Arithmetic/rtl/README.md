# Signed integer RTL

- [multiplier.sv](multiplier.sv) implements shift-and-add, iterative radix-4 Booth and parallel Booth multiplication.
- [divider.sv](divider.sv) implements radix-2 restoring, radix-2 non-restoring and radix-4 restoring division.

Set `MODE` to 1, 2 or 3 in the order listed. Set `W` to 8, 16, 32, 64 or 128 bits.

[Integer arithmetic guide](../README.md)
