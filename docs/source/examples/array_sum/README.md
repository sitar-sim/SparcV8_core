# docs/source/examples/array_sum/

A frozen copy of `validation/sparc_core/c/array_sum/`'s source, built once with this
repository's own vendored toolchain and committed here alongside its
`.hex`, `.objdump` and `.expected` files. It is used by the walkthrough
in [`docs/source/examining_core_state_with_gdb.md`](../../examining_core_state_with_gdb.md).
It is kept apart from the validation copy so that the addresses that
page cites stay correct, whichever cross-compiler version a reader has
installed. It is not part of the validation suite, and this directory
should not be added to `validation/run_tests.py`.
