# Writing and Running Assembly Programs

[Getting Started](getting_started.md) runs a program that is already in
the repository, and then changes it and assembles it again. This page
continues from there. It covers:

1. writing an assembly program,
2. assembling it into a memory image for the simulator,
3. running it on the simulator, and checking its result, and
4. the standard form of a test, for inclusion in this project's
   validation suite.

This page assumes that the models and the cross-toolchain are built
(steps 2 and 4 of [Installation](installation.md)), and that
`$SPARC_HOME` is set as in [Getting Started](getting_started.md). The
example is a copy of the program `test_simple_ADD`, changed to use
`sub` in place of `add`. It is kept in a working folder outside the
repository:

```sh
mkdir -p ~/sparc_programs
cd ~/sparc_programs
cp $SPARC_HOME/validation/sparc_core/test_simple_ADD/test_simple_ADD.s test_simple_SUB.s
```

In `test_simple_SUB.s`, the line `add %l0, %l1, %o0` becomes
`sub %l0, %l1, %o0`.

---

## Assembling to generate a memory image (.hex)

A program becomes a memory image through a cross-compiler toolchain. It
consists of an assembler, a linker, utilities such as `objdump` and
`readelf`, and a C compiler. [Installation](installation.md) step 4
installs it in `compiler/toolchain/`, with
`compiler/install_toolchain.sh`. The following command puts its
programs on the `PATH`, so that they can be run from any folder:

```sh
source $SPARC_HOME/compiler/toolchain_env.sh
```

Two scripts, `compiler/assemble.sh` and `compiler/compile_c.sh`, wrap
the toolchain's programs. The following command assembles the example:

```sh
$SPARC_HOME/compiler/assemble.sh test_simple_SUB.s
```

It writes the memory image `test_simple_SUB.hex`. It also writes
`test_simple_SUB.objdump`, which holds the disassembly and the full
symbol table. The symbol table gives the addresses to use with gdb (see
[Examining Core State at Runtime Using
GDB](examining_core_state_with_gdb.md#finding-addresses)). [Cross
Compiler](cross_compiler.md) describes what the bundled toolchain
contains.

---

## Running a test program

The following command runs the example on the C++ model of
`core_only`:

```sh
$SPARC_HOME/model/system_models/core_only/cpp_model/executable/sparc_sim_cpp_core_only test_simple_SUB.hex
```

The executable prints the final state of the processor once the
program halts. [Getting Started](getting_started.md#run-the-program)
explains that output. The Sitar model takes the same arguments, and
the `--logging` builds of either model also write a trace of the run,
which the log viewer displays (see [Trace a
run](getting_started.md#trace-a-run)).

---

## Creating a test

A test is a program that checks something and gives a pass or fail
result. In this project a test consists of a source file and a file of
expected results. [Recommended format for a test
program](#recommended-format-for-a-test-program) below shows how the
source is structured to make this possible.

The simulator executables take the following arguments:

```
sparc_sim_cpp_core_only <hex_file> [expected_results_file] [max_cycles] [--stats]
```

- **`hex_file`** is the memory image to run.
- **`expected_results_file`** is optional. When it is given, the final
  state is checked against it once the program halts. The executable
  then prints PASS or FAIL for each check, and an overall result, in
  place of the full state.
- **`max_cycles`** is optional, and stops the run after this many
  cycles, in case the program never halts.
- **`--stats`** is optional, and prints the model's counters at the
  end.

For the example, `%o0` holds 5 - 7, which is `0xfffffffe`. The file
`test_simple_SUB.expected` therefore holds one line:

```
REG o0 0xfffffffe
```

The following command runs the example with that check:

```sh
$SPARC_HOME/model/system_models/core_only/cpp_model/executable/sparc_sim_cpp_core_only \
    test_simple_SUB.hex test_simple_SUB.expected
```

---

## Format for the expected-results file

An expected-results file is plain text, with one check per line:

- **`REG <name> <hex value> [mask]`** checks a register. The names are
  `g1`-`g7`, `o0`-`o7`, `l0`-`l7`, `i0`-`i7`, `f0`-`f31`, `psr`,
  `fpsr`, `y`, `wim`, `tbr`, `pc`, `npc` and `asr0`-`asr31`.
- **`MEM <hex addr> <hex value> [mask]`** checks a word-aligned 32-bit
  memory read.

Either kind of check takes an optional mask at the end, so that only
the bits it selects are checked.

---

## Recommended format for a test program

The model has no operating system, so a test program must be
self-sufficient. It initializes the processor state, sets up a trap
table, runs the part under test, and then stops in a way that tells the
simulator whether it passed. The register `%g1` serves as a sentinel,
together with a deliberate final trap, `ta 0`. [The pass-fail
convention](#the-pass-fail-convention) below describes them in full.

A typical test program has the following structure:

```sparc
--8<-- "docs/source/examples/test_template/test_template.s"
```

The example `test_simple_SUB` has no trap table. It disables traps
altogether (`wr %g0, %psr`), which is the simplest choice when nothing
in the test can trap. A test meant for `validation/sparc_core/asm/` uses the full
structure above instead. An unexpected trap is then caught and
recorded, rather than stopping the processor in a way that looks like a
normal end.

!!! note "Copy the trap table, do not retype it"
    The 256-entry trap table is always the same. It can be copied
    unchanged from any test under `validation/sparc_core/asm/`, and then only the
    slot that the test is about needs editing (see [The trap
    table](#the-trap-table) below).

### The pass-fail convention

Every test halts in the same way. A `ta 0` executed with traps disabled
puts the processor in error mode, as the manual specifies (Appendix C,
Section C.8). Traps are disabled automatically on entry to a trap
(`ET=0`). This is why the executable prints `PROCESSOR STATE: ERROR`.
It is expected, and is not a bug.

`%g1` tells a clean run from an unexpected trap.

- If the test's own final `ta 0` (step 5 of the structure above) leads
  to the halt, its trap-table slot, `SW_trap_0x80`, sets `%g1` to
  `0x80`. **This is success. Nothing unexpected happened.**
- If any other trap happens first, its own table slot catches it. That
  trap may come from a bug, from a mistake in the test, or from a trap
  that the test sets out to cause. The slot records the trap number in
  `%g1`, and then halts in the same way. The final value of `%g1`
  therefore shows exactly what happened, whether the test passed or
  not.

### The trap table

Each slot is four instructions: `mov <tt>, %g1; restore; ta 0; nop`. A
test that checks that a specific trap actually happens, rather than
only detecting an unexpected one, replaces that one slot with its own
code. For example, `validation/sparc_core/asm/floating_point/fp_exceptions/overflow.s`
replaces its `HW_trap_0x08` slot with `inc %g2; rett %r18; nop; nop`.
This counts the trap and returns, with `rett`, to the instruction after
the one that trapped, instead of halting. The test can therefore check
both that the trap happened (`%g2`) and that the program then ended
normally (`%g1` = `0x80`).

---

## Adding it to the validation suite

A hand-written `.expected` file, checked by hand, serves for one test
at a time. A test that is to run with the rest of the suite, and be
checked again whenever the model changes, gets a `.vprj` file for the
validation script. See [Validation Suite: Adding an asm
test](validation_suite.md#adding-an-asm-test).

---

`validation/sparc_core/asm/README.md` credits the AJIT sources from which the
assembly tests were adapted. `docs/compliance/README.md` lists the
specific, understood differences from AJIT's own reference results.
They are kept apart from the maintained suite, since they are known
differences in implementation, not bugs.
