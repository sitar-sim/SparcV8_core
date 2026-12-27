"""The language: lexer, parser, types, constants and scopes, and the layout of the globals."""
import unittest

from support import CompilerTest, compile_ok, apcc


class Layout(CompilerTest):
    """Where globals go in DMEM."""

    def test_layout(self):
        r = compile_ok('int8_t a[3]; int64_t b; int32_t c[2][2] = {{1, 2}, {3, 4}}; '
                       'int16_t d[4] __at(0x400); void main(void) {}')
        # each global 8-byte aligned, in order; __at places one
        self.assertEqual(r.symbols, {'a': 0, 'b': 8, 'c': 16, 'd': 0x400})
        # 2x2 int32 = 16 bytes, big-endian, row by row
        self.assertIn('2: 0x0000000100000002', r.data_lines)
        self.assertIn('3: 0x0000000300000004', r.data_lines)

    def test_dmem_base(self):
        # in a system, DMEM is a window: addresses include its base, the symbols stay offsets
        r = compile_ok('int64_t x; void main(void) { x = 1; }', dmem_base=0x01000000)
        self.assertEqual(r.symbols, {'x': 0})
        self.assertIn('_h100', r.mcode)

    def test_bank_and_align(self):
        r = compile_ok('int8_t A[100]; int8_t B[64] __bank(1) __align(32); int8_t C[8] __align(64); '
                       'void main(void) {}')
        self.assertEqual(r.symbols, {'A': 0, 'B': 0x8000, 'C': 128})


class Language(CompilerTest):
    """What the parser and the scopes accept."""

    def test_hex_literals_keep_f_digits(self):
        r = compile_ok('int64_t x; void main(void) { x = 0x7fffffff; }')
        self.assertIn('_h7fff', r.mcode)
        self.assertIn('_hffff', r.mcode)

    def test_block_scope(self):
        compile_ok('int64_t out; void main(void) { { int64_t i = 1; out = i; } { int64_t i = 2; out += i; } '
                   'for (int64_t i = 0; i < 2; i++) out++; for (int64_t i = 0; i < 2; i++) out++; }')


    def test_tokens(self):
        kinds = [(t.kind, t.text) for t in apcc.tokenize('a<<=0x1Fu; /* x\n y */ b>=.5e-3f // z\n"s\\n"')]
        self.assertEqual(kinds, [('id', 'a'), ('op', '<<='), ('num', '0x1Fu'), ('op', ';'), ('id', 'b'), ('op', '>='),
                                 ('num', '.5e-3f'), ('str', '"s\\n"')])
        self.assertEqual([t.line for t in apcc.tokenize('a /* \n\n */ b\nc')], [1, 3, 4])   # for the error messages

    def test_numbers(self):
        for text, want in (('10', ('int', 10, False)), ('10UL', ('int', 10, True)), ('0xfF', ('int', 255, False)),
                           ('0xffffffffffffffff', ('int', (1 << 64) - 1, True)), ('1.5', ('float', 1.5, False)),
                           ('1.5f', ('float', 1.5, True)), ('2e3', ('float', 2000.0, False)), ('.5', ('float', 0.5, False))):
            self.assertEqual(apcc.parse_number(text), want, text)

    def test_type_names(self):
        for text, want in (('unsigned long long', 'uint64_t'), ('long long', 'int64_t'), ('unsigned', 'uint32_t'),
                           ('signed char', 'int8_t'), ('const unsigned short', 'uint16_t'), ('int', 'int32_t')):
            p = apcc.Parser(apcc.tokenize(text))
            self.assertEqual((repr(p.type_name()), p.peek()), (want, None), text)

    def test_defines(self):
        self.results('#define N 4\n#define TWICE_N (2 * N)\n#include "apara.h"\nint64_t A[N]; int64_t o; '
                     'void main(void) { for (int64_t i = 0; i < N; i++) A[i] = TWICE_N; o = TWICE_N * 3; }', A=[8] * 4, o=24)
        self.results('#define A B\n#define B A\nint64_t A; void main(void) { A = 3; }', A=3)   # ends, as in C

    def test_a_name_hides_an_outer_one(self):
        self.results('int64_t x = 1; int64_t o[4]; void main(void) { o[0] = x; int64_t x = 2; { int64_t x = 3; o[1] = x; } '
                     'o[2] = x; for (int64_t x = 9; x < 10; x++) o[3] = x; o[2] += x * 10; }', o=[1, 3, 22, 9])

    def test_initializers(self):
        self.results('int16_t a[2][2] = {{1, -2}, {3}}; double d = -0.5; uint8_t c = 0x80 + 1; int64_t n = -(1L << 40); '
                     'float f[2] = {1, 2.5f}; void main(void) {}', a=[1, -2, 3, 0], d=-0.5, c=129, n=-(1 << 40), f=[1.0, 2.5])


class Constants(CompilerTest):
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


if __name__ == '__main__':
    unittest.main()
