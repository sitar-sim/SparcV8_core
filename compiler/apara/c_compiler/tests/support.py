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
from checkers import allocation_check, bundle_check, interpreter  # noqa: E402


def compile_checked(src, name='test.c', runs=None, limit=200000, **kw):
    """Compiles C text, and puts the result through both checkers. Any
    program that a test compiles should come through here."""
    stages = allocation_check.Stages()
    r = apcc.compile_source(src, name, trace=stages, **kw)
    r.checked = allocation_check.check(stages, r)
    r.checked.update(bundle_check.check(stages.program, r, runs, limit))
    return r


def compile_ok(src, **kw):
    """Compiles C text that must compile."""
    return compile_checked(src, **kw)


def bundles_of(r):
    """The assembled bundles, as lists of instruction mnemonics."""
    out = []
    for b in mcode.assemble(r.mcode)[0]:
        if not b.pad:
            out.append([i.op for i in b.instructions if i.op != 'NULL'])
    return out


def run(r, entry='main', limit=200000, **registers):
    """Runs a compiled program in the interpreter. registers: r1=5, ...
    Returns (ERROR, {global: its value, or the list of its values})."""
    regs = {int(n[1:]): v for n, v in registers.items()}
    if r.uses_stack:
        regs.setdefault(31, r.stack_tops[0])
    m = interpreter.Machine(mcode.assemble(r.mcode)[0], bundle_check.memory_of(r))
    error = m.run(entry, regs, None, limit)
    out = {}
    for name, (off, ct, dims) in r.globals.items():
        n = 1
        for d in dims:
            n *= d
        vs = []
        for k in range(n):
            bits = int.from_bytes(m.memory[off + k * ct.size:off + (k + 1) * ct.size], 'big')
            vs.append(interpreter.to_float(bits, ct.bits) if ct.is_float else
                      interpreter.signed(bits, ct.bits) if ct.signed else bits)
        out[name] = vs if dims else vs[0]
    return error, out


class CompilerTest(unittest.TestCase):
    def results(self, src, _entry='main', _kw=None, _registers=None, **expected):
        """src, compiled with -O0 and -O1 (and through the checkers), must
        halt normally and leave these values in its globals."""
        for level in (0, 1):
            r = compile_ok(src, optimize=level, **(_kw or {}))
            error, got = run(r, _entry, **(_registers or {}))
            self.assertEqual(error, interpreter.HALTED, '-O%d: ERROR 0x%x' % (level, error))
            for name, want in expected.items():
                self.assertEqual(got[name], want, '-O%d: %s' % (level, name))
        return r

    def check(self, src, message, **kw):
        """src must be refused, with `message` in the error."""
        with self.assertRaises(apcc.CompileError) as e:
            apcc.compile_source(src, 'test.c', **kw)
        self.assertIn(message, e.exception.args[0])
