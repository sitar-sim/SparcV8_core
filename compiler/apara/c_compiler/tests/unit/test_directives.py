"""The directives for parallel work: __bundle, __unroll, wide and stepping transfers."""
import unittest

from support import CompilerTest, bundles_of, compile_ok


class Directives(CompilerTest):
    def test_bundle_puts_the_results_in_one_bundle(self):
        r = compile_ok('int64_t o[4]; void main(void) { int64_t a = o[0], b = o[1], c = o[2], d = o[3]; '
                       '__bundle { a = a + 1; b = b * 3; c = c - d; d = 0; } o[0] = a + b + c + d; }')
        self.assertTrue(any(b.count('ADD') + b.count('MUL') + b.count('SUB') >= 4 for b in bundles_of(r)))

    def test_bundle_accepts_a_shift_in_c_order(self):
        compile_ok('int64_t o; void main(void) { int64_t x0 = 1, x1 = 2, x2 = 3; '
                   '__bundle { x2 = x1; x1 = x0; x0 = 0; } o = x0 + x1 + x2; }')

    def test_bundle_in_a_loop_with_a_hoisted_constant(self):
        # the address of B (in bank 1) is built before the loop, while the bundle is being compiled
        r = compile_ok('int64_t A[8]; int64_t B[8] __bank(1); void main(void) { int64_t a = 0, b = 0; '
                       'for (int64_t i = 0; i < 8; i++) { __bundle { a = a + A[i]; b = b + B[i]; } } A[0] = a + b; }')
        loop = r.mcode[r.mcode.index('_loop:'):r.mcode.index('_next:')]
        self.assertNotIn('$set', loop)
        self.assertTrue(any(b.count('ADD') >= 2 for b in bundles_of(r)))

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


class Refusals(CompilerTest):
    """What the directives refuse, and the reason they give."""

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

    def test_bundle_statement_kinds(self):
        self.check('int64_t o; void main(void) { __bundle { if (o) o = 1; } }', 'assignments, ++, --')

    def test_bundle_too_big(self):
        body = ' '.join('A[%d] = %d;' % (i, i) for i in range(5))
        self.check('int64_t A[8]; void main(void) { __bundle { %s } }' % body, 'do not fit in one bundle')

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

    def test_unroll_forms(self):
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8;) o++; }', 'needs a step')
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8; i++) i++; }',
                   'must not change i')
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8; i++) break; }',
                   'must not break')
        self.check('int64_t o; void main(void) { __unroll(2) for (int64_t i = 0; i < 8; i--) o++; }', 'wrong way')
        self.check('int64_t o; void main(void) { __unroll(2) o++; }', 'before a for loop')

    def test_wide_loads_need_64_bit_variables(self):
        self.check('int32_t A[8]; void main(void) { int32_t a, b; __ld128(&A[0], a, b); }', 'a 64-bit variable')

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


if __name__ == '__main__':
    unittest.main()
