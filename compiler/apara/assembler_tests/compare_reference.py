#!/usr/bin/env python3
"""compare_reference.py: random programs through our assembler and the APARA
reference assembler. The object files must be the same, word for word.

    compare_reference.py <folder of mcode_align and mcode_assemble>
                         [--seconds 30] [--seed 1] [--write]

--write renews the programs and object files in reference_words/, which
test_encoding.py checks without needing the reference.
"""
import argparse
import os
import random
import subprocess
import sys
import tempfile
import time

import generator
from support import HERE, mcode


def reference(folder, source, align):
    """The reference's object file, as [(index, word)]. mcode_align's output
    of a $cmov cannot be read back, so programs with one skip that step, and
    have one instruction per bundle."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, 'p.mcode')
        for tool in (['mcode_align'] if align else []) + ['mcode_assemble']:
            with open(path, 'w') as f:
                f.write(source)
            r = subprocess.run([os.path.join(folder, tool), path], stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                               universal_newlines=True, timeout=60)
            if r.returncode or 'Error' in r.stderr or 'Exception' in r.stderr:
                raise RuntimeError('%s rejects the program' % tool)
            source = r.stdout
    return mcode.read_object(source)


def random_program(seed, bundles=None):
    """(source, whether the reference needs mcode_align for it)"""
    rnd = random.Random(seed)
    n = bundles or rnd.randint(1, 60)
    if seed % 4 == 0:
        return generator.program(rnd, n, ['cmov', 'cmov', 'set', 'slice'], 1), False
    return generator.program(rnd, n), True


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('reference')
    ap.add_argument('--seconds', type=float, default=30)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--write', action='store_true')
    a = ap.parse_args()
    if a.write:
        for seed in range(1, 9):
            source, align = random_program(seed, 25)
            base = os.path.join(HERE, 'reference_words', 'random_%d' % seed)
            with open(base + '.mcode', 'w') as f:
                f.write(source)
            with open(base + '.obj', 'w') as f:
                f.write(mcode.format_object(reference(a.reference, source, align)))
        return 0
    end, seed, programs, count, different = time.time() + a.seconds, a.seed, 0, 0, 0
    while time.time() < end:
        source, align = random_program(seed)
        ours = mcode.object_words(mcode.assemble(source)[0])
        if ours != reference(a.reference, source, align):
            different += 1
            print('seed %d: the object files differ' % seed)
        programs, count, seed = programs + 1, count + len(ours), seed + 1
    print('%d programs, %d words, %d different' % (programs, count, different))
    return 1 if different else 0


if __name__ == '__main__':
    sys.exit(main())
