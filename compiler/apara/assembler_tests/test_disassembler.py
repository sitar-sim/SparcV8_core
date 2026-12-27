"""The disassembler: what the assembler wrote comes back to the same words,
and anything else is reported."""
import random
import unittest

import generator
from support import mcode


def problem(object_words):
    return mcode.disassembly_problem(object_words, mcode.disassemble(object_words))


class RoundTrip(unittest.TestCase):
    def test_random_programs(self):
        for seed in range(60):
            rnd = random.Random(seed)
            source = generator.program(rnd, rnd.randint(1, 40), generator.ALL + ['cmov', 'cmov'])
            self.assertIsNone(problem(mcode.object_words(mcode.assemble(source)[0])), 'seed %d' % seed)

    def test_backward_call_and_odd_branch(self):
        source = 'f: || $return ; || $call f ; || ? ($i64) $r1 == $goto c ; || $halt ; c: || $halt ;'
        w = mcode.object_words(mcode.assemble(source)[0])
        text = mcode.disassemble(w)
        self.assertIsNone(mcode.disassembly_problem(w, text))
        self.assertIn('$call L_0', text)
        self.assertIn('? ($i64) $r1 ==', text)


class OtherObjects(unittest.TestCase):
    def test_words_without_a_text_keep_their_place(self):
        # an unused opcode, a branch that is always taken, a vector divide
        for bad in (0x7c000000, 0x09000001, 0x1f5ec169):
            w = [(0, 0xe8000000), (1, 0x80000000 | bad), (2, 0xec000000)]
            text = mcode.disassemble(w)
            self.assertIn('no mcode form', text)
            again = mcode.object_words(mcode.assemble(text)[0])
            self.assertEqual([a for a, _ in again], [0, 1, 2])
            self.assertEqual(again[2], w[2])
            self.assertIn('word 0x1 is %08x' % w[1][1], problem(w))

    def test_words_that_change_are_reported(self):
        self.assertIn('word 0x0', problem([(0, 0x80000000)]))                    # NOP comes back as $null
        self.assertIn('nothing', problem([(0, 0xec000000), (4, 0xec000000)]))    # a gap
        self.assertIsNotNone(problem([(0, 0xe8000000), (1, 0x6c000000), (2, 0xec000000),
                                      (8, 0x89000000 | (0xff9 << 5) | (1 << 19))]))  # a branch into a bundle

    def test_cast_named_by_element_type(self):
        # destination code $i16, source $vi8: the engine runs it as a vector cast
        self.assertIn('$cast ($vi16) $r4 ($vi8) $r6', mcode.disassemble([(0, 0xc8446806)]))

    def test_object_file_errors(self):
        for text, fragment in (('0: ec000000\n0: ec000000\n', 'given twice'),
                               ('1000: ec000000\n', 'beyond IMEM'),
                               ('0: 1ec000000\n', 'wider than 32 bits'),
                               ('ec000000\n', 'expected')):
            with self.assertRaises(mcode.AsmError) as e:
                mcode.read_object(text)
            self.assertIn(fragment, e.exception.message)
