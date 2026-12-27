"""The scheduler: what may share a bundle, what must stay in order, and
that independent work is packed. The rule numbers (R1, ...) are those of
the design document's first chapter."""
import re
import unittest

from support import CompilerTest, apcc, bundles_of, compile_ok, mcode
from checkers import interpreter


def ins(text, region=None):
    """One instruction for the scheduler, as the code generator makes it."""
    i = mcode.Parser(mcode.tokenize('|| ' + text + ' ;')).program()[0].instructions[0]
    kind = {'LOAD': 'mem', 'STORE': 'store', 'DIV': 'div', 'FSQRT': 'div', 'BRANCH': 'ctl', 'CALL': 'ctl',
            'RETURN': 'ctl', 'HALT': 'ctl'}.get(i.op, 'alu')
    x = apcc.Ins(text, interpreter.writes(i), interpreter.reads(i), kind)
    x.region = region
    return x


def placed(*instructions):
    """Schedules one basic block. Returns each instruction's bundle, and
    the bundles as lists of texts."""
    code = [x if isinstance(x, apcc.Ins) else ins(x) for x in instructions]
    bundles, _ = apcc.schedule_block([apcc.Node_([x], n) for n, x in enumerate(code)])
    where = {id(m): b for b, nodes in enumerate(bundles) for node in nodes for m in node.members}
    return [where[id(x)] for x in code], [[m.text for node in nodes for m in node.members] for nodes in bundles]


class RegisterOrder(CompilerTest):
    def test_a_read_is_in_a_later_bundle_than_the_write(self):
        # R1: in one bundle, the read would get the old value
        at, _ = placed('+ $r1 ($i64) $r0 5', '+ $r2 ($i64) $r1 1')
        self.assertLess(at[0], at[1])

    def test_a_write_may_share_the_bundle_of_an_earlier_read(self):
        # R1 again: the read gets the old value, as it should
        at, _ = placed('+ $r2 ($i64) $r1 1', '+ $r1 ($i64) $r0 5')
        self.assertEqual(at, [0, 0])

    def test_a_write_is_not_before_an_earlier_read(self):
        # the read waits for the load, and the write of $r1 must not overtake it
        at, _ = placed('$ld ($i64) $r3 [$r0 + 0]', '+ $r2 ($i64) $r3 $r1', '+ $r1 ($i64) $r0 5')
        self.assertLess(at[0], at[1])
        self.assertGreaterEqual(at[2], at[1])

    def test_two_writes_stay_in_order(self):
        # R2: one writer in a bundle. The load waits for its address, and the
        # second write of $r1 must still come after it
        at, _ = placed('+ $r4 ($i64) $r0 8', '$ld ($i64) $r1 [$r4 + 0]', '+ $r1 ($i64) $r0 5')
        self.assertLess(at[1], at[2])

    def test_an_accumulation_is_a_chain(self):
        at, _ = placed(*['$dot $accumulate $r1 ($vi8) $r2 $r3'] * 3)
        self.assertEqual(at, [0, 1, 2])

    def test_a_stepping_access_writes_its_offset(self):
        at, _ = placed('$ld ($i64) $r2 [$r1 + $r3 ++1]', '$ld ($i64) $r4 [$r1 + $r3 ++1]')
        self.assertLess(at[0], at[1])

    def test_a_wide_load_writes_all_its_registers(self):
        x = ins('$ld ($u256) $r4 [$r0 + 0]')
        self.assertEqual(x.dst, {4, 5, 6, 7})
        at, _ = placed(x, '+ $r1 ($i64) $r7 1')
        self.assertLess(at[0], at[1])


