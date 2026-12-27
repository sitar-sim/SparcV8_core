# compiler/apara/c_compiler/

The APARA engine's C compiler, and its own tests. Python 3, standard
library only.

| Path | What |
|---|---|
| `apcc.py` | The compiler: `apcc.py prog.c` writes `prog.mcode` and `prog.data`. |
| `include/apara.h` | The intrinsics and directives in plain C, so that a program written for the engine also compiles with an ordinary C compiler. |
| `tests/run_tests.py` | Runs the compiler's tests. |
| `tests/unit/` | Tests of each stage, one file per stage: small programs with expected results written by hand. |

The language, for someone writing a kernel, is described in [The APARA C
Compiler](https://sitar-sim.github.io/SparcV8_core/apara/compiler.html).

## Running the tests

```sh
python3 compiler/apara/c_compiler/tests/run_tests.py            # everything
python3 compiler/apara/c_compiler/tests/run_tests.py schedule   # one stage
```

Run them after any change to `apcc.py`. Then run the engine's C suites,
which run compiled programs on the models:

```sh
python3 validation/apara/run_tests.py
python3 validation/apara/check_c_on_host.py
```

A change that alters the code of a kernel in `validation/sparc_apara/`
also changes its committed `.c.h` header, which `validation/build_hex.py`
regenerates.
