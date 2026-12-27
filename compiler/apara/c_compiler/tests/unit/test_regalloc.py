"""Register allocation: liveness, coloring and spills."""
import unittest

from support import CompilerTest, compile_ok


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

    def test_spills_when_values_outnumber_registers(self):
        decls = ' '.join('int64_t v%d = out[%d];' % (i, i) for i in range(40))
        uses = ' '.join('out[%d] = v%d + v%d;' % (i, i, 39 - i) for i in range(40))
        r = compile_ok('int64_t out[40]; void main(void) { %s %s }' % (decls, uses))
        self.assertTrue(r.uses_stack)
        self.assertGreater(r.functions['main'].spills, 0)


if __name__ == '__main__':
    unittest.main()