class MemoryOrder(CompilerTest):
    """Two accesses, of which the first has to wait for its address. The
    second can overtake it only if the two cannot touch the same bytes."""

    A, B = ('g', 'A', None), ('g', 'B', None)
    PAIRS = [
        # first region, second region, may they touch the same bytes?
        ('the same bytes', ('g', 'A', (0, 8)), ('g', 'A', (0, 8)), True),
        ('bytes that overlap', ('g', 'A', (0, 8)), ('g', 'A', (4, 8)), True),
        ('neighbouring elements', ('g', 'A', (0, 8)), ('g', 'A', (8, 16)), False),
        ('an unknown element and a known one', A, ('g', 'A', (8, 16)), True),
        ('two unknown elements', A, A, True),
        ('two arrays', A, B, False),
        ('an address from a pointer, and an array', None, A, True),
        ('two addresses from pointers', None, None, True),
        ('a local array and a global one', ('l', 't', None), A, False),
        ('two local arrays', ('l', 't', None), ('l', 'u', None), False),
        ('one local array', ('l', 't', None), ('l', 't', None), True),
        ('a pointer and a local array', None, ('l', 't', None), True),
        ('one frame slot', ('s', 8, None), ('s', 8, None), True),
        ('two frame slots', ('s', 8, None), ('s', 16, None), False),
        ('a frame slot and a pointer', ('s', 8, None), None, False),
        ('a frame slot and a local array', ('s', 8, None), ('l', 't', None), False),
    ]
    LOAD, STORE = '$ld ($i64) $r%d [$r%d + 0]', '$st ($i64) [$r%d + 0] $r%d'

    def order(self, first, second, a, b):
        """The bundles of the two accesses."""
        x = ins(self.LOAD % (10, 5) if first == 'load' else self.STORE % (5, 10), a)
        y = ins(self.LOAD % (11, 6) if second == 'load' else self.STORE % (6, 11), b)
        at, bundles = placed('+ $r5 ($i64) $r7 8', x, y)
        slot = {t: k for bundle in bundles for k, t in enumerate(bundle)}
        return (at[1], slot[x.text]), (at[2], slot[y.text])

    def test_every_pair(self):
        for what, a, b, overlap in self.PAIRS:
            for first, second in (('store', 'load'), ('load', 'store'), ('store', 'store')):
                for p, q in ((a, b), (b, a)):
                    x, y = self.order(first, second, p, q)
                    with self.subTest('%s then %s: %s' % (first, second, what)):
                        # R4: in one bundle, the slots give the order
                        self.assertEqual(x < y, overlap)

    def test_two_loads_need_no_order(self):
        x, y = self.order('load', 'load', self.A, self.A)
        self.assertGreater(x, y)

    def test_a_store_and_a_load_may_share_a_bundle_in_order(self):
        # R4: the load is in a later slot, so it gets the stored value
        at, bundles = placed(ins('$st ($i64) [$r5 + 0] $r1', self.A), ins('$ld ($i64) $r2 [$r6 + 0]', self.A))
        self.assertEqual(at, [0, 0])
        self.assertTrue(bundles[0][0].startswith('$st'))


class Bundles(CompilerTest):
    """What a bundle holds, and that it is filled."""

    def test_eight_slots(self):       # R3
        at, bundles = placed(*['+ $r%d ($i64) $r0 %d' % (r, r) for r in range(1, 18)])
        self.assertEqual([len(b) for b in bundles], [8, 8, 1])

    def test_four_memory_operations(self):    # R4
        at, bundles = placed(*['$ld ($i64) $r%d [$r0 + %d]' % (r, 8 * r) for r in range(1, 10)])
        self.assertEqual([len(b) for b in bundles], [4, 4, 1])

    def test_memory_operations_leave_slots_for_others(self):
        loads = ['$ld ($i64) $r%d [$r0 + %d]' % (r, 8 * r) for r in range(1, 5)]
        adds = ['+ $r%d ($i64) $r0 1' % r for r in range(5, 9)]
        self.assertEqual(set(placed(*loads + adds)[0]), {0})

    def test_one_divide(self):        # R5
        at, _ = placed('/ $r1 ($i64) $r5 $r6', '/ $r2 ($i64) $r5 $r7', '$fsqrt $r3 ($f64) $r8')
        self.assertEqual(sorted(at), [0, 1, 2])

    def test_the_control_transfer_goes_last(self):    # R6
        at, bundles = placed('$ld ($i64) $r2 [$r1 + 0]', '+ $r3 ($i64) $r2 1', '? ($i64) $r4 > $goto L')
        self.assertEqual(at[2], max(at))
        self.assertEqual(bundles[-1][-1], '? ($i64) $r4 > $goto L')

    def test_a_branch_waits_for_its_condition(self):
        at, _ = placed('- $r4 ($i64) $r1 $r2', '? ($i64) $r4 > $goto L')
        self.assertLess(at[0], at[1])

    def test_a_call_shares_the_bundle_that_sets_its_arguments(self):
        # R6: the callee runs after the whole bundle
        at, _ = placed('+ $r1 ($i64) $r5 1', '$call f')
        self.assertEqual(at, [0, 0])

    def test_the_longest_chain_goes_first(self):
        # nine instructions are ready, and the bundle takes the one that others wait for
        at, _ = placed(*['+ $r%d ($i64) $r0 1' % r for r in range(1, 9)] +
                       ['+ $r9 ($i64) $r0 1', '* $r10 ($i64) $r9 $r9', '* $r11 ($i64) $r10 $r10'])
        self.assertEqual(at[8], 0)

    def test_independent_work_moves_together(self):
        # two independent chains, written one after the other, end up interleaved
        r = compile_ok('int64_t o[2]; void main(void) { int64_t a = o[0]; a = a * 3; a = a + 1; '
                       'int64_t b = o[1]; b = b * 5; b = b + 2; o[0] = a; o[1] = b; }')
        self.assertTrue(any(b.count('LOAD') == 2 for b in bundles_of(r)))
        self.assertTrue(any(b.count('MUL') == 2 for b in bundles_of(r)))

    def test_a_bundle_is_widened_to_fill_a_gap(self):
        # R3: a bundle starts at a multiple of its size. The add's bundle, of
        # one instruction, is followed by a store's, of eight
        r = compile_ok('int64_t o[4]; void main(void) { o[1] = o[0] + 1; }')
        bundles = mcode.assemble(r.mcode)[0]
        self.assertEqual([(b.address, len(b.instructions), b.pad) for b in bundles],
                         [(0, 8, False), (8, 8, False), (16, 8, False)])


