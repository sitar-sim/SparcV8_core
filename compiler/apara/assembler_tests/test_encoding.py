"""Encoding, lanes, padding and labels, against words the APARA reference
assembler (mcode_align, mcode_assemble) produced."""
import glob
import os
import unittest

import support
from support import mcode, words


class Encoding(unittest.TestCase):
    def test_single_instructions(self):
        cases = [
            ('$set $r1 0 1', 0xd4010001),
            ('$set $r1 0 -1', 0xd401ffff),
            ('+ $r1 ($i8) $r0 8', 0x90210408),
            ('$pack 64 $r8 32 $r0', 0xe0086a00),
            ('$slice $r20 31 15 $r8', 0xe5f49e08),
            ('$cast ($vi16) $r4 ($vi8) $r6', 0xcb646806),
            ('$cmov ($i64) $r1 > $r2 $r3', 0xdc820a03),
            ('$cmov ($i64) $r1 > --1 $r2 $r3', 0xdc820ac3),
            ('$halt', 0xec000000),
        ]
        for text, expected in cases:
            self.assertEqual(words('|| %s ;' % text), [expected], text)

    def test_programs_of_the_reference(self):
        """Random programs, with the words the reference gave for them."""
        paths = sorted(glob.glob(os.path.join(support.HERE, 'reference_words', '*.mcode')))
        self.assertTrue(paths)
        for path in paths:
            with open(path[:-len('.mcode')] + '.obj') as f:
                expected = mcode.read_object(f.read())
            got = mcode.object_words(mcode.assemble(mcode.read_source(path))[0])
            self.assertEqual(got, expected, os.path.basename(path))

    def test_lanes(self):
        # a store goes to lane 4, the branch to lane 0, the rest fill in order
        ins = mcode.assemble('l: || + $r1 ($i64) $r1 1  $st ($i64) [$r0 + 0] $r1  '
                             '? ($i64) $r1 == $goto l ;')[0][0].instructions
        self.assertEqual([i.op for i in ins],
                         ['BRANCH', 'ADD', 'NULL', 'NULL', 'STORE', 'NULL', 'NULL', 'NULL'])

    def test_padding(self):
        bundles = mcode.assemble('|| $null ; || $halt $ld ($i64) $r1 [$r0 + 0] ;')[0]
        self.assertEqual([(b.address, len(b.instructions)) for b in bundles],
                         [(0, 1), (1, 1), (2, 2), (4, 4), (8, 8)])

    def test_branch_offset_is_from_its_own_lane(self):
        bundles = mcode.assemble('top: || $null ; || $null $null ? ($i64) $r1 == $goto top ;')[0]
        branch = [i for b in bundles for i in b.instructions if i.op == 'BRANCH'][0]
        self.assertEqual(branch.jump, -8)  # top = 0, the branch is at 8 + lane 0

    def test_farthest_branches(self):
        def program(n):   # the branch is at word n, and its target at 0
            return 'a: ' + '|| $halt ; ' * n + '|| ? ($i64) $r1 == $goto a ;'
        self.assertEqual(support.branch(program(2048)).jump, -2048)
        support.fails(self, program(2056), 'too far')


class Names(unittest.TestCase):
    def test_labels(self):
        # "_h12" is a number after $set, and a name as a label
        for name in ('f', '_f', '__f', '_h12', '_h12z', 'a.b_c', 'L1'):
            source = '%s: || $set $r1 0 _h12 ; || $call %s ;' % (name, name)
            w = words(source)
            self.assertEqual(w[0], 0xd4010012, name)
            self.assertEqual(w[8], 0x87fffff8, name)

    def test_pads_do_not_take_a_name_of_the_program(self):
        source = 'pad_1__0: || $halt ; || $null $null ; || ? ($i64) $r0 == $goto pad_1__0 ;'
        bundles = mcode.assemble(source)[0]
        self.assertEqual(support.branch(source).jump, -8)
        names = [b.label for b in bundles if b.label]
        self.assertEqual(len(names), len(set(names)), names)
        self.assertEqual(words(mcode.format_source(bundles)), words(source))
