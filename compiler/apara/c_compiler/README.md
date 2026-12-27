# compiler/apara/c_compiler/

The APARA engine's C compiler, and its own tests. Python 3, standard
library only.

| Path | What |
|---|---|
| `apcc.py` | The compiler: `apcc.py prog.c` writes `prog.mcode` and `prog.data`. |
| `include/apara.h` | The intrinsics and directives in plain C, so that a program written for the engine also compiles with an ordinary C compiler. |
| `docs/apcc_design.pdf` | How the compiler works, for someone who changes it or the engine: the engine's rules it relies on, each stage, its limits, and what to change when a rule changes. Built from `apcc_design.tex` by `docs/make_design.py`. |
| `tests/run_tests.py` | Runs the compiler's tests. |
| `tests/unit/` | Tests of each stage, one file per stage: small programs with expected results written by hand. |
| `tests/kernels.py` | Puts every C kernel of `validation/apara/` and `validation/sparc_apara/` through the checkers. |
| `tests/random_programs/` | Random C programs, compared with what the host's C compiler makes of them, and in `found/` the small programs that once went wrong. |
| `tests/limits/` | What the compiler cannot do today, one test for each limit. |
| `tests/check_mutants.py` | Tests the tests: plants bugs in copies of the compiler, each of which some test must catch. |
| `tests/checkers/` | The two checkers and the interpreter they use (see below). |
| `tests/support.py` | What the tests share. |

The language, for someone writing a kernel, is described in [The APARA C
Compiler](https://sitar-sim.github.io/SparcV8_core/apara/compiler.html).

## Running the tests

```sh
python3 compiler/apara/c_compiler/tests/run_tests.py            # everything
python3 compiler/apara/c_compiler/tests/run_tests.py schedule   # one stage
python3 compiler/apara/c_compiler/tests/run_tests.py --long     # 3000 random programs instead of 100
```

The normal run takes about a minute and a half. No engine model has to be
built. The random programs use the host's C compiler (`gcc`, or `HOST_CC`)
for the right answers, and also run on the engine's cpp_model when it is
built.

Run them after any change to `apcc.py`. Then run the engine's C suites,
which run compiled programs on the models:

```sh
python3 validation/apara/run_tests.py
python3 validation/apara/check_c_on_host.py
```

The run also checks that the design document still matches the compiler: its
listings, and the functions and tests it names. If it does not, correct the
text and run `python3 compiler/apara/c_compiler/docs/make_design.py`, which
needs `pdflatex`.

A change that alters the code of a kernel in `validation/sparc_apara/`
also changes its committed `.c.h` header, which `validation/build_hex.py`
regenerates.

## The checkers

Every program that a test compiles goes through two checkers
(`support.compile_ok`). They know the engine's rules, but share no
analysis with the compiler, and check that this one compilation kept the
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

## Random programs

```sh
cd compiler/apara/c_compiler/tests/random_programs
python3 random_test.py --minutes 10     # new seeds each time
python3 random_test.py --reduce 1234    # make the program of a failing seed small
```

`generator.py` turns a seed into a C program that keeps to defined C and
to what the compiler promises. `judge.py` compiles it at both levels,
through the checkers, and compares every global with the host's result. Its
message says which stage to look at. When a program fails, reduce it, fix
the compiler, and keep the small program in `found/`, whose programs every
run judges again.

## Limits

`limits/limits.py` lists each limit with its reason, a program, today's
outcome and the outcome wanted. For example, 65 nested calls give a compile
error, or stop the thread when they are recursive, and should one day
work. A limit's test passes as long as today's outcome is exactly the one
written down. When the wanted outcome appears, the run fails with `LIFTED`
and says what to update, so a limit cannot go away unnoticed.

## Testing the tests

```sh
python3 compiler/apara/c_compiler/tests/check_mutants.py
```

This plants 50 bugs, one at a time, in copies of `apcc.py`, and runs the
tests on each copy. It takes about ten minutes. Run it after changing the
tests, or after adding a stage or a rule to the compiler, together with a
planted bug that breaks the new rule.

## Adding a test

A test of a language feature or a stage goes in that stage's file in
`tests/unit/`. `self.results(source, name=value, ...)` compiles the source
at `-O0` and `-O1`, through the checkers, runs it, and compares its
globals. Work the expected values out by hand, from C's rules. A value
copied from the compiler's own output tests nothing. Test the scheduler's
rules on single instructions, as `test_schedule.py` does, since a program
may never put them to use.