class Boundaries(CompilerTest):
    """Nothing crosses a label, a control transfer, or inline mcode."""

    def test_labels(self):
        r = compile_ok('int64_t o[2]; int64_t n; void main(void) { if (n) o[0] = 1; o[1] = 2; }')
        text = r.mcode[r.mcode.index('_else:'):]
        self.assertIn('[$r0 + 8]', text)       # o[1] = 2 stays after the if
        self.results('int64_t o[2]; int64_t n; void main(void) { if (n) o[0] = 1; o[1] = 2; }', o=[0, 2])

    def test_calls(self):
        # f reads what is stored before the call, and changes what is read after it
        self.results('int64_t g = 1; int64_t o[2]; int64_t f(void) { int64_t x = g; g = 9; return x; } '
                     'void main(void) { g = 5; o[0] = f(); o[1] = g; }', o=[5, 9])

    def test_inline_mcode(self):
        src = 'int64_t g[2]; int64_t o; void main(void) { int64_t a = 3; g[0] = a; ' \
              '__asm__("$ld ($i64) %a [$r0 + 0]"); __asm__("$st ($i64) [$r0 + 8] %a"); g[0] = 7; o = g[1]; }'
        self.results(src, g=[7, 3], o=3)

    def test_inline_mcode_is_kept_as_written(self):
        r = compile_ok('int64_t o; void main(void) { int64_t a = 1, b = 2; '
                       '__asm__("|| + %a ($i64) %b $r0  + %b ($i64) %a $r0 ;"); o = a * 10 + b; }')
        self.assertTrue(any(b == ['ADD', 'ADD'] for b in bundles_of(r)))
        self.results('int64_t o; void main(void) { int64_t a = 1, b = 2; '
                     '__asm__("|| + %a ($i64) %b $r0  + %b ($i64) %a $r0 ;"); o = a * 10 + b; }', o=21)   # a swap


class Programs(CompilerTest):
    """Memory order, in programs whose results show it."""

    def test_an_index_from_memory_may_be_any_element(self):
        self.results('int64_t A[4]; int64_t B[4] = {3, 2, 1, 0}; int64_t r; '
                     'void main(void) { A[B[3]] = 50; r = A[0]; }', r=50)

    def test_a_histogram(self):
        # each update must see the one before it, also through H[img[i]]
        self.results('int64_t H[4]; int64_t img[8] = {2, 2, 2, 1, 1, 3, 2, 3}; void main(void) { '
                     '__unroll(4) for (int64_t i = 0; i < 8; i++) H[img[i]] += 1; }', H=[0, 2, 4, 2])

    def test_a_shift_within_an_array(self):
        self.results('int64_t A[6] = {1, 2, 3, 4, 5, 6}; void main(void) { '
                     '__unroll(5) for (int64_t i = 0; i < 5; i++) A[i + 1] = A[i]; }', A=[1] * 6)

    def test_one_array_through_two_parameters(self):
        self.results('int64_t A[4] = {1, 2, 3, 4}; int64_t r; int64_t f(int64_t p, int64_t q) { '
                     '__st64(p, 9); int64_t x = __ld64(q); __st64(q, 5); return x; } '
                     'void main(void) { r = f((int64_t) &A[1], (int64_t) &A[1]); }', r=9, A=[1, 5, 3, 4])

    def test_parts_of_a_word(self):
        self.results('int8_t A[8]; int64_t r; void main(void) { A[0] = 1; A[7] = 2; r = __ld64(&A[0]); '
                     'A[0] = 3; }', r=(1 << 56) + 2, A=[3, 0, 0, 0, 0, 0, 0, 2])

    def test_a_wide_load_after_a_store_into_it(self):
        self.results('int64_t A[4] __align(32) = {1, 2, 3, 4}; int64_t r; void main(void) { int64_t a, b, c, d; '
                     'A[2] = 30; __ld256(&A[0], a, b, c, d); A[3] = 40; r = a + b + c + d; }', r=37)

    def test_a_local_array_through_its_address(self):
        self.results('int64_t r; void set(int64_t p) { __st64(p, 8); } void main(void) { int64_t t[2]; '
                     't[0] = 1; t[1] = 2; set((int64_t) &t[1]); r = t[0] * 10 + t[1]; }', r=18)

    def test_the_report_counts_a_functions_own_registers(self):
        r = compile_ok('int64_t r; int64_t f(int64_t n) { return n < 2 ? n : f(n - 1) + n; } void main(void) { r = f(5); }')
        n = int(re.search(r'^f \(.*?: (\d+) registers', r.report, re.M).group(1))
        self.assertLess(n, 10)   # not all those the call may write

    def test_report(self):
        r = compile_ok('int64_t A[8]; int64_t o; void main(void) { int64_t s = 0; '
                       '__unroll(2) for (int64_t i = 0; i < 8; i++) s += A[i]; o = s; }')
        self.assertIn('main (entry', r.report)
        self.assertIn('(unrolled by 2)', r.report)
        self.assertIn('bundles closed by', r.report)


if __name__ == '__main__':
    unittest.main()
