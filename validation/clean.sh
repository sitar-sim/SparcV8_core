#!/bin/bash
# clean.sh [root_folder]
#
# Removes generated temp files under root_folder (default: this script's
# own directory, i.e. validation/) that build_hex.py and run_tests.py produce
# as byproducts. These are assembler and linker intermediates (.o, .elf), the
# normalized expected-results files (.expected) and any stray Python bytecode
# cache.
#
# It does not remove the .hex files. They are committed (see
# validation/README.md), so that the suite runs without a cross-compiler. It
# also leaves the compiler-generated .s and .objdump files of the C tests
# (see compiler/compile_c.sh). Both are readable and committed on purpose, so
# that the generated code can be read without the toolchain.
#
# One .expected file is kept: sparc_core/test_simple_ADD/test_simple_ADD.expected.
# Getting Started and every run_simple_test.sh use it directly, so it is
# committed (see validation/.gitignore).

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${1:-$SCRIPT_DIR}"

find "$ROOT" -type f \( -name '*.o' -o -name '*.elf' -o -name '*.expected' \) \
	! -path '*/sparc_core/test_simple_ADD/test_simple_ADD.expected' -print -delete
find "$ROOT" -type d -name '__pycache__' -print -exec rm -rf {} +

echo "Cleaned generated temp files under $ROOT (.hex, .s, .c, .vprj, .objdump and the test_simple_ADD .expected left untouched)."
