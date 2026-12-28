# Validation Suite

Validating a processor model can mean different things: functional
(does each instruction do the right thing), timing or microarchitectural
(does it take the right number of cycles, in the right order), or both.
This project's SPARC suite, in `validation/sparc_core/asm/` and `validation/sparc_core/c/`, is
purely **functional**. There are no SPARC timing tests here. Both models drive the exact same `SparcCore` (see
[Models](index.md#models)), so this one suite validates both, and
catches a regression in either.

It checks the core's instruction-level behavior against the SPARC V8
manual, in two ways:

- **`validation/sparc_core/asm/`**, hand-written assembly, each test targeting one
  instruction (or a small family of closely related ones) in isolation.
- **`validation/sparc_core/c/`**, compiled from freestanding C, each test a small
  self-validating program (a sort, an FFT, a checksum) exercising many
  instructions together the way a real program would.

It consists of two things: the tests themselves (see "What's in a test"
below), and a script, `validation/run_tests.py`, that runs them all and
prints a pass/fail summary (see "The validation script" below).

Beside the SPARC suite, further suites test the components of the
larger configurations: the MMU, the peripheral devices, the caches, and
the APARA engine, both on its own (with timing tests too) and driven by
a SPARC program. Each suite runs only on the configurations that have
its components (see [Which tests run on which
configuration](#which-tests-run-on-which-configuration)).

This page covers how a test is put together, how to run the suite, and
how to add a new one. For actually *writing* a test program (the trap
table, the pass-fail convention, structuring a self-validating C test),
see [Writing and Running Assembly Programs](writing_and_running_assembly_programs.md)
and [Writing and Running C Programs](writing_and_running_c_programs.md).

---

## What's in a test

Every test is a matched set of files sharing one name, for example
`ADD.s`, `ADD.hex`, `ADD.objdump`, `ADD.vprj`, and `ADD.expected`
(`validation/sparc_core/asm/integer_alu/Arithmetic/Add/`). Only two of these are
written by hand:

- **`<name>.s` or `<name>.c`**, the source program.
- **`<name>.vprj`**, its expected final state, in the human-friendly
  format described below.

The rest are derived automatically, not hand-written (though `.hex` and
`.objdump` are still committed as build artifacts, see "The validation
script" below for why):

- **`<name>.hex`**, the memory image compiled from the source, loadable
  directly by either model.
- **`<name>.objdump`**, its disassembly plus full symbol table, useful
  for finding an address to give gdb, see
  [Examining Core State at Runtime Using GDB](examining_core_state_with_gdb.md#finding-addresses).
- **`<name>.expected`**, the `.vprj`'s checks rewritten into the plain
  format the checker executables themselves take as a direct
  command-line argument, see
  [Getting Started](getting_started.md#check-the-result-automatically).

In short, `.vprj` is what you write, once, by hand. `.expected` is what
`run_tests.py` generates from it, fresh, every time the test runs. It's
never edited directly, and isn't committed to git. The one exception is
`validation/sparc_core/test_simple_ADD/test_simple_ADD.expected`, which is committed
so that [Getting Started](getting_started.md#check-the-result-automatically)
works right after cloning.

### The `.vprj` expected-results format

```
SOURCES = ADD.s

RESULTS =
g1=0x00000080
o0=0x00000005
o2=0xFFFFFFFB
```

- `SOURCES` names the paired `.s`/`.c` file.
- Each `RESULTS` line is either a register check (`<name>=<hex value>`,
  register mnemonics `g1`-`g7`, `o0`-`o7`, `l0`-`l7`, `i0`-`i7`,
  `f0`-`f31`, `psr`, `fpsr`, `y`, `wim`, `tbr`, `pc`, `npc`,
  `asr0`-`asr31`) or a memory check (`m[<hex addr>]=<hex value>`, a
  word-aligned 32-bit read).
- Either kind of line accepts an optional trailing mask
  (`m[0x148] = 0x00000021 0x00000021` checks only the bits set in the
  mask. See `validation/sparc_core/asm/floating_point/fp_exceptions/accrued_inexact.s`
  for a real example distinguishing individual FSR bits.)
- On the `multicore` configuration a register check may name a core,
  as in `core2.o0=0x00000001`. A register check without a core prefix
  checks core 0.
- `asi = ...` lines are recognized and ignored.
  `MemCore` is a single flat address space with no ASI distinction.

Before running a test, `run_tests.py` parses this and normalizes it into
the plain `REG <name> <hex value> [mask]` / `MEM <addr> <hex value>
[mask]` format, writing it to a `.expected` file alongside the test.

Optional lines, used by the device, APARA and multicore tests:

- `STARTUP = crt0_interrupts.s`, before `RESULTS`, links that startup
  file instead of `compiler/crt0.s` (C tests only). Multicore tests use
  `STARTUP = crt0_multicore.s`.
- `COMPILE_OPTIONS = -fopenmp`, before `RESULTS`, adds options to the
  compiler's command line (C tests only).
- `MCODE = kernel.mcode`, before `RESULTS`, names an APARA engine
  program the test carries, in mcode or in C (`MCODE = kernel.c`).
  Before compiling, `build_hex.py` assembles or compiles it, and writes
  it out as a C header, `kernel.mcode.h` (or `kernel.c.h`), for the test
  to `#include` (C tests only, may be repeated). See [Programming the
  System](apara/system_programming.md#carrying-the-engines-program).
- `MAX_CYCLES = 1000000`, before `RESULTS`, raises the cycle limit for
  a test that legitimately runs long (the runner uses the larger of this
  and its `--max-cycles`).
- `RUN_OPTIONS = --coherent`, before `RESULTS`, adds options to the
  simulator's command line, for a test that only makes sense in one mode
  of a configuration.
- `serial_lines = "text"`, on the multicore configuration, checks that the lines sent
  are these, in any order, for cores whose order of printing is not fixed.
- `serial_out = "text"`, among the results, checks the exact bytes the
  program sent out through the Serial device (C-style escapes such as
  `\n` and `\x41` work). Only configurations with devices check it.

A test's received serial input, if it needs any, is a file named after
the test with the extension `.serial_in`, next to its `.hex`.

---

## The validation script

A two-phase pipeline, so the existing suite can be run without a
cross-compiler installed at all.

```sh
# phase 1 (needs the sparc-elf toolchain): assembles/compiles .s or .c
# into .hex, only needed when you add or edit a test's source
validation/build_hex.py validation

# phase 2: runs the already-built .hex against a model
validation/run_tests.py validation
```

```
[PASS] validation/sparc_core/asm/misc/save_restore/SAVE.vprj
[PASS] validation/sparc_core/asm/misc/stbar_unimp_nop_sethi/STBAR_UNIMP_NOP_SETHI.vprj

<passed>/<total> tests passed
```

Since `.hex` files are committed to git, phase 2 alone is enough to run
the existing suite. Phase 1 is only needed after adding or editing a
`.s`/`.c` source, and also (re)generates that test's `.objdump`.

You can point `run_tests.py` at any subset too, not just the
`validation` root:

```sh
validation/run_tests.py validation/sparc_core/asm/floating_point
validation/run_tests.py validation/sparc_core/c
```

It recurses to find `.vprj` files, so nesting is free. Tests the
configuration cannot run are skipped, and listed at the end (see [Which
tests run on which
configuration](#which-tests-run-on-which-configuration)).

### Options

| Option | Does |
|---|---|
| `--config NAME` | Which `system_models` configuration to run against, default `core_only`. E.g. `--config core_mmu` runs against `model/system_models/core_mmu/`'s own executables instead, and runs only the tests `core_mmu` can run. |
| `--sitar` | Run against the chosen configuration's Sitar-timed model instead of its plain C++ model (the default). Same CLI, same `.vprj` format, same PASS/FAIL/OVERALL output either way. See [Getting Started](getting_started.md#the-sitar-timing-model) to build it. |
| `--max-cycles N` | Per-test cycle limit, default 200,000. A test that hasn't halted by then is reported as a failure, rather than hanging forever on a genuine bug. A "cycle" means one complete instruction executed against the plain C++ model, and an actual clock cycle against the Sitar-timed model, see [Getting Started](getting_started.md#the-sitar-timing-model). |
| `-v` | Show every check's result, not just failures. |

```sh
validation/run_tests.py validation --config core_mmu --sitar -v
validation/run_tests.py validation/sparc_core/asm/control_transfer --max-cycles 50000
```

`validation/clean.sh [folder]` removes generated build byproducts (`.o`,
`.elf`, `.expected`) without touching `.hex`/`.s`/`.c`/`.vprj`/`.objdump`.

---

## Which tests run on which configuration

Not every test can run on every configuration: the MMU tests need an
MMU, the APARA tests an engine. Two small files decide which tests a
configuration runs, so that you can always point `run_tests.py` at the
whole of `validation/`:

- **`COMPONENTS`**, in each configuration's folder
  (`model/system_models/<config>/COMPONENTS`), lists what the
  configuration contains.
- **`REQUIRES`**, in a suite's folder, lists what its tests need.
  Requirements add up down the tree: a test needs everything its own
  folder's and every parent folder's `REQUIRES` file lists.

`run_tests.py --config <config>` runs the tests whose requirements the
configuration has, and lists the folders it skipped, with the reason:

```text
skipped 13 test(s) under validation/sparc_core/c/caches: core_only has no caches
skipped 9 test(s) under validation/sparc_core/c/devices: core_only has no devices
skipped 16 test(s) under validation/sparc_core/c/mmu: core_only has no mmu
skipped 144 test(s) under validation/apara: core_only has no apara_standalone
skipped 122 test(s) under validation/multicore: core_only has no devices, multicore
skipped 28 test(s) under validation/sparc_apara: core_only has no apara, devices

241/241 tests passed (331 skipped)
```

The components, and which configuration has which:

| Configuration | `COMPONENTS` |
|---|---|
| `core_only` | `sparc` |
| `core_mmu` | `sparc mmu` |
| `core_mmu_devices` | `sparc mmu devices` |
| `core_l1cache_mmu_devices` | `sparc mmu devices caches` |
| `sparc_apara` | `sparc mmu devices caches apara` |
| `multicore` | `sparc mmu devices caches multicore` |
| `apara` | `apara_standalone` (the engine alone, no SPARC core) |

And the suites, with what they require, and where they run:

| Folder | `REQUIRES` | Runs on |
|---|---|---|
| `sparc_core/asm/`, `sparc_core/c/` (the benchmarks), `sparc_core/test_simple_ADD/` | `sparc` | every SPARC configuration |
| `sparc_core/c/mmu/` | `sparc mmu` | `core_mmu` and later |
| `sparc_core/c/devices/` | `sparc devices` | `core_mmu_devices` and later |
| `sparc_core/c/caches/` | `sparc caches` | `core_l1cache_mmu_devices`, `sparc_apara`, `multicore` |
| `sparc_apara/` | `sparc devices apara` | `sparc_apara` |
| `multicore/` | `sparc devices multicore` | `multicore` |
| `apara/` | `apara_standalone` | `apara`, with its own runner, `validation/apara/run_tests.py` |

The engine's own suites, in `apara/`, are engine programs rather than
SPARC programs, so they have their own format and runner (see [APARA
Validation Suite](apara/validation.md#the-engine-suites-validationapara)). `run_tests.py
--config apara` says so, and stops.

A new configuration needs only its `COMPONENTS` file to work with every
existing suite. A new suite that needs more than the SPARC core gets a
`REQUIRES` file.

### Long tests

Some tests take long, and are meant to be chosen rather than run in every
regression. A `TIER` file that says `long` marks them, for its own folder
and every folder below it. `run_tests.py` skips those tests unless it is
given `--long`, or unless the folder it searches is the long folder or
lies inside it, since naming that folder is itself the choice. It lists
them with the other skipped folders:

```text
skipped 5 long test(s) under validation/multicore/soak: add --long, or run that folder itself

117/117 tests passed (5 skipped)
```

Today only `multicore/soak/` is long. Its programs run once each, with a
fixed seed. The longer checks, such as many seeds of the same programs,
deliberate mistakes in the libraries and other numbers of cores, are
separate scripts that a regression never runs (see [Multicore
Validation](multicore/validation.md#running-the-suite)).

---

## Comparing the models with each other

A `.vprj` file checks only the values its author listed. A model that
also stored something at a wrong address would still pass. The script
`validation/compare_models.py` runs each test on two models and compares
the whole final state: every register of every core, including all the
register windows, all of main memory, the number of instructions
executed, and the output of the Serial device.

```sh
validation/compare_models.py                                                # every configuration
validation/compare_models.py validation/sparc_core/c --config core_mmu      # one folder, one configuration
validation/compare_models.py validation/multicore --checks parallel --threads 2 4
```

It makes three checks:

| Check | Compares | What must agree |
|---|---|---|
| `cpp-sitar` | The cpp_model with the sitar_model, on every configuration | The final state. The cpp_model has no timing, so cycles are not compared. |
| `parallel` | The multicore sitar_model built with `--openmp`, on two host threads, with the serial build | Everything, including the cycles and every counter of `--stats`. |
| `one-core` | The multicore sitar_model running one core with `core_l1cache_mmu_devices` | The final state and the cycles. |

Some values may rightly differ between the cpp_model and the
sitar_model. Cores interleave differently in the two, so a core may go
round a waiting loop a different number of times, or take a lock in a
different order. The script finds these values by itself. It runs the
cpp_model under several [schedules](multicore/execution_model.md), or,
for a program on one core, at several timer speeds. A value that is the
same in all of these runs does not depend on order or on time, so the
sitar_model must agree with it. The others are left out, and `-v` prints
how many there were for each test. With several cores it also leaves out
what no program can use once every core has halted, which is the memory
below each core's stack pointer and the register windows of calls that
have returned. A few tests need more than this, such as a program that
counts how often it polls the engine. The table `TIMING` in the script
lists them, with the values concerned and the reason.

```text
core_l1cache_mmu_devices, uncached: cpp-sitar           48/48 the same (3 with values that depend on order or time)
OVERALL: PASS
```

A difference is listed with its value in each of the two runs, and with
the name of the variable if the word belongs to one:

```text
[DIFFERENT] core_l1cache_mmu_devices, uncached: cpp-sitar: sparc_core/c/mmu/access_fault_matrix/access_fault_matrix
    m[0xfffff9c]: 0x0, 0x1
    m[0xfffffd4]: 0x0, 0x1000000
```

This one was a mistake in the sitar_model that every test had passed. A
load that faults, while the MMU's NF bit keeps the fault from trapping,
returned data left over from an earlier access when the configuration
had caches. It now returns 0, as the cpp_model does.

The script was also tried on a sitar_model with a deliberate mistake, one
extra store to an unused address for every 1000 writes. The 18 multicore
tests run on it all passed under `run_tests.py`, and the script reported
a difference in each.

The script needs the simulators built, but not the cross compiler. It
uses all of the host's CPUs, or as many as `--jobs` says. On a laptop
with four CPUs, everything takes about 35 minutes, most of it for the
multicore tests with the caches off. The state of
the APARA engine is compared on the `apara` configuration only. On
`sparc_apara` the comparison covers the SPARC core and main memory,
where the engine's results arrive. The final state comes from each
simulator's `--dump-state` option (see [Getting
Started](getting_started.md#check-the-result-automatically)).

---

## The test collection

The tests are grouped by the system they test, one folder each under
`validation/`. `sparc_core/` tests one SPARC core, `apara/` the engine
alone, `sparc_apara/` a SPARC core using an engine, and `multicore/`
several cores sharing memory. A later system gets a folder of its own
at the same level. (Until December 2026 the SPARC core's suites were
`validation/asm/`, `validation/C/` and `validation/test_simple_ADD/`. A
clone updated across that change may keep untracked build outputs in
those old folders, which the runner ignores and which can be deleted.)

The SPARC core's suite, `sparc_core/`, has two sub-suites side by side,
both using the same `.vprj` format and the same two-phase pipeline
above. The component suites follow in the next section.

- **`asm/`**  
    Hand-written assembly tests, each targeting one instruction (or a
    small family of closely related ones, such as every branch
    condition) in isolation: integer ALU ops, control transfer
    (branches, traps, call, jump, `rett`), loads and stores (including
    atomic and coprocessor variants), and floating point. Organized into
    category subfolders: `integer_alu/`, `floating_point/`,
    `control_transfer/`, `data_transfer/`, `misc/`. `compiler/assemble.sh`
    builds a test's `.s` into `.hex`/`.objdump`, called automatically by
    `build_hex.py` above.
- **`c/`**  
    Self-validating bare-metal C mini-benchmarks, each compiled program
    exercising a sequence of C-level operations together (loops, arrays,
    structs, global variables) the way a real program would, rather than
    one instruction in isolation. `compiler/compile_c.sh` builds a test's
    `.c` the same way. Every test here follows the same shape: compute
    something, compare it against a golden value computed once on the
    host machine and hardcoded right there in the source, and report
    pass (`1`) or fail (`0`) in `%o0`.
    Its `.vprj` then only ever has to check `o0=1`, instead of
    re-embedding the golden value a second time. See
    [Writing and Running C Programs](writing_and_running_c_programs.md#structuring-a-test-program)
    for the full convention, and `array_sum/array_sum.c` for a worked
    example.

    | Test | What it computes |
    |---|---|
    | `array_sum` | Sum of a small int array |
    | `matrix_mul` | 3x3 integer matrix multiply |
    | `fft` | 4-point integer radix-2 FFT |
    | `root_finding` | Integer square root via Newton-Raphson |
    | `integer_sort` | Bubble sort |
    | `gcd` | Euclidean algorithm |
    | `fibonacci` | Iterative Fibonacci |
    | `prime_sieve` | Sieve of Eratosthenes |
    | `checksum` | Byte-array checksum |
    | `dot_product` | Integer vector dot product |

Alongside them sits `sparc_core/test_simple_ADD/`, one more `.vprj` test, but its
main job is as the small worked example used throughout the docs (every
configuration's `run_simple_test.sh` reads the files here directly, and
`log_viewer/` symlinks to the reference trace produced here, rather than
keeping their own copies), see `validation/README.md`.

---

## Adding an asm test

1. Pick an existing category folder under `validation/sparc_core/asm/`
   (`integer_alu/`, `floating_point/`, `control_transfer/`,
   `data_transfer/`, `misc/`), or add a new subfolder for a new, focused
   group of tests.
2. Write `<name>.s`. See
   [Writing and Running Assembly Programs](writing_and_running_assembly_programs.md)
   for the full format: the required setup, the trap table, and the
   pass-fail convention every test shares.
3. Build and run it directly first, to find the actual final register
   values, see
   [Assembling to generate a memory image](writing_and_running_assembly_programs.md#assembling-to-generate-a-memory-image-hex)
   (`compiler/assemble.sh <name>.s`, then
   `model/system_models/core_only/cpp_model/executable/sparc_sim_cpp_core_only
   <name>.hex` with no expected-results argument, prints the final state).
4. Write `<name>.vprj`, naming `<name>.s` as its `SOURCES` and listing
   the register (and, if needed, memory) values from step 3 that you
   want checked, see the format above.
5. Run `validation/build_hex.py <folder>` to (re)generate `<name>.hex`
   and `<name>.objdump` through the suite's own tooling (`build_hex.py`
   finds a folder's `.vprj` files and reads `SOURCES` to know what to
   build, so this step needs the `.vprj` to already exist, from step 4).
6. Run `validation/run_tests.py <folder>` to check it passes.

No registration step anywhere else, `run_tests.py` and `build_hex.py`
both recurse automatically.

---

## Adding a C test

1. Add a new folder under `validation/sparc_core/c/`, one per test.
2. Write `<name>.c`, freestanding (no libc, see
   [Writing and Running C Programs](writing_and_running_c_programs.md)),
   following the same self-validating shape as the existing benchmarks:
   compute something, compare it against a golden value computed on the
   host, and report pass (`1`) or fail (`0`) in `%o0`.
3. Write `<name>.vprj`, naming `<name>.c` as its `SOURCES`. Since the
   test already computed its own pass/fail, its `RESULTS` is almost
   always just `o0=1`.
4. Run `validation/build_hex.py <folder>` to generate `<name>.hex` and
   `<name>.objdump` from it (picking `compiler/compile_c.sh`
   automatically, based on the `.c` extension). As with an asm test,
   this needs the `.vprj` to already exist, since `build_hex.py` reads
   its `SOURCES` line to know what to build.
5. Run `validation/run_tests.py <folder>` to check it passes.

---

## Component validation suites

The suite above is purely functional, and purely for the SPARC core
itself: every opcode, exercised in isolation or as part of a larger C
program. Alongside it, dedicated test suites validate individual
components, each living in its own folder:

- **`validation/sparc_core/c/mmu/`**  
    The MMU: register access, page-table walks, TLB hit/miss/fill,
    faults (including the trap a faulting store must take), probe and
    flush, bypass. See [Model Components](model_components.md#mmu).
- **`validation/sparc_core/c/devices/`**  
    The timer, interrupt controller (including interrupt delivery to a
    real trap handler, priority, masking, and IPIs), and serial device
    (output, polled and interrupt-driven input). Needs
    `core_mmu_devices`. See [Peripheral Devices](peripheral_devices.md).
- **`validation/sparc_core/c/caches/`**  
    The L1 caches: write-through, staleness until a flush, device
    registers never cached, atomics on a cached line, and synonyms, in
    every combination of virtual address and context, with the MMU on.
    Needs `core_l1cache_mmu_devices`. The whole suite above also runs
    through the caches on that configuration, and with every ordinary
    access cached if you set `SPARC_ALWAYS_CACHEABLE=1` in the
    environment.
- **`validation/multicore/`**  
    Programs that run on several cores at once: startup of every core,
    the run ending only once every core has halted, interrupts to
    chosen cores, OpenMP programs, and three worked examples. Needs
    `multicore`. The expected results are written for its default four
    cores, and a script runs the suite on one to three cores too (see
    [Other numbers of cores](multicore/validation.md#other-numbers-of-cores)). See the [Multicore Validation
    Suite](multicore/validation.md) page.
- **`validation/sparc_apara/`**  
    An APARA engine driven from a SPARC program, in five suites:
    `basic/` (each part of the engine's interface), `setup/` (bringing
    the engine up, and complete offloads by polling and by interrupt),
    `threads/` (one to four engine threads), `interference/` (whether
    threads, the SPARC and the DMA unit disturb one another), and
    `linalg/` (linear algebra offloaded to the engine). Needs
    `sparc_apara`. On the sitar_model, run them with `--max-cycles
    50000000`. See [APARA Validation Suite](apara/validation.md#the-system-suites-validationsparc_apara).
- **`validation/apara/`**  
    The APARA engine on its own, with its own test format and runner,
    in nine suites: every instruction (`isa/`), sequences, hazards, the
    branch predictor, programs the assembler must reject, timing,
    hand-written kernels, programs compiled from C, and the model's
    deviations. Unlike the SPARC suite, it also checks timing: cycle
    and mispredict counts, derived by hand for the default timing
    settings, which the timing model must match exactly. See [APARA
    Validation Suite](apara/validation.md#the-engine-suites-validationapara).

For example, to run the MMU validation suite on `core_mmu`, build that
configuration first (see [Getting
Started](getting_started.md#the-other-configurations)):

```sh
model/system_models/core_mmu/cpp_model/build.sh
```

then run the suite against it:

```sh
validation/run_tests.py validation/sparc_core/c/mmu --config core_mmu
```

This same suite runs unmodified on any other configuration that also
includes an MMU, such as `core_mmu_devices`. Without `--config`, the
runner uses `core_only`, which has no MMU, and skips the whole suite.

---

## Credits: validation suite of the AJIT SPARC V8 processor

Most of `validation/sparc_core/asm/`'s tests, and the scripts that build and run
this suite, are adapted from the **AJIT processor project** (IIT
Bombay), specifically its `ajit32` instruction-level verification suite.
Many more tests have since been added as part of this project (the
quad-precision suite, the `validation/sparc_core/c/` benchmarks, and the MMU suite
above, none of which exist in AJIT's own tests). Tests adapted directly
from AJIT carry their original author credit inline, and are listed as
such in `validation/sparc_core/asm/README.md` and [Authors](authors.md). Tests
developed as part of this project are not AJIT-derived.

A handful of specific, well-understood divergences between this model's
behavior and AJIT's own reference results are documented, with
side-by-side expected-vs-actual data, in `docs/compliance/README.md`,
rather than silently patched or dropped. These are kept separate from
the maintained suite (`docs/compliance/`, not `validation/`), since they
represent understood implementation differences from AJIT's own
hardware, not bugs in this model.
