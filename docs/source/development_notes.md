# Development Notes

This page is for contributors. It covers extending the core, adding
tests, or building on this model for a larger system.

---

## Repository layout

```
SparcV8_core/
  model/
    cpp_common_code/          SparcCore, the core, timing-agnostic. Shared by both drivers.
                                mmu/, cache/, devices/ and apara/ hold the MMU, the L1 caches,
                                the peripheral devices and the APARA engine.
    sitar_component_models/    The reusable Sitar procedures and modules every configuration
                                 is built from.
    system_models/              One folder per configuration (core_only/, core_mmu/, ...,
                                  sparc_apara/, multicore/), each with its own cpp_model/ (0-delay driver)
                                  and sitar_model/ (Sitar-timed driver) subfolders.
    build_scripts/               Shared build logic every configuration's own build.sh invokes.
  validation/
    sparc_core/         One SPARC core, with or without the MMU, devices and caches.
      asm/                Instruction-level assembly test suite.
      c/                  Self-validating bare-metal C mini-benchmark suite, including the
                            component suites c/mmu/, c/devices/ and c/caches/.
      test_simple_ADD/    Canonical copy of the bundled walkthrough example.
    sparc_apara/        The SPARC using the APARA engine (sparc_apara only).
    apara/              The APARA engine's own test suites and their runner (apara only).
    multicore/          Programs that run on several cores at once (multicore only).
  compiler/               SPARC V8 cross-toolchain + build scripts.
    include/                Bare-metal C routines for the devices and the APARA engine.
    apara/                  The APARA engine's assembler, disassembler and C compiler.
    sparc_common_routines/  The multicore library: locks, interrupts, TLB shootdown, OpenMP.
  debug/                   gdb convenience commands (sparc.gdb) for runtime inspection.
  docs/                    This documentation site.
    source/                  The pages of this site (MkDocs docs_dir).
    generated_site/           Prebuilt, committed output. See "Building the docs site" below.
    mkdocs.yml, requirements.txt, *_pygments_lexer/  Build config, pinned dependencies, and
      vendored syntax lexers (Sitar, SPARC assembly, APARA mcode).
    compliance/               Documented, specific divergences from AJIT's own reference results.
  log_viewer/              Offline browser tool for viewing an instruction/state trace.
  performance_evaluation/  Performance measurements of the simulator and of the simulated systems.
```

Each of `model/cpp_common_code/`, `model/sitar_component_models/`, and
every `model/system_models/<config>/{cpp_model,sitar_model}/` has its own
`README.md` with a per-file breakdown. Start there for source-level
detail. See also [Model Components](model_components.md) for the
per-component picture, and [Model
Configurations](model_configurations.md) for how they're assembled
into each testbench.

---

## Building the docs site

The setup and the build commands are in [Installation, step
6](installation.md#6-optional-install-mkdocs). `generated_site/` is
committed, not gitignored, so it is rebuilt and committed together
with any change under `source/`.

---

## Where ISA semantics live

`SparcCore` (`model/cpp_common_code/SparcCore.cpp`) is the single source
of truth for instruction behavior, closely following the SPARC V8 manual
with section citations throughout. Both drivers call the same methods in
the same order. A fix to an instruction's semantics, or a new
instruction, belongs here, not in either driver. The fix then applies
to both models automatically, and `validation/sparc_core/asm/` runs against both
(see [Getting Started](getting_started.md)) and will catch a regression
in either.

## Where timing lives

Timing is deliberately kept out of `cpp_common_code/` entirely.
`SparcThread.sitar` and its supporting files (`OpcodeLatencies.h`,
`VirtualMainMemoryInterface.sitar`, `VirtualMainMemory.sitar`, and,
where an MMU is present, `Mmu.sitar`, `PhysicalMainMemoryInterface.sitar`,
`PhysicalMainMemory.sitar`, and each configuration's own top-level
composition file, e.g. `System.sitar` in `core_mmu`) are the only place
cycle counts exist. The same holds for the later components: the
caches' timing is in `L1Caches.sitar`, the devices' in
`PeripheralDevices.sitar`, the buses' in `SystemBridge.sitar`,
`SystemInterconnect.sitar` and, for `multicore`, `CoherentBridge.sitar`, and the APARA engine's in its `Apara*.sitar`
modules. One exception: the engine's instruction latency table, and the
other plain C++ helpers its pipeline stages share, are in
`cpp_common_code/apara/AparaTiming.h`. Only the timing model uses them,
the functional engine never does. See [Performance
Modeling](performance_modeling.md).

## Linking against libquadmath

`FloatingPointFunctions.h` needs `libquadmath` for quad-precision support.
`sitar compile --cflags` only reaches the compile step (`CCFLAGS`), never
the link step, so linking an extra library needs `sitar compile`'s
separate `-l`/`--libs` option instead.
`model/build_scripts/build_sitar_model.py` builds with `-l quadmath`, and
any other build script for this model must do the same.

## Test-suite conventions

See [Writing and Running Assembly Programs](writing_and_running_assembly_programs.md)
for the full test-authoring format. A few conventions help when reading
existing tests:

- Every test always halts via `ta 0` with traps disabled, landing the
  core in `error_mode`. This is the deliberate, universal "done" signal
  described on that page, not a failure indicator by itself.
- A new configuration lists what it contains in a `COMPONENTS` file in
  its folder, and a new suite folder that needs more than the SPARC core
  says so in a `REQUIRES` file, so that `validation/run_tests.py` runs
  each suite only on the configurations that can run it (see [Validation
  Suite](validation_suite.md#which-tests-run-on-which-configuration)).
- A suite folder whose tests take long, and should be chosen rather than
  run in every regression, gets a `TIER` file that says `long` (see
  [Long tests](validation_suite.md#long-tests)).

---

## Compatibility with the AJIT Processor

AJIT is a SPARC V8 processor developed at IIT Bombay (see [Reference
Documents](references.md)). The models in this project serve as
an approximate timing model of AJIT, for its design exploration and
software development.

Some components and validation tests are adapted directly from the
AJIT project, particularly the MMU, the devices, and the assembly
validation suite. The core model itself is developed independently.
There are several divergences between the two models and their tests.
These divergences are documented in detail in `docs/compliance/`.
