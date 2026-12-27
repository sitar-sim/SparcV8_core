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


def bundles_of(r):
    """The assembled bundles, as lists of instruction mnemonics."""
    out = []
    for b in mcode.assemble(r.mcode)[0]:
        if not b.pad:
            out.append([i.op for i in b.instructions if i.op != 'NULL'])
    return out


class Directives(unittest.TestCase):
    """A2: the directives for parallel work, and the scheduler."""

    def test_bundle_puts_the_results_in_one_bundle(self):
        r = compile_ok('int64_t o[4]; void main(void) { int64_t a = o[0], b = o[1], c = o[2], d = o[3]; '
                       '__bundle { a = a + 1; b = b * 3; c = c - d; d = 0; } o[0] = a + b + c + d; }')
        self.assertTrue(any(b.count('ADD') + b.count('MUL') + b.count('SUB') >= 4 for b in bundles_of(r)))

    def test_bundle_accepts_a_shift_in_c_order(self):
        compile_ok('int64_t o; void main(void) { int64_t x0 = 1, x1 = 2, x2 = 3; '
                   '__bundle { x2 = x1; x1 = x0; x0 = 0; } o = x0 + x1 + x2; }')

    def test_unroll_copies_the_body(self):
        src = 'int32_t A[16]; void main(void) { __unroll(4) for (int64_t i = 0; i < 16; i++) A[i] = i; }'
        r = compile_ok(src)
        self.assertEqual(r.mcode.count('$st ($i32)'), 4)        # 16 = 4 * 4: no remainder loop
        r = compile_ok(src.replace('i < 16', 'i < 15'))
        self.assertEqual(r.mcode.count('$st ($i32)'), 5)        # and with 15, one more for the rest

    def test_wide_loads_use_consecutive_registers(self):
        r = compile_ok('int8_t A[32] __align(32); int64_t o; void main(void) { int64_t a, b, c, d; '
                       '__ld256(&A[0], a, b, c, d); o = __dot("vi8", a, b) + __dot("vi8", c, d); }')
        self.assertIn('$ld ($u256)', r.mcode)

    def test_stepping_loads(self):
        r = compile_ok('int8_t A[64]; int64_t o; void main(void) { int64_t off = 8; '
                       'int64_t x = __ld64_inc(&A[0], off, 2); __st64_inc(&A[0], off, -1, x); o = off; }')
        self.assertIn('++2]', r.mcode)
        self.assertIn('--1]', r.mcode)

    def test_bank_and_align(self):
        r = compile_ok('int8_t A[100]; int8_t B[64] __bank(1) __align(32); int8_t C[8] __align(64); '
                       'void main(void) {}')
        self.assertEqual(r.symbols, {'A': 0, 'B': 0x8000, 'C': 128})

    def test_scheduler_moves_independent_work_together(self):
        # two independent chains, written one after the other, end up interleaved
        r = compile_ok('int64_t o[2]; void main(void) { int64_t a = o[0]; a = a * 3; a = a + 1; '
                       'int64_t b = o[1]; b = b * 5; b = b + 2; o[0] = a; o[1] = b; }')
        self.assertTrue(any(b.count('LOAD') == 2 for b in bundles_of(r)))
        self.assertTrue(any(b.count('MUL') == 2 for b in bundles_of(r)))

    def test_large_constants_leave_the_loop(self):
        r = compile_ok('int64_t A[8] __bank(1); int64_t o; void main(void) { int64_t s = 0; '
                       'for (int64_t i = 0; i < 8; i++) s += A[i]; o = s; }')
        loop = r.mcode[r.mcode.index('_loop:'):r.mcode.index('_next:')]
        self.assertNotIn('$set', loop)

    def test_bundle_in_a_loop_with_a_hoisted_constant(self):
        # the address of B (in bank 1) is built before the loop, while the bundle is being compiled
        r = compile_ok('int64_t A[8]; int64_t B[8] __bank(1); void main(void) { int64_t a = 0, b = 0; '
                       'for (int64_t i = 0; i < 8; i++) { __bundle { a = a + A[i]; b = b + B[i]; } } A[0] = a + b; }')
        loop = r.mcode[r.mcode.index('_loop:'):r.mcode.index('_next:')]
        self.assertNotIn('$set', loop)
        self.assertTrue(any(b.count('ADD') >= 2 for b in bundles_of(r)))

    def test_report(self):
        r = compile_ok('int64_t A[8]; int64_t o; void main(void) { int64_t s = 0; '
                       '__unroll(2) for (int64_t i = 0; i < 8; i++) s += A[i]; o = s; }')
        self.assertIn('main (entry', r.report)
        self.assertIn('(unrolled by 2)', r.report)
        self.assertIn('bundles closed by', r.report)


