# Writing and Running C Programs

Hand-assembling an algorithm like a sort or an FFT one instruction at a
time, the way `validation/sparc_core/asm/`'s tests do, is tedious once the program
is more than a handful of instructions long (see
[Validation Suite](validation_suite.md)). `validation/sparc_core/c/` takes the
other approach. A test is written as ordinary, freestanding C, compiled
with the bundled cross-toolchain, and run the same way. This page
covers writing one, building and running it, and checking its result.

---

## No standard library, by design

This model has **no operating system**. There is nothing for a C
standard library to call into. `printf` has no console to write to.
`malloc` has no OS to request pages from. C programs for this model must
be **freestanding**, with no `#include <stdio.h>` and no libc at all.
They have the C language itself, plus whatever routines the program
implements by hand against the flat memory space that `MemCore`
provides.

In the configurations with devices (`core_mmu_devices` and up), the
[Serial Device](peripheral_devices_serial_device.md) is the console. A
program writes characters to it, and the simulator prints them. See
[Using the peripheral devices](#using-the-peripheral-devices) below.

---

## Structuring a test program

A test is an ordinary, freestanding C `main()`. Every test in
`validation/sparc_core/c/` has the same self-validating shape. It computes
something, compares it against a golden value computed once on the host
and written into the source, and reports pass (1) or fail (0) in
`%o0`. The following is a real one in full,
`validation/sparc_core/c/array_sum/array_sum.c`, which sums a small array:

```c
--8<-- "docs/source/examples/array_sum/array_sum.c"
```

With the startup files `crt0.s`, `crt0_interrupts.s` and
`crt0_multicore.s`, `main()` must never return, since there is nothing to
return into. (An OpenMP program is the exception. Its `main()` returns,
and the OpenMP runtime ends the run, see [OpenMP
Programs](multicore/openmp.md#how-a-program-runs).) A test ends with the
same mechanism that `validation/sparc_core/asm/` tests use, described in full in
[Writing and Running Assembly Programs](writing_and_running_assembly_programs.md#the-pass-fail-convention):
a single line of inline assembly, `__asm__ volatile ("ta 0")`, at the end
of `main()`.

Unlike an assembly test, a C test has none of the surrounding setup
written by hand. `compiler/crt0.s` is linked ahead of the compiled `.c`
file, with the entry point set to `crt0.s`'s own `_start`, and does the
following:

- enables traps and installs the same 256-entry trap table every
  `validation/sparc_core/asm/` test installs,
- sets up a working stack (needed for any C function using a local
  variable, which `%sp` starting at `0` does not provide on its own),
- initializes `%g1` as the pass/fail sentinel,
- then calls the program's `main()`.

It leaves the FPU off (the PSR's EF bit clear), so a program that
computes with `float` or `double` sets EF itself first, or its first
floating-point instruction traps. `validation/sparc_apara/apara_common.h`
has a small `enable_fpu()` that does this.

Once linked, this is `array_sum`'s actual entry point, before `main`
runs:

```
--8<-- "docs/source/examples/array_sum/array_sum.objdump:start-disasm"
```

It matches the four steps above. The `mov 0xe0,%l0` and `wr
%l0,%psr` pair enables traps (see
[Writing and Running Assembly Programs](writing_and_running_assembly_programs.md)
for the `0xE0` encoding). The `sethi` and `wr ...,%tbr` pair points
`TBR` at the trap table linked in right after it (`HW_trap_0x00`
onward, the annotation on that line). The `sethi` and `or ...,%sp` pair
sets up the stack, `mov 0xbad,%g1` is the sentinel, and the final
`call main`, with its delay-slot `nop`, hands control to the program.
`crt0.s` itself explains each step in full.

A C test's `ta 0` therefore halts exactly as an assembly test's does,
and an unexpected trap during the test is caught in the same way.

Checking the result is then a single line. Its `.vprj` only ever has to
check that `%o0` is `1`:

```
--8<-- "validation/sparc_core/c/array_sum/array_sum.vprj"
```

!!! note "The alternative: checking memory directly"
    Writing a raw computed value to a global and checking it directly
    via a `.vprj` `MEM` line (the address found in the `.objdump`'s
    symbol table, or `readelf -s array_sum.elf` directly) still works.
    It is the same
    [`REG`/`MEM` format](validation_suite.md#the-vprj-expected-results-format)
    that `validation/sparc_core/asm/` uses. The golden value is then kept in two
    places, the `.vprj` and the source, rather than one. Doing the
    comparison in C and reporting a single pass/fail flag avoids that,
    and makes each test a small benchmark that checks itself. The rest
    of `validation/sparc_core/c/` has more worked examples.

---

## Building and running it

A minimal, freestanding C compiler (GCC 4.4.3) is bundled alongside the
existing `sparc-elf` assembler, linker, `readelf`, and `objdump`,
installed together by [Installation](installation.md) step 4. See
[Cross Compiler](cross_compiler.md) for what is bundled and why, and
for building a more modern cross-toolchain instead.

```sh
compiler/compile_c.sh your_program.c
```

This produces `your_program.hex`, the same kind of memory image
`compiler/assemble.sh` produces for assembly tests, loadable the same
way. It also produces `your_program.objdump`, a readable disassembly of
the linked program, followed by the full symbol table with the
addresses of its functions and global variables. The disassembly shows
what the compiler actually generated. See
[Examining Core State at Runtime Using GDB](examining_core_state_with_gdb.md#finding-addresses).

It runs on the model in the same way as an assembly test (see
[Running a test program](writing_and_running_assembly_programs.md#running-a-test-program)):

```sh
model/system_models/core_only/cpp_model/executable/sparc_sim_cpp_core_only your_program.hex
```

---

## Using the peripheral devices

`compiler/include/` holds header-only routines for the devices.
`compile_c.sh` puts that folder on the include path.

| Header | Provides |
|---|---|
| `device_addresses.h` | Every device register address (`ADDR_TIMER_CONTROL_REGISTER`, ...) and interrupt level (`TIMER_IRL`, ...). |
| `ajit_access_routines.h` | Physical (MMU-bypass) loads and stores, `ajit_get_core_and_thread_id()`, and the Timer and Serial routines, e.g. `__ajit_serial_putchar_via_bypass__()`, `__ajit_serial_getchar_via_bypass__()`, `__ajit_write_timer_control_register_via_bypass__()`. |
| `ajit_mt_irc.h` | Interrupt Controller routines (`enableInterruptController()`, `writeInterruptControlRegister()`, ...) and interrupt dispatch (`ajit_set_interrupt_handler()`). |
| `ajit_ipi.h` | Inter-processor interrupts (`__ajit_set_ipi_interrupt__()`, ...). |
| `apara_access_routines.h` | The APARA engine, in `sparc_apara`: loading its program, starting its threads, its DMA unit (`apara_load_program()`, `apara_start_thread()`, ...). See [Programming the System](apara/system_programming.md#the-routines). |
| `stdint.h` | `uint32_t` and friends, which the bundled compiler does not provide on its own. |

Printing a message:

```c
#include "ajit_access_routines.h"

int main(void)
{
    char message[] = "Hello from SPARC\n";
    __ajit_serial_configure_via_bypass__(1, 0, 0);   //enable the transmitter
    __ajit_serial_puts_via_bypass__(message, sizeof(message) - 1);
    __asm__ volatile ("ta 0");
    while (1) {}
}
```

### Taking interrupts

The default startup code, `crt0.s`, halts on every trap other than the
final `ta 0`. A program that takes interrupts links
`compiler/crt0_interrupts.s` instead, which also handles register
window overflow and underflow, and sends every interrupt to
`ajit_generic_interrupt_handler()` (in `ajit_mt_irc.h`). That function
disables the thread's Interrupt Controller slot, calls the handler
registered for the interrupt's level, and enables the slot again (the
sequence on the [Interrupt
Controller](peripheral_devices_interrupt_controller.md#handling-an-interrupt)
page). The handler itself only has to clear its source:

```c
#include "ajit_access_routines.h"
#include "ajit_mt_irc.h"

volatile int ticks = 0;

void timer_handler(void)
{
    ticks++;
    __ajit_write_timer_control_register_via_bypass__(0);   //clear the source
}

int main(void)
{
    ajit_initialize_interrupt_handlers_to_null();
    ajit_set_interrupt_handler(TIMER_IRL, timer_handler);
    writeInterruptControlRegister(0, 0, (1 << TIMER_IRL) | 1);   //slot 0: enable, timer level
    __ajit_write_timer_control_register_via_bypass__((1000 << 1) | 1);
    while (ticks == 0) {}
    __asm__ volatile ("ta 0");
    while (1) {}
}
```

The interrupt startup code is selected with a `STARTUP` line in the
test's `.vprj` (see below), or with `CRT0=crt0_interrupts.s compile_c.sh ...`
on the command line. Handlers run with traps enabled but every
maskable interrupt masked, so they do not nest.

---

## Programs for several cores

On the `multicore` configuration every core runs the same program, from
its own stack, after the startup file `crt0_multicore.s` has prepared
it. See [Programming the Multicore System](multicore/programming.md), and
[OpenMP Programs](multicore/openmp.md) for programs that use OpenMP's pragmas.

---

## Adding it to the validation suite

C tests use the same two-phase pipeline as `validation/sparc_core/asm/` (see
[Validation Suite](validation_suite.md#the-validation-script)).
`build_hex.py` picks `compiler/assemble.sh` or `compiler/compile_c.sh`
automatically, based on whether a test's `SOURCES` line names a `.s` or
a `.c` file. See
[Validation Suite: Adding a C test](validation_suite.md#adding-a-c-test)
for the exact steps.
