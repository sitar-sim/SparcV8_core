"""Calls, saves around them, recursion, frames and the stack."""
import unittest

from support import CompilerTest, compile_ok


class Calls(CompilerTest):
    def test_nested_calls_are_hoisted(self):
        compile_ok('int64_t f(int64_t x) { return x + 1; } int64_t r; '
                   'void main(void) { r = f(1) + f(2) * 10; }')

    def test_entry_parameters_in_r1(self):
        r = compile_ok('int64_t out[4]; __entry void work(int64_t t, int64_t v) { out[t] = v; }')
        self.assertIn('$r1', r.mcode)
        self.assertIn('$r2', r.mcode)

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


class Frames(CompilerTest):
    def test_local_arrays(self):
        r = compile_ok('int64_t out; int64_t f(int64_t k) { int32_t t[8]; for (int64_t i = 0; i < 8; i++) '
                       't[i] = i * k; return t[3] + t[7]; } void main(void) { out = f(2); }')
        self.assertTrue(r.uses_stack)
        self.assertEqual(r.functions['f'].frame, 32)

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


if __name__ == '__main__':
    unittest.main()