class Constants(unittest.TestCase):
    """Constant expressions, computed with their C types."""

    def value(self, text):
        return apcc.const_eval(apcc.Parser(apcc.tokenize(text)).expr())

    def test_casts_wrap_and_round(self):
        self.assertEqual(self.value('(uint8_t) 300'), 44)
        self.assertEqual(self.value('(int8_t) 200'), -56)
        self.assertEqual(self.value('(uint8_t)(int8_t)(-7)'), 249)
        self.assertEqual(self.value('(double)(float) 0.1'), 0.10000000149011612)
        self.assertEqual(self.value('(int64_t) -2.9'), -2)

    def test_integer_arithmetic_is_exact(self):
        self.assertEqual(self.value('9007199254740993 / 1'), 9007199254740993)
        self.assertEqual((self.value('-7 / 2'), self.value('-7 % 2'), self.value('7 / -2')), (-3, -1, -3))
        self.assertEqual(self.value('0x7fffffffffffffff + 1'), -(1 << 63))   # 64 bits, wrapped
        self.assertEqual(self.value('(0 - 1UL) / 2'), (1 << 63) - 1)         # unsigned

    def test_undefined_values_are_not_folded(self):
        for text in ('1 / 0', '1 % 0', '1 << 64', '1 << -1', '1.0 / 0.0', 'x + 1'):
            self.assertIsNone(self.value(text), text)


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

    def test_bundle_reads_an_earlier_write(self):
        self.check('int64_t o; void main(void) { int64_t a = 1, b = 2; __bundle { a = b; b = a; } o = a + b; }',
                   'reads a, which the statement at line 1 writes')

    def test_bundle_writes_twice(self):
        self.check('int64_t o; void main(void) { int64_t a = 1; __bundle { a = 2; a = 3; } o = a; }', 'written twice')

    def test_bundle_memory(self):
        self.check('int64_t A[4]; int64_t o; void main(void) { int64_t a = 1; __bundle { A[1] = a; o = A[1]; } }',
                   'may write')

    def test_bundle_memory_through_an_index_in_memory(self):
        # A[B[i]] may be A[0]
        self.check('int64_t A[4]; int64_t B[4]; void main(void) { int64_t x, i = 1; '
                   '__bundle { A[B[i]] = i; x = A[0]; } A[1] = x; }', 'may write')

    def test_bundle_work_done_before_it(self):
        # the second statement's own store, or its call, would come before the first one's store
        self.check('int64_t A[4]; int64_t o; void main(void) { __bundle { A[0] = 1; o = (A[0] = 2); } }', 'may write')
        self.check('int64_t A[4]; int64_t f(void) { return A[0]; } void main(void) { int64_t x; '
                   '__bundle { A[0] = 1; x = f(); } A[1] = x; }', 'calls a function')

    def test_unroll_keeps_the_condition(self):
        # the copies share one test, so the body must not change what it reads
        loop = 'int64_t o[4]; int64_t g; int64_t f(void) { g = g - 1; return g; } ' \
               'void main(void) { int64_t n = 8; __unroll(2) for (int64_t i = 0; i < %s; i++) { %s } }'
        self.check(loop % ('n', 'n -= 3;'), 'must not change n')
        self.check(loop % ('n--', 'o[0]++;'), 'no side effects')
        self.check(loop % ('o[1]', 'o[i] = 1;'), 'must not change o')
        self.check(loop % ('g', 'o[0] += f();'), 'in memory')
        self.check(loop % ('n', '__asm__("+ %n ($i64) %n 1 ;");'), 'inline mcode')
        self.check('int64_t i; int64_t o; void main(void) { __unroll(2) for (i = 0; i < 8; i++) o++; }',
                   'must be a local variable')
        self.check(loop % ('8', '__asm__("+ %n ($i64) %n %i ;");'), 'cannot name i')

    def test_wide_loads_need_64_bit_variables(self):
        self.check('int32_t A[8]; void main(void) { int32_t a, b; __ld128(&A[0], a, b); }', 'a 64-bit variable')

    def test_void_has_no_value(self):
        self.check('int64_t o; void g(void) { o = 1; } void main(void) { o = g(); }', 'has no value')
        self.check('int64_t o; void g(void) { o = 1; } void main(void) { o ? g() : 1; }', 'only one side')
        compile_ok('int64_t o; void g(void) { o = 1; } void main(void) { o ? g() : g(); }')

    def test_float_constant_out_of_range(self):
        self.check('float x; void main(void) { x = 1e60f; }', 'too large for a float')

    def test_branch_out_of_reach(self):
        body = ' '.join('A[%d] = A[%d] * i;' % (i % 64, (i * 7) % 64) for i in range(700))
        self.check('int64_t A[64]; void main(void) { for (int64_t i = 0; i < 9; i++) { %s } }' % body,
                   'the program is too large', optimize=0)

    def test_bundle_statement_kinds(self):
        self.check('int64_t o; void main(void) { __bundle { if (o) o = 1; } }', 'assignments, ++, --')

    def test_bundle_too_big(self):
        body = ' '.join('A[%d] = %d;' % (i, i) for i in range(5))
        self.check('int64_t A[8]; void main(void) { __bundle { %s } }' % body, 'do not fit in one bundle')

    def test_unroll_forms(self):
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8;) o++; }', 'needs a step')
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8; i++) i++; }',
                   'must not change i')
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8; i++) break; }',
                   'must not break')
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8; i--) o++; }', 'wrong way')
        self.check('int64_t o; void main(void) { __unroll(2) o++; }', 'before a for loop')

    def test_wide_transfers(self):
        self.check('int8_t A[64]; void main(void) { int64_t a, b, c, d; __ld256(&A[8], a, b, c, d); }',
                   'not a multiple of 32')
        self.check('int8_t A[64]; void main(void) { int64_t a, b; __ld128(&A[0], a, a); }', 'must be different')
        self.check('int8_t A[64]; int64_t g; void main(void) { int64_t a; __ld128(&A[0], a, g); }',
                   'local variables')

    def test_stepping_forms(self):
        self.check('int8_t A[64]; int64_t o; void main(void) { int64_t off = 0; o = __ld64_inc(&A[0], off, 16); }',
                   'from -16 to 15')
        self.check('int8_t A[64]; int64_t o; void main(void) { o = __ld64_inc(&A[0], 8, 1); }',
                   'must be a local variable')

    def test_placement_forms(self):
        self.check('int8_t A[8] __bank(2); void main(void) {}', 'banks 0 and 1')
        self.check('int8_t A[8] __align(12); void main(void) {}', 'a power of two')
        self.check('int8_t A[40000] __bank(0); void main(void) {}', 'does not fit in bank 0')

    def test_pointer_to_local(self):
        self.check('int64_t out; void main(void) { int64_t a = 1; out = &a; }', 'no pointers to locals')


if __name__ == '__main__':
    unittest.main()
