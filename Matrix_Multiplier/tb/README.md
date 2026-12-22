# Matrix multiplier tests

Edit `N`, `DATA_WIDTH`, `A` and `B` in [tb_custom.sv](tb_custom.sv) to try your own matrices. Enter both matrices by row.

The [directed test](tb_matrix_multiply_top.sv) checks a known 3×3 product. The [randomized regression](tb_matrix_multiply_random.sv) checks results and control timing. Separate tests cover the [MAC](mac_tb.sv) and [skew buffer](input_skew_buffer_tb.sv).

[Run the tests](../scripts/README.md)

[Matrix multiplier guide](../README.md)
