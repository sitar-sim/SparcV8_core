"""Code generation: instructions on virtual registers."""
import unittest

from support import CompilerTest, compile_ok, mcode


class Codegen(CompilerTest):
    def test_O0_one_instruction_per_bundle(self):
        src = 'int64_t r; void main(void) { int64_t a = 1; int64_t b = 2; r = a + b; }'
        b0 = mcode.assemble(compile_ok(src, optimize=0).mcode)[0]
        b1 = mcode.assemble(compile_ok(src, optimize=1).mcode)[0]
        self.assertTrue(all(sum(i.op != 'NULL' for i in b.instructions) <= 1 for b in b0))
        self.assertLess(len(b1), len(b0))

    def test_large_constants_leave_the_loop(self):
        r = compile_ok('int64_t A[8] __bank(1); int64_t o; void main(void) { int64_t s = 0; '
                       'for (int64_t i = 0; i < 8; i++) s += A[i]; o = s; }')
        loop = r.mcode[r.mcode.index('_loop:'):r.mcode.index('_next:')]
        self.assertNotIn('$set', loop)


if __name__ == '__main__':
    unittest.main()
