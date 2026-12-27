"""Code generation: the instructions made for each piece of C, seen
through the values the program leaves. Each program runs at -O0 and -O1
(Ref support.CompilerTest.results)."""
import re
import unittest

from support import CompilerTest, bundles_of, compile_ok

INF63 = 1 << 63


class Conversions(CompilerTest):
    def test_storing_wraps(self):
        # each type keeps its low bits, then extends them by its sign
        cases = [('int8_t', 300, 44), ('int8_t', 200, -56), ('uint8_t', -1, 255), ('int16_t', 40000, -25536),
                 ('uint16_t', 65537, 1), ('int32_t', 1 << 31, -(1 << 31)), ('uint32_t', -1, (1 << 32) - 1),
                 ('int64_t', -1, -1), ('char', 128, -128), ('unsigned char', 257, 1)]
        for t, v, want in cases:
            with self.subTest(t):
                self.results('int64_t v = %d; %s g; int64_t o[4]; void main(void) { %s x = v; o[0] = x; o[1] = (%s) v; '
                             'g = v; o[2] = g; %s y; y = %d; o[3] = y; }' % (v, t, t, t, t, v), o=[want] * 4)

    def test_a_narrow_variable_wraps_after_each_operation(self):
        self.results('int64_t o[4]; void main(void) { uint8_t a = 250; a += 10; o[0] = a; a--; a -= 5; o[1] = a; '
                     'int8_t b = 100; b = b * 2; o[2] = b; b <<= 1; o[3] = b; }', o=[4, 254, -56, -112])

    def test_an_assignments_value_is_the_stored_one(self):
        self.results('uint8_t g; int64_t o[3]; void main(void) { int8_t x; o[0] = (x = 200); o[1] = (g = 300); '
                     'o[2] = (g += 250); }', o=[-56, 44, 38])

    def test_floats(self):
        self.results('float f = 1.5; double d = 0.1; int64_t i = -3; double o[4]; int64_t n[3]; void main(void) { '
                     'o[0] = f; o[1] = (float) d; o[2] = i; o[3] = f * i; n[0] = f * i; n[1] = (uint8_t) d; '
                     'n[2] = (int8_t) (f * 100); }', o=[1.5, 0.10000000149011612, -3.0, -4.5], n=[-4, 0, -106])

    def test_float_or_double_arithmetic(self):
        # 0.1 + 0.2 in float and in double are different numbers
        self.results('float a = 0.1, b = 0.2; double c = 0.1, d = 0.2; double o[3]; void main(void) { '
                     'o[0] = a + b; o[1] = c + d; o[2] = a + d; }',
                     o=[0.30000001192092896, 0.1 + 0.2, 0.10000000149011612 + 0.2])

    def test_the_two_sides_of_a_conditional(self):
        src = 'int64_t t = 1, z; float f = 1.5; double d = 2.5; int64_t s = -8; uint64_t u = 3; int8_t c = -3; ' \
              'double o[4]; int64_t n[3]; void main(void) { o[0] = t ? f : d; o[1] = z ? f : d; o[2] = t ? 3 : d; ' \
              'o[3] = z ? d : s; n[0] = (t ? s : u) / 2 > 1000; n[1] = (z ? u : c) / 2 > 1000; ' \
              'n[2] = t ? c : s; }'
        self.results(src, o=[1.5, 2.5, 3.0, -8.0], n=[1, 1, -3])

    def test_minus_zero(self):
        r = self.results('double z; float y; double o; float p; void main(void) { o = -z; p = -y; }', o=0.0, p=0.0)
        from checkers import bundle_check, interpreter
        import mcode
        m = interpreter.Machine(mcode.assemble(r.mcode)[0], bundle_check.memory_of(r))
        m.run('main')
        self.assertEqual((m.memory[16], m.memory[24]), (0x80, 0x80))   # the sign bits of o and p


