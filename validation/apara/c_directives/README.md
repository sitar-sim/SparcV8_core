# validation/apara/c_directives/

ML and linear algebra kernels, each written twice in one C program:
`plain()`, written simply, and `tuned()`, the same kernel with the C
compiler's directives for parallel work (`__bundle`, `__unroll`,
`__ld256`, `__ld64_inc` and `__bank`, described in
docs/source/apara/compiler.md, "Controlling what runs in parallel"). Each version has its own `.vprj`
(`THREADS = plain` or `tuned`), with the same expected results, so the
directives are checked to change only the speed.

`make_tests.py` writes the programs and computes their expected results
in Python. `make_tests.py --measure` runs both versions of each kernel on
the timing model. On the default timing knobs:

| Kernel | Plain | Tuned | Speedup |
|---|---|---|---|
| `gemv_int8` | 3085 | 1324 | 2.33x |
| `gemm_int8` | 7624 | 2099 | 3.63x |
| `conv2d_3x3` | 24439 | 4916 | 4.97x |
| `fir_delay_line` | 1198 | 1196 | 1.00x |
| `requantize` | 3165 | 2572 | 1.23x |
| `maxpool_2x2` | 8111 | 6134 | 1.32x |
| `argmax` | 1339 | 648 | 2.07x |
| `layernorm` | 2435 | 1868 | 1.30x |
| `saxpy_unroll` | 842 | 514 | 1.64x |
| `bank_placement` | 146 | 135 | 1.08x |
| `stepping_loads` | 228 | 197 | 1.16x |

What makes the difference, kernel by kernel:

- **`gemv_int8`, `gemm_int8`**: 32 bytes per `__ld256`, the two operands
  in different banks, and four accumulators whose `$dot`s share one
  `__bundle`. GEMM also reuses each loaded row for two products (a 2x2
  block of C), and its unrolled inner loop disappears.
- **`conv2d_3x3`**: the 9 weights held in registers instead of loaded
  for each output, and two outputs per step.
- **`fir_delay_line`**: the delay line moves in one `__bundle`, but the
  multiply-adds dominate, and the plain version's moves were already
  cheap, so there is no gain. It shows the `__bundle` rule for a shift register (the
  statements in an order where none reads what an earlier one writes).
- **`requantize`, `maxpool_2x2`, `layernorm`, `saxpy_unroll`**:
  `__unroll` gives the scheduler independent copies of the body to
  interleave. Layer normalization keeps its sums in the plain order, since
  float addition is not associative, and unrolls only the last loop.
- **`argmax`**: four independent running maxima instead of one.
- **`bank_placement`**: the same kernel with its two arrays in one bank
  (plain) or in both (tuned), so that the two loads of a step proceed
  together.
- **`stepping_loads`**: the offset steps on in the loads themselves.

The plain versions already benefit from the compiler's scheduler, which
fills bundles within each stretch of straight-line code. The directives
add what it cannot know: that loop iterations are independent, that a
sum may be split, and where data should live.
