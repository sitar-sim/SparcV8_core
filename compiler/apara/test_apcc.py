#!/usr/bin/env python3
"""Unit tests of apcc.py, the APARA C compiler: run "python3 test_apcc.py".

Programs that compile are also assembled (the compiler's output must be
valid mcode); their behavior is tested by validation/apara/c_programs/.
The error cases are the language's documented limits.
"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apcc
import mcode


def compile_ok(src, **kw):
    r = apcc.compile_source(src, 'test.c', **kw)
    mcode.assemble(r.mcode)  # must assemble
    return r


class Compiles(unittest.TestCase):
    def test_layout(self):
        r = compile_ok('int8_t a[3]; int64_t b; int32_t c[2][2] = {{1, 2}, {3, 4}}; '
                       'int16_t d[4] __at(0x400); void main(void) {}')
        # each global 8-byte aligned, in order; __at places one
        self.assertEqual(r.symbols, {'a': 0, 'b': 8, 'c': 16, 'd': 0x400})
        # 2x2 int32 = 16 bytes, big-endian, row by row
        self.assertIn('2: 0x0000000100000002', r.data_lines)
        self.assertIn('3: 0x0000000300000004', r.data_lines)

    def test_hex_literals_keep_f_digits(self):
        r = compile_ok('int64_t x; void main(void) { x = 0x7fffffff; }')
        self.assertIn('_h7fff', r.mcode)
        self.assertIn('_hffff', r.mcode)

    def test_dmem_base(self):
        # in a system, DMEM is a window: addresses include its base, the symbols stay offsets
        r = compile_ok('int64_t x; void main(void) { x = 1; }', dmem_base=0x01000000)
        self.assertEqual(r.symbols, {'x': 0})
        self.assertIn('_h100', r.mcode)

    def test_O0_one_instruction_per_bundle(self):
        src = 'int64_t r; void main(void) { int64_t a = 1; int64_t b = 2; r = a + b; }'
        b0 = mcode.assemble(compile_ok(src, optimize=0).mcode)[0]
        b1 = mcode.assemble(compile_ok(src, optimize=1).mcode)[0]
        self.assertTrue(all(sum(i.op != 'NULL' for i in b.instructions) <= 1 for b in b0))
        self.assertLess(len(b1), len(b0))

    def test_nested_calls_are_hoisted(self):
        compile_ok('int64_t f(int64_t x) { return x + 1; } int64_t r; '
                   'void main(void) { r = f(1) + f(2) * 10; }')

    def test_entry_parameters_in_r1(self):
        r = compile_ok('int64_t out[4]; __entry void work(int64_t t, int64_t v) { out[t] = v; }')
        self.assertIn('$r1', r.mcode)
        self.assertIn('$r2', r.mcode)


class Registers(unittest.TestCase):
    """A1: register allocation, the stack, calls and recursion."""

    def test_no_stack_when_registers_suffice(self):
        r = compile_ok('int64_t f(int64_t x) { return x * 2; } int64_t out; '
                       'void main(void) { int64_t a = 3; int64_t b = f(a); out = a + b; }')
        self.assertFalse(r.uses_stack)
        self.assertNotIn('$r31', r.mcode)

    def test_registers_shared_by_disjoint_lives(self):
        # 40 variables, never more than two alive at once: no spills
        body = ' '.join('{ int64_t v%d = %d; out += v%d; }' % (i, i, i) for i in range(40))
        r = compile_ok('int64_t out; void main(void) { %s }' % body)
        self.assertFalse(r.uses_stack)

    def test_spills_when_values_outnumber_registers(self):
        decls = ' '.join('int64_t v%d = out[%d];' % (i, i) for i in range(40))
        uses = ' '.join('out[%d] = v%d + v%d;' % (i, i, 39 - i) for i in range(40))
        r = compile_ok('int64_t out[40]; void main(void) { %s %s }' % (decls, uses))
        self.assertTrue(r.uses_stack)
        self.assertGreater(r.functions['main'].spills, 0)

    def test_recursion_saves_live_values(self):
        r = compile_ok('int64_t fact(int64_t n) { if (n <= 1) return 1; return n * fact(n - 1); } '
                       'int64_t out; void main(void) { out = fact(10); }')
        f = r.functions['fact']
        self.assertTrue(f.recursive)
        self.assertEqual(f.saves, 1)   # n, across the recursive call
        self.assertIn('$r31', r.mcode)

    def test_mutual_recursion_and_prototypes(self):
        r = compile_ok('int64_t odd(int64_t n); int64_t even(int64_t n) { return n == 0 ? 1 : odd(n - 1); } '
                       'int64_t odd(int64_t n) { return n == 0 ? 0 : even(n - 1); } '
                       'int64_t out; void main(void) { out = even(10); }')
        self.assertTrue(r.functions['even'].recursive and r.functions['odd'].recursive)

    def test_values_avoid_the_callees_registers(self):
        # a is live across the call: it gets a register g does not write, and is not saved
        r = compile_ok('int64_t g(int64_t x) { return x + 1; } int64_t out; '
                       'void main(void) { int64_t a = out; out = g(a) + a; }')
        self.assertEqual(r.functions['main'].saves, 0)
        self.assertFalse(r.uses_stack)

    def test_calls_anywhere_in_expressions(self):
        compile_ok('int64_t f(int64_t x) { return x; } int64_t r; '
                   'void main(void) { r = 1 && (f(1) + 2); while (f(r) < 3 || f(2) > 5) r++; r = r ? f(4) : f(5); }')

    def test_local_arrays(self):
        r = compile_ok('int64_t out; int64_t f(int64_t k) { int32_t t[8]; for (int64_t i = 0; i < 8; i++) '
                       't[i] = i * k; return t[3] + t[7]; } void main(void) { out = f(2); }')
        self.assertTrue(r.uses_stack)
        self.assertEqual(r.functions['f'].frame, 32)

    def test_block_scope(self):
        compile_ok('int64_t out; void main(void) { { int64_t i = 1; out = i; } { int64_t i = 2; out += i; } '
                   'for (int64_t i = 0; i < 2; i++) out++; for (int64_t i = 0; i < 2; i++) out++; }')

    def test_entry_takes_thread_0_stack_when_r31_is_zero(self):
        r = compile_ok('int64_t fact(int64_t n) { return n <= 1 ? 1 : n * fact(n - 1); } int64_t out; '
                       'void main(void) { out = fact(5); }', dmem_base=0x01000000)
        self.assertIn('? ($i64) $r31 != $goto', r.mcode)
        self.assertIn('$set $r31 2 _h101', r.mcode)   # 0x01010000, DMEM's top in the window
        self.assertEqual(r.stack_tops[:2], [0x01010000, 0x0100F800])

    def test_stack_options(self):
        r = compile_ok('int64_t f(int64_t n) { int64_t a[2]; a[0] = n; return a[0]; } int64_t out; '
                       'void main(void) { out = f(1); }', stack_size=1024, stack_threads=2)
        self.assertEqual(r.stack_tops, [0x10000, 0xFC00])


class Errors(unittest.TestCase):
    def check(self, src, message, **kw):
        with self.assertRaises(apcc.CompileError) as e:
            apcc.compile_source(src, 'test.c', **kw)
        self.assertIn(message, e.exception.args[0])

    def test_undefined(self):
        self.check('void main(void) { x = 1; }', 'x is not defined')

    def test_no_entry(self):
        self.check('void f(void) {}', 'no entry function')

    def test_overlap(self):
        self.check('int64_t a[4]; int64_t b __at(0x8); void main(void) {}', 'overlaps')

    def test_call_chain_deeper_than_the_ras(self):
        funcs = ' '.join('int64_t f%d(int64_t x) { return f%d(x) + 1; }' % (i, i + 1) for i in range(65))
        self.check('int64_t f65(int64_t x) { return x; } %s int64_t out; void main(void) { out = f0(1); }' % funcs,
                   'return-address stack holds 64')

    def test_declared_twice_in_a_block(self):
        self.check('void main(void) { int64_t a = 1; int64_t a = 2; }', 'declared twice in this block')

    def test_local_array_initializer(self):
        self.check('void main(void) { int64_t a[2] = {1, 2}; }', 'cannot have an initializer')

    def test_globals_overlap_the_stack(self):
        self.check('int64_t big[64] __at(0xF000); int64_t f(int64_t n) { int64_t a[2]; a[0] = n; return a[0]; } '
                   'void main(void) { big[0] = f(1); }', 'overlaps the stack region')

    def test_calling_an_entry(self):
        self.check('__entry void w(void) {} void g(void) { w(); }', 'cannot be called')

    def test_pointer_to_local(self):
        self.check('int64_t out; void main(void) { int64_t a = 1; out = &a; }', 'no pointers to locals')


if __name__ == '__main__':
    unittest.main()
