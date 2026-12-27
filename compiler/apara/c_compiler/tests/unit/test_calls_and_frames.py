"""Calls, saves around them, recursion, frames and the stack. Every
program here also goes through checkers/allocation_check.py."""
import re
import unittest

from support import CompilerTest, compile_ok, run


def body_of(r, name):
    """A function's mcode, up to the next function."""
    a = re.search(r'^%s:' % name, r.mcode, re.M).start()
    ends = [m.start() for n in r.functions for m in re.finditer(r'^%s:' % n, r.mcode, re.M) if m.start() > a]
    return r.mcode[a:min(ends or [len(r.mcode)])]


class Calls(CompilerTest):
    def test_nested_calls_are_hoisted(self):
        self.results('int64_t f(int64_t x) { return x + 1; } int64_t r; '
                     'void main(void) { r = f(1) + f(2) * 10; }', r=32)

    def test_calls_as_arguments(self):
        self.results('int64_t sub(int64_t a, int64_t b) { return a * 10 - b; } int64_t r; '
                     'void main(void) { r = sub(sub(5, 1), sub(sub(1, 2), 3)); }', r=413)   # sub(49, sub(8, 3)) = 490 - 77

    def test_entry_parameters_in_r1(self):
        r = compile_ok('int64_t out[4]; __entry void work(int64_t t, int64_t v) { out[t] = v; }')
        self.assertEqual(run(r, 'work', r1=2, r2=9)[1]['out'], [0, 0, 9, 0])

    def test_arguments_that_change_places(self):
        # the callee's parameters and the caller's values are in the same
        # registers, in another order: the moves must happen all at once
        self.results('int64_t r; int64_t f(int64_t a, int64_t b, int64_t c, int64_t n) { '
                     'if (n == 0) return a * 100 + b * 10 + c; return f(b, c, a, n - 1); } '
                     'void main(void) { r = f(1, 2, 3, 4); }', r=231)

    def test_eight_parameters(self):
        self.results('int64_t r; int64_t f(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t g, int64_t h, '
                     'int64_t k) { return ((((((a * 10 + b) * 10 + c) * 10 + d) * 10 + e) * 10 + g) * 10 + h) * 10 + k; } '
                     'void main(void) { r = f(1, 2, 3, 4, 5, 6, 7, 8); }', r=12345678)

    def test_types_of_parameters_and_results(self):
        self.results('int64_t r[2]; double d; int8_t n(uint8_t a) { return a; } double h(float x, int64_t i) '
                     '{ return x / i; } void main(void) { r[0] = n(456); r[1] = n(255); d = h(3, 2); }',
                     r=[-56, -1], d=1.5)

    def test_values_avoid_the_callees_registers(self):
        # a is live across the call: it gets a register g does not write, and is not saved
        r = self.results('int64_t g(int64_t x) { return x + 1; } int64_t out = 4; '
                         'void main(void) { int64_t a = out; out = g(a) + a; }', out=9)
        self.assertEqual(r.functions['main'].saves, 0)
        self.assertFalse(r.uses_stack)

    def test_registers_written_two_calls_down(self):
        # main's values must survive what h writes, though main calls only g
        busy = ' '.join('int64_t t%d = o[%d] + x;' % (i, i) for i in range(12)) + ' return ' + \
            ' + '.join('t%d * t%d' % (i, 11 - i) for i in range(12)) + ';'
        keep = ' '.join('int64_t k%d = o[%d] * 3;' % (i, i) for i in range(12))
        back = ' + '.join('k%d' % i for i in range(12))
        o = list(range(12))
        h = sum((o[i] + 5) * (o[11 - i] + 5) for i in range(12))
        self.results('int64_t o[12] = {%s}; int64_t r; int64_t h(int64_t x) { %s } int64_t g(int64_t x) { return h(x) + 1; } '
                     'void main(void) { %s int64_t y = g(5); r = y + %s; }' % (
                         ', '.join(map(str, o)), busy, keep, back), r=h + 1 + 3 * 66)

    def test_more_values_across_a_call_than_registers(self):
        n = 40
        keep = ' '.join('int64_t k%d = o[%d] * 3;' % (i, i) for i in range(n))
        back = ' + '.join('k%d * %d' % (i, i) for i in range(n))
        self.results('int64_t o[%d] = {%s}; int64_t r; int64_t g(int64_t x) { return x * x; } void main(void) { '
                     '%s int64_t y = g(5); r = y + %s; }' % (n, ', '.join(map(str, range(n))), keep, back),
                     r=25 + sum(3 * i * i for i in range(n)))

    def test_a_result_is_used_in_place(self):
        # the callee returns in a register, and the caller goes on in it: no copies
        r = compile_ok('int64_t f(int64_t x) { return x + 1; } int64_t out; void main(void) { out = f(3); }')
        self.assertNotRegex(r.mcode, r'\+ \$r\d+ \(\$i64\) \$r\d+ \$r0')

    def test_side_effects_happen_only_where_reached(self):
        self.results('int64_t n; int64_t r[4]; int64_t f(int64_t x) { n += 1; return x; } void main(void) { '
                     'r[0] = f(0) && f(1); r[1] = f(1) || f(1); r[2] = f(0) ? f(5) : f(6); r[3] = !f(0) && f(3); }',
                     n=6, r=[0, 1, 6, 1])

    def test_calls_in_conditions(self):
        self.results('int64_t f(int64_t x) { return x; } int64_t r; void main(void) { r = 1 && (f(1) + 2); '
                     'while (f(r) < 3 || f(2) > 5) r++; r = r ? f(4) + r : f(5); }', r=7)

    def test_a_function_that_never_returns_a_value(self):
        # its result has no meaning, but the call must still work
        self.results('int64_t g; int64_t r; int64_t f(void) { g = 1; } void main(void) { int64_t a = f(); f(); '
                     'r = g + 1; }', r=2)

    def test_a_function_named_like_a_label(self):
        self.results('int64_t r; int64_t L1_else(int64_t x) { if (x) return 1; else return 2; } '
                     'void main(void) { r = L1_else(0); }', r=2)


