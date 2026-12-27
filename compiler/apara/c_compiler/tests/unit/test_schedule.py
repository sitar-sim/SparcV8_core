"""The scheduler: what may share a bundle, and what is packed."""
import unittest

from support import CompilerTest, bundles_of, compile_ok


class Schedule(CompilerTest):
    def test_scheduler_moves_independent_work_together(self):
        # two independent chains, written one after the other, end up interleaved
        r = compile_ok('int64_t o[2]; void main(void) { int64_t a = o[0]; a = a * 3; a = a + 1; '
                       'int64_t b = o[1]; b = b * 5; b = b + 2; o[0] = a; o[1] = b; }')
        self.assertTrue(any(b.count('LOAD') == 2 for b in bundles_of(r)))
        self.assertTrue(any(b.count('MUL') == 2 for b in bundles_of(r)))

    def test_report(self):
        r = compile_ok('int64_t A[8]; int64_t o; void main(void) { int64_t s = 0; '
                       '__unroll(2) for (int64_t i = 0; i < 8; i++) s += A[i]; o = s; }')
        self.assertIn('main (entry', r.report)
        self.assertIn('(unrolled by 2)', r.report)
        self.assertIn('bundles closed by', r.report)


if __name__ == '__main__':
    unittest.main()
