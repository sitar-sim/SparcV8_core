# compiler/apara/c_compiler/

The APARA engine's C compiler, and its own tests. Python 3, standard
library only.

| Path | What |
|---|---|
| `apcc.py` | The compiler: `apcc.py prog.c` writes `prog.mcode` and `prog.data`. |
| `include/apara.h` | The intrinsics and directives in plain C, so that a program written for the engine also compiles with an ordinary C compiler. |
| `tests/run_tests.py` | Runs the compiler's tests. |
| `tests/unit/` | Tests of each stage, one file per stage: small programs with expected results written by hand. |
| `tests/kernels.py` | Puts every C kernel of `validation/apara/` and `validation/sparc_apara/` through the checkers. |
| `tests/checkers/` | The two checkers and the interpreter they use (see below). |
| `tests/support.py` | What the tests share. |

The language, for someone writing a kernel, is described in [The APARA C
Compiler](https://sitar-sim.github.io/SparcV8_core/apara/compiler.html).

## Running the tests

```sh
python3 compiler/apara/c_compiler/tests/run_tests.py            # everything
python3 compiler/apara/c_compiler/tests/run_tests.py schedule   # one stage
```

The tests need nothing but Python: no engine model has to be built.

Run them after any change to `apcc.py`. Then run the engine's C suites,
which run compiled programs on the models:

```sh
python3 validation/apara/run_tests.py
python3 validation/apara/check_c_on_host.py
```

A change that alters the code of a kernel in `validation/sparc_apara/`
also changes its committed `.c.h` header, which `validation/build_hex.py`
regenerates.

## The checkers

Every program that a test compiles goes through two checkers
(`support.compile_ok`). They know the engine's rules, but share no
analysis with the compiler, and prove that one compilation kept the
program's meaning, whatever choices the compiler made.

- **`allocation_check.py`** follows each value along every path of a
  function, through registers, spills, saves and calls. Each instruction
  must find the values it reads in the registers it reads.
- **`bundle_check.py`** compares the instructions before and after
  scheduling. Every register dependence must be kept, and two memory
  accesses may change places only if they are to different bytes. It works
  out the addresses itself, from the instructions and from a run.
- **`interpreter.py`** runs a compiled program, one thread, in Python. It
  is written from the documentation's [instruction set
  page](https://sitar-sim.github.io/SparcV8_core/apara/isa.html), and
  shares no code with the engine models.

The compiler hands them its instructions after each stage through the
`trace` argument of `compile_source`.

## Adding a test

A test of a language feature or a stage goes in that stage's file in
`tests/unit/`. `self.results(source, name=value, ...)` compiles the source
at `-O0` and `-O1`, through the checkers, runs it, and compares its
globals. Work the expected values out by hand, from C's rules. A value
copied from the compiler's own output tests nothing. Test the scheduler's
rules on single instructions, as `test_schedule.py` does, since a program
may never put them to use.
