"""Register allocation: liveness, coloring and spills. Every program here
also goes through checkers/allocation_check.py (Ref support.compile_ok)."""
import re
import unittest

from support import CompilerTest, apcc, compile_ok


def many(n, extra=''):
    """A program with n values alive at once: all loaded, then all summed,
    the first loaded last."""
    loads = ' '.join('int64_t v%d = A[%d];' % (i, i) for i in range(n))
    s = ' '.join('s = s * 3 + v%d;' % i for i in range(n - 2, -1, -1))
    init = ', '.join(str(i + 1) for i in range(n))
    src = 'int64_t A[%d] = {%s}; int64_t out; void main(void) { %s int64_t s = v%d; %s %s out = s; }' % (
        n, init, loads, n - 1, extra, s)
    want = n
    for i in range(n - 2, -1, -1):
        want = want * 3 + i + 1
    want &= (1 << 64) - 1
    return src, want - (1 << 64) if want >> 63 else want


def loop_of(r, k=1):
    """The mcode of the k-th loop."""
    names = re.findall(r'^(L\d+_loop):', r.mcode, re.M)
    a = r.mcode.index(names[k - 1] + ':')
    return r.mcode[a:r.mcode.index('$goto %s ' % names[k - 1], a)]


class Liveness(CompilerTest):
    def test_straight_line(self):
        ins = lambda text, dst, src: apcc.Ins(text, dst, src)
        code = [ins('', [101], []), ins('', [102], []), ins('', [103], [101]), ins('', [104], [103, 102])]
        self.assertEqual(apcc.liveness(code), [{101}, {101, 102}, {102, 103}, set()])

    def test_around_a_loop(self):
        # 101 is read at the top of the loop, so it is alive at the bottom
        code = [apcc.Ins('', [101]), apcc.Ins('L', kind='label'), apcc.Ins('', [102], [101]),
                apcc.Ins('? ($i64) {v102} > $goto L', [], [102], 'ctl'), apcc.Ins('$halt', kind='ctl')]
        self.assertEqual(apcc.liveness(code), [{101}, {101}, {101, 102}, {101}, set()])

    def test_a_value_used_only_in_the_next_iteration(self):
        self.results('int64_t A[5] = {3, 1, 4, 1, 5}; int64_t D[5]; void main(void) { int64_t last = 0; '
                     'for (int64_t i = 0; i < 5; i++) { int64_t x = A[i] * 2 + i; D[i] = x - last; last = x; } }',
                     D=[6, -3, 7, -5, 9])   # x: 6 3 10 5 14


class Registers(CompilerTest):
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

    def test_r0_is_never_a_destination(self):    # R8
        src, _ = many(40)
        self.assertNotRegex(compile_ok(src).mcode, r'(\+|-|\*|\|) \$r0 |\$ld \S+ \$r0 |\$set \$r0 ')

    def test_31_values_fit_and_32_do_not(self):  # R9
        src, want = many(31)
        r = self.results(src, out=want)
        self.assertFalse(r.uses_stack)
        src, want = many(32)
        r = self.results(src, out=want)
        self.assertTrue(r.uses_stack)
        self.assertGreater(r.functions['main'].spills, 0)

    def test_a_copy_to_the_same_register_disappears(self):
        r = compile_ok('int64_t out; __entry void f(int64_t a) { int64_t b = a; int64_t c = b; out = c; }')
        self.assertNotRegex(r.mcode, r'\+ \$r\d+ \(\$i64\) \$r\d+ \$r0')

    def test_a_swap_in_a_loop(self):
        self.results('int64_t out; void main(void) { int64_t a = 1, b = 2; for (int64_t i = 0; i < 5; i++) '
                     '{ int64_t t = a; a = b; b = t; } out = a * 10 + b; }', out=21)

    def test_a_copy_that_then_differs(self):
        self.results('int64_t out; void main(void) { int64_t a = out + 5; int64_t b = a; a = a + 1; '
                     'out = a * 10 + b; }', out=65)

    def test_registers_named_in_inline_mcode_are_left_alone(self):
        src, want = many(20, '__asm__("+ $r3 ($i64) $r0 77"); __asm__("+ $r4 ($i64) $r0 78");')
        r = self.results(src, out=want)
        others = [l for l in r.mcode.splitlines() if ' 77 ' not in l and ' 78 ' not in l]
        self.assertNotRegex('\n'.join(others), r'\$r[34]\b')

    def test_a_result_that_is_never_used_harms_nothing(self):
        self.results('int64_t out; int64_t f(int64_t x) { return x + 1; } void main(void) { int64_t a = 7; '
                     'f(1); int64_t b = f(2); b = 5; out = a; }', out=7)


