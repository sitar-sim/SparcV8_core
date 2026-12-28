# validation/

The validation suites. The SPARC suites check functional correctness
only (no SPARC timing/pipeline tests); the APARA engine's own suites,
`apara/`, also check the engine's timing model.

## What's here

The suites are grouped by the system they test. Each top-level folder
below is one system, and its `REQUIRES` file says which configurations
can run it.

| Folder | System under test | Configurations |
|---|---|---|
| `sparc_core/` | One SPARC core, with or without the MMU, devices and caches | every SPARC configuration (its component suites need more, see below) |
| `apara/` | The APARA engine alone | `apara` |
| `sparc_apara/` | One SPARC core using one APARA engine | `sparc_apara` |
| `multicore/` | Several SPARC cores sharing memory and devices | `multicore` |

A later system, such as several cores each using engines, gets a folder
of its own at this level. Programs that measure rather than check, such
as benchmarks and simulation speedups, are kept out of `validation/`.
The shared tools stay at the top: `run_tests.py`, `build_hex.py`,
`compare_models.py`, `vprj.py` and `clean.sh`.

Until December 2026 the SPARC core's suites were `validation/asm/`,
`validation/C/` and `validation/test_simple_ADD/`. A clone updated across
that change keeps its untracked build outputs (`.o`, `.elf`, `.expected`,
logs) in those old folders. They hold no `.vprj`, so the runner never
sees them, and the old folders can be deleted once they hold nothing of
your own.

- `sparc_core/asm/` -- hand-written, opcode-level assembly tests. See
  `sparc_core/asm/README.md`.
- `sparc_core/c/` -- bare-metal C tests. See `sparc_core/c/README.md`.
  Besides the benchmarks, it holds one folder per component suite:
  `mmu/`, `devices/`, `caches/`, each needing a configuration that has
  that component.
- `sparc_core/test_simple_ADD/` -- one more `.vprj` test, but its main
  job is as the small example program used throughout the docs and every
  configuration's own `run_simple_test.sh` script, which reads it from
  here directly rather than keeping a duplicate `.s`/`.hex`/`.objdump`.
  Its two reference traces (`test_simple_ADD.cpp_model.log`,
  `test_simple_ADD.sitar_model.log`) run the other way: each is a
  symlink back to `test_simple_ADD.log` in the `core_only` model folder
  that actually produces it (a trace file is always named after the hex
  file it ran, see `../docs/source/logging.md`), so building and running
  the example there keeps the tracked trace here up to date directly,
  nothing to manually copy. `log_viewer/test_simple_ADD.log` symlinks to
  the cpp one, for the log viewer's own demo (same name throughout, not
  a differently-named copy).
- `apara/` -- the APARA engine's own tests (mcode and C programs,
  functional and timing, hazards, the branch predictor), on the
  standalone `apara` configuration, with their own runner,
  `apara/run_tests.py`. See `apara/README.md`.
- `sparc_apara/` -- C programs for the SPARC that use an APARA engine:
  setup, threads, interference, linear algebra (the `sparc_apara`
  configuration). See `sparc_apara/README.md`.
- `multicore/` -- programs that run on several cores at once (the
  `multicore` configuration). See `multicore/README.md`.

Every SPARC test is a `<TEST>.<s|c>` + `<TEST>.vprj` pair. `.vprj`
lists the expected final state as `REG`/`MEM` checks. (The APARA
engine's tests have their own `.vprj` format, Ref `apara/apara_vprj.py`.)

## Which suites run on which configuration

A suite folder's `REQUIRES` file lists what its tests need (`sparc`,
`mmu`, `devices`, `caches`, `apara`, or `apara_standalone` for the
engine's own suites); requirements add up down the tree. Each
configuration lists what it has in its `COMPONENTS` file
(`../model/system_models/<config>/COMPONENTS`). `run_tests.py --config
<config>` runs the tests whose requirements the configuration meets, and
lists the folders it skipped, so the whole tree can be run against any
configuration:

```bash
python3 validation/run_tests.py validation --config core_only     # sparc_core/ without its component suites
python3 validation/run_tests.py validation --config sparc_apara   # everything but apara/
python3 validation/apara/run_tests.py                             # apara/, on the apara configuration
```

A new configuration needs only its `COMPONENTS` file; a new suite, a
`REQUIRES` file if it needs more than the SPARC core.

A folder whose `TIER` file says `long` holds tests meant to be chosen,
not run in every regression (today, `multicore/soak/`). `run_tests.py`
skips them unless given `--long`, or unless the folder it searches is
that folder or lies inside it:

```bash
python3 validation/run_tests.py validation/multicore --config multicore          # skips soak/
python3 validation/run_tests.py validation/multicore --config multicore --long   # includes it
python3 validation/run_tests.py validation/multicore/soak --config multicore     # soak/ alone
```

## Scripts

Roughly in the order you'd use them:

1. `source ../compiler/toolchain_env.sh` -- puts the sparc-elf toolchain on
   `PATH` (needed for step 2, and to build a model). See
   `../compiler/README.md`.
2. `build_hex.py <root_folder>` -- assembles/compiles each test's `.s`/`.c`
   source into a `.hex` memory image. Needs the toolchain. Only needed if
   you've added or edited a test; `.hex` files are committed to git, so
   this step isn't needed just to run the existing suite.
3. `../model/system_models/core_only/cpp_model/build.sh` or
   `../model/system_models/core_only/sitar_model/build.sh` -- build the
   checker binary to run tests against (not a script in this directory,
   listed here since it's the next step).
4. `run_tests.py <root_folder> [--config NAME] [--sitar] [--max-cycles N] [-v]`
   -- runs each test's `.hex` against the checker and reports PASS/FAIL.
   `--config` picks the configuration (default `core_only`), and the
   tests it cannot run are skipped (above). Doesn't need the toolchain.
5. `compare_models.py [folder] [--config NAME ...]` -- runs each test on two
   models, or on two builds of one, and compares the whole final state:
   the cpp_model with the sitar_model, a serial multicore run with a
   parallel one, and one core of `multicore` with
   `core_l1cache_mmu_devices`. Doesn't need the toolchain.
6. `clean.sh [root_folder]` -- removes generated build byproducts (`.o`,
   `.elf`, `.expected`). Leaves `.hex`/`.s`/`.c`/`.vprj`/`.objdump` alone.

`vprj.py` is a shared `.vprj`-parsing module used by the scripts above, not something you run directly.

---

Credit: some validation scripts and tests are from the AJIT project, IIT
Bombay. See `AUTHORS` in the repo root.
