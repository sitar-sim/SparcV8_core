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
