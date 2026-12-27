# compiler/apara/assembler_tests/

The tests of the APARA assembler, the disassembler and `apara_obj_to_c.py`.
They test the tools alone, and run no simulator. (The model's tests are in
`validation/apara/`.) They need only Python 3 and take a few seconds.

```bash
python3 compiler/apara/assembler_tests/run_tests.py          # all
python3 compiler/apara/assembler_tests/run_tests.py -v test_errors
```

| File | Tests |
|---|---|
| `test_encoding.py` | Instruction words, slots, padding, branch offsets and label names. The expected words come from the APARA reference assembler, including eight random programs in `reference_words/`. |
| `test_errors.py` | Programs that must be rejected, each with its message, and the largest values that must be accepted. |
| `test_disassembler.py` | Assembled programs come back to the same words. Object files with no exact mcode form are reported. |
| `test_tools.py` | The command-line tools: exit status, messages, output files, and the C header's names. |

`generator.py` writes random programs that keep every rule of mcode.
`compare_reference.py` assembles such programs with our assembler and with
the reference assembler, and compares the object files word for word. It
needs the reference's programs, which are not in this repository.

```bash
python3 compiler/apara/assembler_tests/compare_reference.py <folder with mcode_align and mcode_assemble>
```

A change to the assembler should come with a test here that fails without
it.