class Recursion(CompilerTest):
    def test_live_values_are_saved(self):
        r = self.results('int64_t fact(int64_t n) { if (n <= 1) return 1; return n * fact(n - 1); } '
                         'int64_t out; void main(void) { out = fact(10); }', out=3628800)
        f = r.functions['fact']
        self.assertTrue(f.recursive)
        self.assertEqual(f.saves, 1)   # n, across the recursive call
        self.assertIn('$r31', r.mcode)

    def test_two_calls_with_a_value_between(self):
        self.results('int64_t fib(int64_t n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); } int64_t out; '
                     'void main(void) { out = fib(12); }', out=144)

    def test_mutual_recursion_and_prototypes(self):
        r = self.results('int64_t odd(int64_t n); int64_t even(int64_t n) { return n == 0 ? 1 : odd(n - 1); } '
                         'int64_t odd(int64_t n) { return n == 0 ? 0 : even(n - 1); } '
                         'int64_t out[2]; void main(void) { out[0] = even(10); out[1] = even(7); }', out=[1, 0])
        self.assertTrue(r.functions['even'].recursive and r.functions['odd'].recursive)

    def test_calls_inside_calls(self):
        # Ackermann's function: the argument of a recursive call is one too
        self.results('int64_t a(int64_t m, int64_t n) { if (m == 0) return n + 1; if (n == 0) return a(m - 1, 1); '
                     'return a(m - 1, a(m, n - 1)); } int64_t out; void main(void) { out = a(2, 3); }', out=9)

    def test_each_call_has_its_own_array(self):
        self.results('int64_t f(int64_t n) { int64_t t[3]; t[n % 3] = n; if (n) f(n - 1); return t[n % 3]; } int64_t out; '
                     'void main(void) { out = f(9); }', out=9)

    def test_the_caller_keeps_its_values(self):
        # the whole recursive group may write any register
        self.results('int64_t f(int64_t n) { return n ? n + f(n - 1) : 0; } int64_t o[4] = {1, 2, 3, 4}; int64_t out; '
                     'void main(void) { int64_t a = o[0], b = o[1], c = o[2], d = o[3]; int64_t s = f(4); '
                     'out = s * 10000 + a * 1000 + b * 100 + c * 10 + d; }', out=101234)


