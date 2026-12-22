# Matrix multiplier RTL

Start with [matrix_multiplier.sv](matrix_multiplier.sv) for the top-level ports and parameters. The [controller](matrix_controller.sv) coordinates the [input memories](input_ram.sv), [skew buffers](input_skew_buffer.sv), [MAC array](mac_array.sv) and [output memory](output_ram.sv).

Each array cell uses [mac.sv](mac.sv). Follow the [diagrams](../docs/README.md) to trace a pair of operands through the pipeline.

[Matrix multiplier guide](../README.md)
