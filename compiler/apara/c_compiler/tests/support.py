"""What the compiler's tests share: the paths, and helpers to compile a
program and look at the result."""
import os
import sys
import unittest

TESTS = os.path.dirname(os.path.abspath(__file__))
C_COMPILER = os.path.dirname(TESTS)
REPO = os.path.abspath(os.path.join(C_COMPILER, '..', '..', '..'))
for _p in (C_COMPILER, os.path.dirname(C_COMPILER), TESTS):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import apcc  # noqa: E402
import mcode  # noqa: E402


def compile_ok(src, **kw):
    """Compiles C text that must compile, to mcode that must assemble."""
    r = apcc.compile_source(src, 'test.c', **kw)
    mcode.assemble(r.mcode)
    return r


def bundles_of(r):
    """The assembled bundles, as lists of instruction mnemonics."""
    out = []
    for b in mcode.assemble(r.mcode)[0]:
        if not b.pad:
            out.append([i.op for i in b.instructions if i.op != 'NULL'])
    return out


class CompilerTest(unittest.TestCase):
    def check(self, src, message, **kw):
        """src must be refused, with `message` in the error."""
        with self.assertRaises(apcc.CompileError) as e:
            apcc.compile_source(src, 'test.c', **kw)
        self.assertIn(message, e.exception.args[0])