class Frames(CompilerTest):
    def test_local_arrays(self):
        r = self.results('int64_t out; int64_t f(int64_t k) { int32_t t[8]; for (int64_t i = 0; i < 8; i++) '
                         't[i] = i * k; return t[3] + t[7]; } void main(void) { out = f(2); }', out=20)
        self.assertTrue(r.uses_stack)
        self.assertEqual(r.functions['f'].frame, 32)

    def test_closed_on_every_way_out(self):
        self.results('int64_t f(int64_t n) { int64_t t[4]; t[0] = n; if (n == 1) return 10; if (n == 2) return t[0]; '
                     'while (1) { if (t[0] > 5) return 50; t[0]++; } } int64_t o[4]; void main(void) { '
                     'for (int64_t i = 0; i < 4; i++) o[i] = f(i); }', o=[50, 10, 2, 50])

    def test_a_frame_beyond_the_offsets_reach(self):
        # R13: an offset reaches 511 bytes, so these arrays' addresses need more instructions
        r = self.results('int64_t out; void main(void) { int64_t a[80]; int64_t b[80]; '
                         'for (int64_t i = 0; i < 80; i++) { a[i] = i; b[i] = 2 * i; } out = a[79] * 1000 + b[78]; }',
                         out=79156)
        self.assertEqual(r.functions['main'].frame, 1280)

    def test_arrays_and_spills_together(self):
        n = 34
        loads = ' '.join('int64_t v%d = A[%d];' % (i, i) for i in range(n))
        s = ' + '.join('v%d' % i for i in range(n))
        r = self.results('int64_t A[%d] = {%s}; int64_t out; void main(void) { int64_t t[3]; int8_t u[5]; %s t[0] = 7; '
                         't[2] = 9; u[4] = 3; out = %s + t[0] * t[2] + u[4]; }' % (n, ', '.join(map(str, range(n))), loads, s),
                         out=561 + 66)
        self.assertGreater(r.functions['main'].spills, 0)

    def test_the_stack_pointer_stays_aligned(self):
        # wide transfers need 32-byte alignment (R16), two calls down too
        self.results('int64_t f(int64_t n) { int64_t t[4] __align(32); int64_t a = n, b = 2, c = 3, d = 4; '
                     '__st256(&t[0], a, b, c, d); int64_t s = t[0] + t[3]; return n ? s + f(n - 1) : s; } int64_t out; '
                     'void main(void) { int64_t x[1]; x[0] = 1; out = f(2) + x[0]; }', out=16)

    def test_entry_takes_thread_0_stack_when_r31_is_zero(self):
        src = 'int64_t fact(int64_t n) { return n <= 1 ? 1 : n * fact(n - 1); } int64_t out; void main(void) { out = fact(5); }'
        r = compile_ok(src, dmem_base=0x01000000)
        self.assertIn('? ($i64) $r31 != $goto', r.mcode)
        self.assertIn('$set $r31 2 _h101', r.mcode)   # 0x01010000, DMEM's top in the window
        self.assertEqual(r.stack_tops[:2], [0x01010000, 0x0100F800])
        self.assertEqual(run(r, r31=0)[1]['out'], 120)

    def test_stack_options(self):
        r = compile_ok('int64_t f(int64_t n) { int64_t a[2]; a[0] = n; return a[0]; } int64_t out; '
                       'void main(void) { out = f(1); }', stack_size=1024, stack_threads=2)
        self.assertEqual(r.stack_tops, [0x10000, 0xFC00])

    def test_a_thread_uses_its_own_region(self):
        r = compile_ok('int64_t out[2]; __entry void w(int64_t t) { int64_t a[2]; a[1] = t; out[t] = (int64_t) &a[0]; }')
        for t in (0, 1):
            address = run(r, 'w', r1=t, r31=r.stack_tops[t])[1]['out'][t]
            self.assertTrue(r.stack_tops[t] - 2048 <= address < r.stack_tops[t])


if __name__ == '__main__':
    unittest.main()
