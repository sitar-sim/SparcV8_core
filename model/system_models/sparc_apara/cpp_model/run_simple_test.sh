#!/bin/bash
# Runs this configuration's default build (no --logging/--debug) against
# the bundled test_simple_ADD example (validation/sparc_core/test_simple_ADD/, the
# canonical copy, not a local one). Build first with ./build.sh. Doesn't
# exercise the MMU itself (test_simple_ADD sets up no page tables and
# never enables the MMU), just confirms the MMU-in-the-loop, disabled,
# pass-through path works -- see validation/sparc_core/c/mmu/ for real translation
# coverage, validation/sparc_core/c/devices/ for the devices, validation/sparc_core/c/caches/
# for the caches, and validation/sparc_apara/ for the APARA engine.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
TEST_DIR="$DIR/../../../../validation/sparc_core/test_simple_ADD"
EXE="$DIR/executable/sparc_sim_cpp_sparc_apara"
if [ ! -x "$EXE" ]; then
	echo "error: $EXE not found -- run ./build.sh first"
	exit 1
fi
"$EXE" "$TEST_DIR/test_simple_ADD.hex" "$TEST_DIR/test_simple_ADD.expected" --stats