class Groups(CompilerTest):
    """The consecutive registers of the wide transfers (R16)."""

    def test_wide_transfers(self):
        self.results('int64_t A[4] __align(32) = {1, 2, 3, 4}; int64_t B[4] __align(32); int64_t C[2] __align(16); '
                     'void main(void) { int64_t a, b, c, d; __ld256(&A[0], a, b, c, d); a += 10; d += 40; '
                     '__st256(&B[0], d, c, b, a); __st128(&C[0], b, a); }', B=[44, 3, 2, 11], C=[2, 11])

    def test_two_groups_that_share_variables(self):
        # one variable cannot be the first of one group and the second of another
        self.results('int64_t A[4] __align(32) = {1, 2, 3, 4}; int64_t out; void main(void) { int64_t a, b, c; '
                     '__ld128(&A[0], a, b); __ld128(&A[2], b, c); out = a * 100 + b * 10 + c; }', out=134)

    def test_groups_among_many_values(self):
        loads = ' '.join('int64_t v%d = A[%d];' % (i, i) for i in range(20))
        s = ' + '.join('v%d' % i for i in range(20))
        self.results('int64_t A[24] __align(32) = {%s}; int64_t out; void main(void) { %s int64_t a, b, c, d; '
                     '__ld256(&A[20], a, b, c, d); out = %s + a * 1000 + d; }' % (
                         ', '.join(str(i) for i in range(24)), loads, s), out=190 + 20000 + 23)


class Spills(CompilerTest):
    def test_40_and_60_values(self):
        for n in (40, 60):
            src, want = many(n)
            r = self.results(src, out=want)
            self.assertIn('$st ($u64) [$r31 + ', r.mcode)

    def test_spilled_values_changed_in_a_loop(self):
        n = 36
        decl = ' '.join('int64_t v%d = %d;' % (i, i) for i in range(n))
        step = ' '.join('v%d = v%d + v%d;' % (i, i, (i + 1) % n) for i in range(n))
        store = ' '.join('A[%d] = v%d;' % (i, i) for i in range(n))
        v = list(range(n))
        for _ in range(3):
            for i in range(n):
                v[i] += v[(i + 1) % n]
        r = self.results('int64_t A[%d]; void main(void) { %s for (int64_t k = 0; k < 3; k++) { %s } %s }' % (
            n, decl, step, store), A=v)
        self.assertGreater(r.functions['main'].spills, 0)

    def test_the_loop_keeps_its_registers(self):
        # 34 values wait while a loop runs that uses three: those three, used
        # ten times as often, stay in registers
        src, _ = many(34, 'for (int64_t i = 0; i < 9; i++) s += A[i] * i;')
        r = compile_ok(src)
        self.assertGreater(r.functions['main'].spills, 0)
        self.assertNotIn('$r31', loop_of(r))

    def test_floats_and_narrow_values(self):
        # a slot keeps all 64 bits of a register, whatever the type
        n = 34
        loads = ' '.join('float f%d = F[%d];' % (i, i) for i in range(n))
        s = ' '.join('s = s + f%d;' % i for i in range(n))
        self.results('float F[%d] = {%s}; int8_t N = -5; double out; int64_t m; void main(void) { int8_t k = N; %s '
                     'float s = 0; %s out = s; m = k; }' % (n, ', '.join('%d.5' % i for i in range(n)), loads, s),
                     out=sum(i + 0.5 for i in range(n)), m=-5)


if __name__ == '__main__':
    unittest.main()
