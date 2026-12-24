#!/bin/bash
# compile_c.sh <input.c> [output_prefix]
#
# Compiles, links, and hex-dumps a standalone, freestanding SPARC V8 C test
# program, producing a memory-image hex-dump file (<output_prefix>.hex)
# directly loadable via MemCore::initializeMemory() -- same format, same
# linker script (sparc.ld), same hex-dump step as assemble.sh uses for
# assembly test programs, so both kinds of test produce an identical kind
# of memory image.
#
# Links crt0.s ahead of the test's own object. crt0.s sets up the stack,
# enables traps, and installs the same 256-entry trap table every
# validation/sparc_core/asm/ test has, then calls the test's main() (see crt0.s for
# why all of this is needed). The linker's entry point is overridden to
# crt0.s's _start (sparc.ld's own ENTRY(main) is for assembly tests, which
# are their own entry point with no separate startup code).
#
# Also produces <output_prefix>.objdump, a readable disassembly of the
# linked program, useful for seeing what the compiler actually generated
# (unlike a hand-written .s file, this isn't something the test's author
# wrote directly), followed by the full symbol table (function AND global
# variable addresses -- disassembly alone only annotates symbols incidentally,
# as branch/call targets, and never shows data symbols at all). Useful for
# gdb-based debugging (see docs/source/examining_core_state_with_gdb.md):
# finding a symbol's simulated address without needing the toolchain
# installed to run readelf/objdump directly against the (gitignored) .elf.
#
# Environment variable CRT0, if set, names a different startup file to
# link instead of crt0.s (e.g. crt0_interrupts.s, for a program that
# takes interrupts). A bare file name is looked up in this folder.
# validation/build_hex.py sets it from a test's STARTUP line.
#
# Environment variable COMPILE_OPTIONS, if set, adds options for compiling
# the program (e.g. -fopenmp). validation/build_hex.py sets it from a test's
# COMPILE_OPTIONS line.
#
# compiler/include/ is on the include path, for the bare-metal headers
# there (Ref compiler/include/, e.g. ajit_access_routines.h), and so is
# compiler/sparc_common_routines/, the routines for multicore programs.
#
# Also compiles and links in freestanding_stubs.c (memcpy() -- see that
# file for why a -nostdlib build needs it at all) alongside crt0.o.
#
# Requires the sparc-elf toolchain on PATH -- run
#     source compiler/toolchain_env.sh
# first (after compiler/install_toolchain.sh, if not done already).
#
# The compile step is deliberately split in two: gcc compiles down to
# assembly text only (-S), and never invokes an assembler or linker of its
# own. The bundled sparc-elf-gcc's own internal calls to `as`/`ld` resolve
# to the host's native assembler/linker instead of the sparc-elf ones, so
# assembling and linking are always done here as separate, explicit steps
# with sparc-elf-as/sparc-elf-ld, the same tools assemble.sh uses.
#
# This split-step approach, and the overall compile/link/hex-dump/objdump
# sequence, follows the AJIT processor project's own compileToSparc.py
# script (see AUTHORS and validation/README.md).

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ $# -lt 1 ]; then
	echo "Usage: $0 <input.c> [output_prefix]"
	exit 1
fi

INPUT="$1"
PREFIX="${2:-${INPUT%.c}}"

# Built once, shared by every test (not per-test alongside $PREFIX): it's
# a fixed build byproduct, identical every time, not something worth
# recompiling -- let alone committing -- once per test.
STUBS_OBJ="$SCRIPT_DIR/freestanding_stubs.o"
if [ ! -f "$STUBS_OBJ" ]; then
	sparc-elf-gcc -S -O0 -Wall -mcpu=v8 -ffreestanding -nostdlib "$SCRIPT_DIR/freestanding_stubs.c" -o "$SCRIPT_DIR/freestanding_stubs.s"
	sparc-elf-as -Av8 -am "$SCRIPT_DIR/freestanding_stubs.s" -o "$STUBS_OBJ"
fi

CRT0_SOURCE="${CRT0:-crt0.s}"
case "$CRT0_SOURCE" in
	*/*) ;;
	*) CRT0_SOURCE="$SCRIPT_DIR/$CRT0_SOURCE" ;;
esac
INCLUDE_DIR="$SCRIPT_DIR/include"
sparc-elf-as -Av8 -am "$CRT0_SOURCE" -o "$PREFIX.crt0.o"
sparc-elf-gcc -S -O0 -Wall -mcpu=v8 -ffreestanding -nostdlib $COMPILE_OPTIONS -I"$INCLUDE_DIR" -I"$SCRIPT_DIR/sparc_common_routines" "$INPUT" -o "$PREFIX.s"
sparc-elf-as -Av8 -am "$PREFIX.s" -o "$PREFIX.o"
sparc-elf-ld -T "$SCRIPT_DIR/sparc.ld" -e _start "$PREFIX.crt0.o" "$PREFIX.o" "$STUBS_OBJ" -o "$PREFIX.elf"
sparc-elf-readelf --hex-dump=.text --hex-dump=.rodata --hex-dump=.data --hex-dump=.tdata "$PREFIX.elf" \
	| python3 "$SCRIPT_DIR/hexdump_to_memimage.py" > "$PREFIX.hex"
sparc-elf-objdump -d "$PREFIX.elf" > "$PREFIX.objdump"
echo "" >> "$PREFIX.objdump"
echo "Symbol table:" >> "$PREFIX.objdump"
echo "" >> "$PREFIX.objdump"
sparc-elf-readelf -s "$PREFIX.elf" >> "$PREFIX.objdump"

echo "Built $PREFIX.hex"
