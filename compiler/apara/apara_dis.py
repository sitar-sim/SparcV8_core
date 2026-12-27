#!/usr/bin/env python3
"""apara_dis.py: the APARA engine disassembler.

    apara_dis.py prog.obj [-o prog.dis.mcode]

Reads an object file ("<word index>: <word>" lines) and writes it as
mcode source (default: standard output). A bundle starts at each word
with bit 31 set, and branch and call targets get labels L_<address>. The
output of the assembler comes back as mcode that assembles to the same
object file. Other object files may hold words with no mcode form (shown
as $null, with a comment), or bundles the assembler would arrange in
another way. The tool checks this, and prints a warning if its output does
not assemble back to the object file.
"""

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mcode


def main():
    ap = argparse.ArgumentParser(description='Disassemble an APARA object file.')
    ap.add_argument('object')
    ap.add_argument('-o', '--output')
    a = ap.parse_args()
    try:
        words = mcode.read_object(mcode.read_source(a.object))
    except OSError as e:
        sys.exit('error: %s' % e)
    except mcode.AsmError as e:
        sys.exit('%s:%d: error: %s' % (a.object, e.line, e.message))
    text = mcode.disassemble(words)
    problem = mcode.disassembly_problem(words, text)
    if problem:
        sys.stderr.write('%s: warning: the output does not assemble back to this object file: %s\n'
                         % (a.object, problem))
    if a.output:
        try:
            with open(a.output, 'w') as f:
                f.write(text)
        except OSError as e:
            sys.exit('error: %s' % e)
    else:
        sys.stdout.write(text)
    return 0


if __name__ == '__main__':
    sys.exit(main())
