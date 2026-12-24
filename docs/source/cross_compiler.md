# Cross Compiler

Assembling or compiling a test program for this model needs a
cross-toolchain, a set of tools that run on the host but produce SPARC
V8 binaries. A prebuilt release ships with this repository, so that
none has to be built just to try the bundled examples.

A prebuilt, 32-bit x86 (i386) `sparc-elf` toolchain, bundled as a
release:

- **`sparc-elf-as`**, the assembler.
- **`sparc-elf-ld`**, the linker.
- **`sparc-elf-gcc`** (GCC 4.4.3), a minimal freestanding C compiler.
- **`objdump`**, **`readelf`**.

See [Installation](installation.md) step 4 to install it.

It exists for one narrow purpose: building this project's own
`validation/sparc_core/asm/` and `validation/sparc_core/c/` tests, with no setup beyond
installing the bundled release. Two scripts, `compiler/assemble.sh` and
`compiler/compile_c.sh`, drive it to build this project's own test
programs (see
[Writing and Running Assembly Programs](writing_and_running_assembly_programs.md)
and [Writing and Running C Programs](writing_and_running_c_programs.md)).
`compiler/README.md` lists exactly what is bundled, and why.

---

## Building a newer toolchain

For larger programs than this project's own tests, a modern,
maintained cross-compiler can be built with
[Buildroot](http://buildroot.uclibc.org/download.html):

```sh
# download and extract Buildroot, then:
make qemu_sparc_ss10_defconfig && make menuconfig
# Under "Toolchain", "Build cross gdb for the host" adds a cross gdb,
# for debugging a target SPARC binary running under, for example, QEMU.
# It is unrelated to this repository's own gdb support (see "Examining
# Core State at Runtime Using GDB"), which runs the host's own gdb on
# the simulator process, and needs no cross gdb.
make      # downloads and builds everything, takes a while
```

The resulting tools (`sparc-linux-gcc`, `sparc-linux-as`, ...) are in
`<buildroot>/output/host/usr/bin`, which then goes on the `PATH`.
`compiler/README.md` has the full note, with the original write-up it
is based on.

---

## APARA engine programs

Programs for the APARA engine are written in its own assembly language,
mcode, and assembled by this project's own tools in `compiler/apara/`
(plain Python 3, nothing to install). A SPARC program that drives the
engine carries the engine's program inside it, as a C array the same
tools generate. See [APARA Assembly Language and
Tools](apara/assembly_and_tools.md) and [Programming the
System](apara/system_programming.md#the-routines).
