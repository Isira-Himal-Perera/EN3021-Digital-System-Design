# Quartus projects

Open `core.qpf` in the folder for the desired module and width. For example, [A2_32](A2_32/core.qpf) selects the iterative Booth multiplier at 32 bits. Keep the [RTL directory](../rtl/README.md) two levels above each project file.

The [results table](../results.csv) covers all 30 runs. A3 at 128 bits exceeded device capacity, so [its log](A3_128/build.log) records a failed fit and no timing stage. A successful fit alone does not guarantee the 10 ns clock target.

[Reproduction instructions](../README.md)
