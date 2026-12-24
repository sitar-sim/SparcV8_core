#!/bin/bash
# Runs this configuration's default build (no --logging/--debug) against
# the bundled test_simple_ADD example (validation/sparc_core/test_simple_ADD/, the
# canonical copy, not a local one), on core 0 only (--run-cores 1), since
# it is a single-core program. Build first with ./build.sh.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
TEST_DIR="$DIR/../../../../validation/sparc_core/test_simple_ADD"
EXE="$DIR/executable/sparc_sim_sitar_multicore"
if [ ! -x "$EXE" ]; then
	echo "error: $EXE not found -- run ./build.sh first"
	exit 1
fi
"$EXE" "$TEST_DIR/test_simple_ADD.hex" "$TEST_DIR/test_simple_ADD.expected" --run-cores 1 --stats