class Arithmetic(CompilerTest):
    def test_operators(self):
        self.results('int64_t a = 29, b = -6; int64_t o[12]; void main(void) { o[0] = a + b; o[1] = a - b; o[2] = a * b; '
                     'o[3] = a / b; o[4] = a % b; o[5] = b % 4; o[6] = a & b; o[7] = a | b; o[8] = a ^ b; o[9] = ~a; '
                     'o[10] = -a; o[11] = !a; }', o=[23, 35, -174, -4, 5, -2, 24, -1, -25, -30, -29, 0])

    def test_the_same_with_constants(self):
        self.results('int64_t a = 29; int64_t o[10]; void main(void) { o[0] = a + 1000; o[1] = a - 1000; o[2] = a * -6; '
                     'o[3] = a / -6; o[4] = a % 7; o[5] = 100 - a; o[6] = a & 0xF0; o[7] = a | 0x700; o[8] = a ^ -1; '
                     'o[9] = 1000 / a; }', o=[1029, -971, -174, -4, 1, 71, 16, 0x71D, -30, 34])

    def test_shifts(self):
        self.results('int64_t a = -256; uint64_t u = 0x8000000000000000; int64_t n = 4; int64_t o[6]; uint8_t c = 200; '
                     'void main(void) { o[0] = a >> 4; o[1] = a >> n; o[2] = u >> 60; o[3] = u >> (n + 56); '
                     'o[4] = 1 << n; o[5] = c >> 1; }', o=[-16, -16, 8, 8, 16, 100])

    def test_unsigned_division(self):
        self.results('uint64_t u = 0xfffffffffffffff0; int64_t s = -16; int64_t o[4]; void main(void) { o[0] = u / 16; '
                     'o[1] = u % 7; o[2] = (s + 5UL) / 2; o[3] = s / 5UL; }',
                     o=[(1 << 60) - 1, ((1 << 64) - 16) % 7, ((1 << 64) - 11) // 2, ((1 << 64) - 16) // 5])

    def test_comparisons(self):
        got = []
        for a, b in ((1, 2), (2, 2), (-3, 2)):
            got += [int(a < b), int(a <= b), int(a > b), int(a >= b), int(a == b), int(a != b)]
        self.results('int64_t A[3] = {1, 2, -3}; int64_t b = 2; int64_t o[18]; void main(void) { '
                     'for (int64_t i = 0; i < 3; i++) { int64_t a = A[i]; o[6 * i] = a < b; o[6 * i + 1] = a <= b; '
                     'o[6 * i + 2] = a > b; o[6 * i + 3] = a >= b; o[6 * i + 4] = a == b; o[6 * i + 5] = a != b; } }', o=got)

    def test_float_comparisons_and_truth(self):
        self.results('double a = 0.5, z; float f = -0.25; int64_t o[6]; void main(void) { o[0] = a > f; o[1] = a < 0.75; '
                     'o[2] = !a; o[3] = !z; if (a) o[4] = 1; if (z) o[5] = 1; }', o=[1, 1, 0, 1, 1, 0])

    def test_precedence(self):
        self.results('int64_t o[8]; int64_t a = 2, b = 3, c = 4; void main(void) { o[0] = a + b * c; o[1] = a << b + 1; '
                     'o[2] = a & b == 3; o[3] = a | b ^ c & 6; o[4] = -a * b; o[5] = a - b - c; o[6] = 100 / c / a; '
                     'o[7] = a < b == 1; }', o=[14, 32, 0, 2 | (3 ^ (4 & 6)), -6, -5, 12, 1])


class Constants(CompilerTest):
    def test_every_shape(self):
        # R13: an immediate of 10 bits, or up to four $set of 16 bits each
        values = [0, 1, -1, 511, 512, -512, -513, 0xFFFF, 0x10000, 0x7FFFFFFF, -(1 << 31), 0xFFFF0000,
                  0x0001000000000000, 0x1234000056780000, 0x123456789ABCDEF0, (1 << 63) - 1, -(1 << 63) + 1]
        src = 'int64_t o[%d]; void main(void) { %s }' % (
            len(values), ' '.join('o[%d] = %d;' % (i, v) for i, v in enumerate(values)))
        self.results(src, o=values)

    def test_large_constants_leave_the_loop(self):
        r = self.results('int64_t A[8] __bank(1) = {1, 2, 3, 4, 5, 6, 7, 8}; int64_t o; void main(void) { int64_t s = 0; '
                         'for (int64_t i = 0; i < 8; i++) s += A[i]; o = s; }', o=36)
        loop = r.mcode[r.mcode.index('_loop:'):r.mcode.index('_next:')]
        self.assertNotIn('$set', loop)

    def test_a_constant_shared_by_a_loop_is_never_changed(self):
        # B's address, and 1000000, are each built once, and used in every iteration
        self.results('int64_t B[4] __bank(1); int64_t o[4]; void main(void) { for (int64_t i = 0; i < 4; i++) { '
                     'int64_t p = (int64_t) &B[i]; __st64(p, i + 1000000); o[i] = p - (int64_t) &B[0]; } }',
                     o=[0, 8, 16, 24], B=[1000000, 1000001, 1000002, 1000003])

    def test_a_constant_in_a_branch_of_a_loop(self):
        self.results('int64_t o[4]; void main(void) { for (int64_t i = 0; i < 4; i++) { if (i == 2) o[i] = 70000; '
                     'else if (i == 3) o[i] = 80000; } }', o=[0, 0, 70000, 80000])


class Arrays(CompilerTest):
    def test_two_dimensions(self):
        self.results('int16_t M[3][5]; int64_t o[2]; void main(void) { for (int64_t i = 0; i < 3; i++) '
                     'for (int64_t j = 0; j < 5; j++) M[i][j] = 10 * i + j; int64_t k = 2; o[0] = M[k][k + 1]; '
                     'o[1] = M[k - 1][4]; }', o=[23, 14], M=[0, 1, 2, 3, 4, 10, 11, 12, 13, 14, 20, 21, 22, 23, 24])

    def test_constants_in_an_index(self):
        self.results('int64_t A[8] = {0, 1, 2, 3, 4, 5, 6, 7}; int64_t o[5]; void main(void) { int64_t i = 3; '
                     'o[0] = A[i + 2]; o[1] = A[i - 3]; o[2] = A[1 + i + 1]; o[3] = A[7 - i]; o[4] = A[10 - i - 1]; }',
                     o=[5, 0, 5, 4, 6])

    def test_a_kept_index_ends_at_a_label(self):
        # 8 * i is computed in the if, and must not be reused after it
        src = ('int64_t A[4] = {5, 6, 7, 8}; int64_t zero; int64_t o[2]; int64_t f(int64_t i) { int64_t s = 0; '
               'if (zero) s = A[i]; return s + A[i]; } void main(void) { o[0] = f(2); o[1] = f(3); }')
        self.results(src, o=[7, 8])

    def test_an_index_variable_that_changes(self):
        # the scaled index is kept only while the variable keeps its value
        self.results('int32_t A[6] = {5, 6, 7, 8, 9, 10}; int64_t o[4]; void main(void) { int64_t i = 1; o[0] = A[i]; '
                     'i = i + 1; o[1] = A[i]; if (o[0]) i = 4; o[2] = A[i]; i++; o[3] = A[i]; }', o=[6, 7, 9, 10])

    def test_an_array_far_away(self):
        self.results('int32_t A[4] __at(0x9000) = {1, 2, 3, 4}; int64_t o; void main(void) { int64_t i = 2; '
                     'A[i] = A[i + 1] * 5; o = A[2] + A[0]; }', o=21, A=[1, 2, 20, 4])

    def test_the_dmem_base(self):
        src = 'int64_t A[4]; void main(void) { for (int64_t i = 0; i < 4; i++) A[i] = i * i; }'
        self.results(src, _kw={'dmem_base': 0x01000000}, A=[0, 1, 4, 9])

    def test_the_index_is_evaluated_once(self):
        self.results('int64_t A[4] = {1, 2, 3, 4}; int64_t n; int64_t f(void) { n += 1; return n; } int64_t o[3]; '
                     'void main(void) { int64_t i = 0; A[i++] += 10; A[i++]++; o[0] = i; A[f() + 1] *= 5; '
                     'o[1] = --A[f() + 1]; o[2] = A[0]++; }', A=[12, 3, 15, 3], n=2, o=[2, 3, 11])


class Control(CompilerTest):
    def test_loops(self):
        self.results('int64_t o[4]; void main(void) { for (int64_t i = 0; i < 10; i++) { if (i == 3) continue; '
                     'if (i == 6) break; o[0] += i; } int64_t j = 9; while (j < 5) j++; o[1] = j; '
                     'do { j++; if (j == 11) continue; o[2] += j; } while (j < 13); '
                     'for (int64_t i = 0; i < 0; i++) o[3] = 1; }', o=[12, 9, 35, 0])

    def test_nested_loops_and_breaks(self):
        self.results('int64_t o; void main(void) { for (int64_t i = 0; i < 4; i++) { for (int64_t j = 0; j < 4; j++) { '
                     'if (j > i) break; o += 1; } if (i == 2) break; } }', o=6)

    def test_short_circuits(self):
        self.results('int64_t z; int64_t o[3]; void main(void) { if (z != 0 && 10 / z > 1) o[0] = 1; '
                     'if (z == 0 || 10 / z > 1) o[1] = 1; o[2] = z ? 10 / z : 7; }', o=[0, 1, 7])

    def test_empty_bodies(self):
        self.results('int64_t o; void main(void) { ; {} if (o) ; else { } for (int64_t i = 0; i < 3; i++) ; '
                     'while (o) { } o = 1; }', o=1)


class Intrinsics(CompilerTest):
    """The elements of a 64-bit value: element 0 is in the top bits."""

    def test_dot_products(self):
        self.results('int8_t A[8] = {1, 2, 3, 4, 5, 6, 7, -8}; int8_t B[8] = {1, 1, 1, 1, 1, 1, 1, 2}; int64_t o[3]; '
                     'void main(void) { int64_t a = __ld64(&A[0]), b = __ld64(&B[0]); o[0] = __dot("vi8", a, b); '
                     'o[1] = __dot_acc("vi8", 100, a, b); int64_t s = 1; s = __dot_acc("vi8", s, a, b); o[2] = s; }',
                     o=[12, 112, 13])

    def test_an_accumulator_narrower_than_the_result(self):
        self.results('int64_t o; void main(void) { int32_t s = 2147483647; int64_t a = 0x0101010101010101; '
                     's = __dot_acc("vi8", s, a, a); o = s; }', o=-(1 << 31) + 7)

    def test_element_wise(self):
        self.results('int16_t A[4] = {1, 2, 3, 32767}; int16_t B[4] = {10, 20, 30, 1}; int16_t C[4], D[4], E[4]; '
                     'int64_t s; void main(void) { int64_t a = __ld64(&A[0]), b = __ld64(&B[0]); '
                     '__st64(&C[0], __vadd("vi16", a, b)); __st64(&D[0], __vsub("vi16", b, a)); '
                     '__st64(&E[0], __vmul_rep("vi16", b, 3)); s = __vreduce("+", "vi16", a); }',
                     C=[11, 22, 33, -32768], D=[9, 18, 27, -32766], E=[30, 60, 90, 3], s=32773)

    def test_slices_roots_and_halt(self):
        self.results('int64_t o[2]; double r; float q; void main(void) { o[0] = __slice(0x123456, 15, 8); r = __fsqrt(2.25); '
                     'float x = 16; q = __fsqrt(x); __halt(); o[1] = 1; }', o=[0x34, 0], r=1.5, q=4.0)


class Levels(CompilerTest):
    def test_O0_one_instruction_per_bundle(self):
        src = 'int64_t r; void main(void) { int64_t a = 1; int64_t b = 2; r = a + b; }'
        b0, b1 = bundles_of(compile_ok(src, optimize=0)), bundles_of(compile_ok(src, optimize=1))
        self.assertTrue(all(len(b) <= 1 for b in b0))
        self.assertLess(len(b1), len(b0))

    def test_loops_test_at_the_bottom(self):
        # one branch an iteration
        r = compile_ok('int64_t o; void main(void) { for (int64_t i = 0; i < 8; i++) o += i; }')
        loop = r.mcode[r.mcode.index('_loop:'):r.mcode.index('_done:')]
        self.assertEqual(len(re.findall(r'\$goto', loop)), 1)


if __name__ == '__main__':
    unittest.main()
