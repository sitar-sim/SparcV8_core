"""The errors of the language itself, with their messages."""
import unittest

from support import CompilerTest, compile_ok


class Errors(CompilerTest):
    def test_undefined(self):
        self.check('void main(void) { x = 1; }', 'x is not defined')

    def test_syntax(self):
        self.check('void main(void) { int64_t a = ; }', "unexpected ';'")
        self.check('void main(void) { int64_t a = 1 }', "expected ','")
        self.check('void main(void) { 1 = 2; }', 'cannot assign')
        self.check('void main(void) { ', 'end of file')
        self.check('int64_t a @;', "unexpected character '@'")

    def test_the_line_is_named(self):
        self.check('int64_t o;\nvoid main(void)\n{\n    o = y;\n}\n', 'test.c:4: y is not defined')

    def test_names_and_dimensions(self):
        self.check('int64_t a[2][2]; int64_t o; void main(void) { o = a[1]; }', 'a')
        self.check('int64_t a; int64_t o; void main(void) { o = a[1]; }', 'a is not an array')
        self.check('int64_t a; int64_t a; void main(void) {}', 'a is defined twice')
        self.check('void f(void) {} void f(void) {} void main(void) {}', 'a function is defined twice')
        self.check('void main(void) { f(); }', 'calls f, which is not defined')
        self.check('int64_t a[0]; void main(void) {}', 'must be positive')
        self.check('int64_t a[2] = {1, 2, 3}; void main(void) {}', 'too many initializers')
        self.check('int64_t a[9000]; void main(void) {}', 'does not fit in DMEM')
        self.check('int64_t n; int64_t a = n; void main(void) {}', 'must be a constant')

    def test_floats_where_integers_are_needed(self):
        for e in ('d % 2', 'd & 1', '~d', 'd << 1'):
            self.check('double d; int64_t o; void main(void) { o = %s; }' % e, 'integer')

    def test_arguments(self):
        self.check('int64_t f(int64_t a) { return a; } int64_t o; void main(void) { o = f(1, 2); }', 'f')
        self.check('int64_t o; void main(void) { o = __dot("vi9", 1, 2); }', 'vector type')
        self.check('int64_t o; void main(void) { o = __slice(o, o, 0); }', 'constant bit positions')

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

    def test_placement_forms(self):
        self.check('int8_t A[8] __bank(2); void main(void) {}', 'banks 0 and 1')
        self.check('int8_t A[8] __align(12); void main(void) {}', 'a power of two')
        self.check('int8_t A[40000] __bank(0); void main(void) {}', 'does not fit in bank 0')

    def test_pointer_to_local(self):
        self.check('int64_t out; void main(void) { int64_t a = 1; out = &a; }', 'no pointers to locals')


if __name__ == '__main__':
    unittest.main()
