# SPARC V8 System Simulation Models

Detailed, cycle-based simulation models of
[SPARC V8](sparcv8_Architecture_reference_Manual.pdf)-based systems,
and of the individual components they are built from.

- **Component models** of the SPARC V8 core, the MMU, the L1 caches and
  the peripheral devices. There is also a model of
  [APARA](apara/index.md), a custom accelerator engine designed at IIT
  Bombay.
- **Full system models of increasing complexity**, built from these
  components. They range from a single core with memory, through a core
  with an MMU, devices and caches, and a core with the APARA
  accelerator, to a system with a configurable number of cores (see
  [Configurations](#configurations)). A system with several cores and
  several accelerators is planned.
- **Two forms of every system model.** A functional-only model in C++,
  fast and with no notion of time, and a cycle-timed model in
  [Sitar](https://sitar-sim.github.io/sitar/).

The project also provides the following.

1. **A compiler suite**  
    The bundled `sparc-elf` cross-toolchain for SPARC programs in
    assembly and C, and this project's own assembler and C compiler for
    the APARA engine. See [Cross Compiler](cross_compiler.md).

2. **A validation suite**  
    Several hundred assembly and C test programs, each with its expected
    result, which serve both as examples and as checks of every model.
    See [Validation Suite](validation_suite.md).

3. **Logging and debugging**  
    A trace of each run, with a viewer for stepping through it and
    seeing the processor state at each step (see [Logging](logging.md)).
    Logging can be left out at compile time, for much faster long runs.
    The host's [GDB](https://en.wikipedia.org/wiki/GNU_Debugger) can
    also inspect the processor state while a model runs, independently
    of logging (see [Examining Core State at Runtime Using
    GDB](examining_core_state_with_gdb.md)).

4. **Detailed documentation and tutorials**  
    This site, starting from [Installation](installation.md) and
    [Getting Started](getting_started.md).

The models are meant to be used as:

- educational simulation models, to run programs and observe their
  execution, and
- above all, components of large-scale many-core and SoC cycle-based
  simulation models.

---

## What is SPARC V8?

SPARC (Scalable Processor ARChitecture) is a RISC instruction set
architecture originally developed at Sun Microsystems, derived from the
Berkeley RISC I/II research designs. SPARC V8 is the 32-bit revision of
this architecture, standardized as ANSI/IEEE Std 1754-1994. See the
[Wikipedia SPARC article](https://en.wikipedia.org/wiki/SPARC) for general
background and history.

SPARC's most distinctive architectural feature is a **register window**
file. A procedure call can get a fresh set of registers without spilling
to memory, simply by advancing a circular window into a larger physical
register file.

The authoritative specification for SPARC V8 is
[*The SPARC Architecture Manual, Version 8*](sparcv8_Architecture_reference_Manual.pdf),
included in this repository. This project's model follows it closely,
with section references cited throughout the source
(`model/cpp_common_code/SparcCore.cpp` in particular).

See [SPARC V8 Architecture](sparcv8_architecture.md) for an index into
the manual's chapters and appendices, with each entry linked directly to
its page in the bundled PDF.

---

## What is Sitar?

[Sitar](https://sitar-sim.github.io/sitar/) is a framework for modeling and
parallel simulation of synchronous (clocked) discrete-event systems. It
combines a domain-specific modeling language with a lightweight C++
simulation kernel. It is the framework this project's timing model is
built with.

- Sitar documentation: [sitar-sim.github.io/sitar](https://sitar-sim.github.io/sitar/)
- Sitar repository: [github.com/sitar-sim/sitar](https://github.com/sitar-sim/sitar)

This project's own repository is a *model built using Sitar*, not part of
Sitar itself. The links above lead to the modeling language and the
simulation kernel.

---

## Models

Both models described above are built on the same core implementation
(`model/cpp_common_code/`): an integer unit, a floating-point unit
(including quad-precision), register windows, and the full trap and
memory-access instruction set, with no notion of cycles, timing, or
pipelining of its own. The two models differ only in how they drive this
common code.

- **The C++ only functional model**  
    Lives in each configuration's own `cpp_model/` subfolder, e.g.
    `model/system_models/core_only/cpp_model/`. A plain host C++
    fetch-decode-execute-trap loop (`SparcStateMachine`) drives the core
    directly, with zero modeled latency. Every instruction "completes"
    the moment it starts. There are no timing knobs here at all. Its
    intended use is fast, ISA-level correctness checking.
- **The Sitar cycle-based timing model**  
    Lives in each configuration's own `sitar_model/` subfolder, e.g.
    `model/system_models/core_only/sitar_model/`. The same core is
    instead driven through [Sitar](https://sitar-sim.github.io/sitar/),
    with a configurable opcode latency plus separate interconnect and
    memory latencies you supply. Its intended use is performance
    modeling, either standalone (to see how a given latency configuration
    affects a program's runtime) or as the timed core component inside a
    larger Sitar-based SoC/many-core simulation. See [Model
    Configuration Settings](model_configuration_settings.md) for the
    latency knobs, and [Performance Modeling](performance_modeling.md)
    for how to observe their effect.

Because both models drive the same underlying code, a bug fix or new
instruction in the core is automatically reflected in both.

See [Model Components](model_components.md) for how the core, the
memory, and the other components (the MMU, the caches, the devices, the
system bus, and the APARA engine) fit together.

---

## Configurations

See [Model Configurations](model_configurations.md) for a block diagram
of each one.

- **`core_only`**  
    The core plus main memory, no MMU, devices, or caches.
- **`core_mmu`**  
    Adds a Memory Management Unit (MMU), the [SPARC Reference
    MMU](sparcv8_Architecture_reference_Manual.pdf#page=236) described in
    Appendix H of the manual.
- **`core_mmu_devices`**  
    Adds a timer, an interrupt controller, a serial device and a
    scratch-pad.
- **`core_l1cache_mmu_devices`**  
    Adds split instruction and data L1 caches.

A further configuration, **`multicore`**, has several
`core_l1cache_mmu_devices` cores (4 by default) that share one main
memory and one set of devices over a shared bus. See [The Multicore
System](multicore/index.md) section.

Two further configurations model the **APARA engine**, a vector
compute engine designed to work alongside a SPARC processor as an
accelerator. See [The APARA Accelerator](apara/index.md) section for
both.

- **`apara`**  
    One APARA engine on its own, with no SPARC core, for writing and
    running engine programs.
- **`sparc_apara`**  
    `core_l1cache_mmu_devices` plus one APARA engine, which the SPARC
    program loads, starts, and exchanges data with.

---

## Organization

In the [source repository](https://github.com/sitar-sim/SparcV8_core),
top-level folders are organized as follows.

- **`model/`**  
    The core itself (`cpp_common_code/`), the reusable Sitar procedures
    (`sitar_component_models/`), and one folder per configuration
    (`system_models/`, e.g. `system_models/core_only/`), each with the
    two testbenches that drive it (`cpp_model/`, `sitar_model/`). See
    [Model Components](model_components.md).
- **`validation/`**  
    The functional validation suites, grouped by the system they test:
    the assembly, C and component tests of one SPARC core
    (`validation/sparc_core/`), the programs for several cores
    (`validation/multicore/`), the tests of the SPARC using the APARA
    engine (`validation/sparc_apara/`), and the APARA engine's own suites
    (`validation/apara/`). Each suite runs on the configurations that
    have its components. See [Validation Suite](validation_suite.md).
- **`compiler/`**  
    The bundled `sparc-elf` cross-toolchain and the scripts that drive it,
    and the APARA engine's assembler, disassembler and C compiler (`compiler/apara/`).
    See [Cross Compiler](cross_compiler.md).
- **`performance_evaluation/`**  
    Models and programs for measuring performance, both of the simulator
    itself and of the simulated systems. They are built from the
    configurations but are not configurations themselves. Today the
    folder holds a demonstration of parallel simulation's speedup. See [Parallel
    Simulation](parallel_simulation.md#a-larger-model).
- **`log_viewer/`**  
    The trace visualizer tool. See [The log viewer](logging.md#the-log-viewer).
- **`debug/`**  
    GDB support files for runtime inspection of a running model. See
    [Examining Core State at Runtime Using GDB](examining_core_state_with_gdb.md).
- **`docs/`**  
    This documentation site's source and generator.

To get started, see [Installation](installation.md) and
[Getting Started](getting_started.md).
