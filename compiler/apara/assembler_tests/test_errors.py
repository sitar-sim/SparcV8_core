"""Programs the assembler must reject. The reference assembler accepts most
of them, silently or with a message that does not stop it."""
import unittest

from support import fails, words

HALT = ' || $halt ;'   # so that the error is not in the last bundle


class Errors(unittest.TestCase):
    def check(self, *cases):
        for body, fragment in cases:
            fails(self, 'x: || %s ;%s' % (body, HALT), fragment)

    def test_ranges(self):
        self.check(('+ $r40 ($i64) $r0 1', 'no register'),
                   ('+ $r1 ($i64) $r0 512', 'out of range'),
                   ('+ $r1 ($i64) $r0 -513', 'out of range'),
                   ('+ $r1 ($i64) $r0 4294967297', 'out of range'),
                   ('$set $r1 0 65536', 'out of range'),
                   ('$set $r1 0 _h12345', 'out of range'),
                   ('$set $r1 8 1', 'out of range'),
                   ('$slice $r1 64 0 $r2', 'a slice needs'),
                   ('$slice $r1 3 8 $r2', 'a slice needs'),
                   ('? ($i64) $r1 > ++2 $goto x', 'out of range'),
                   ('$ld ($i64) $r1 [$r2 + $r3 ++16]', 'out of range'))

    def test_labels(self):
        self.check(('? ($i64) $r1 == $goto nowhere', 'undefined label'),
                   ('$call nowhere', 'undefined label'))
        fails(self, 'a: || $null ; a: || $null ;', 'defined twice')

    def test_bundles(self):
        self.check(('+ $r1 ($i64) $r0 1  - $r1 ($i64) $r0 1', 'written twice'),
                   ('$ld ($i64) $r3 [$r1 + $r3 ++1]', 'written twice'),
                   ('$ld ($i64) $r3 [$r1 + $r5 ++1]  $ld ($i64) $r4 [$r2 + $r5 ++1]', 'written twice'),
                   ('$cast ($vi16) $r4 ($vi8) $r6  $set $r5 0 1', 'written twice'),
                   ('$pack 128 $r4 64 $r6  $set $r5 0 1', 'written twice'),
                   ('$return  $call $r1', 'at most one branch'),
                   ('/ $r1 ($i64) $r2 $r3  / $r4 ($i64) $r2 $r3', 'at most one divide'),
                   (' '.join('$ld ($i64) $r%d [$r0 + 0]' % r for r in range(1, 6)), 'at most 4 loads'),
                   (' '.join('$set $r%d 0 1' % r for r in range(1, 10)), 'at most 8'))

    def test_types(self):
        self.check(('$fsqrt $r1 ($f16) $r2', '$fsqrt takes'),
                   ('$cast ($vi32) $r1 ($vi8) $r2', 'one step'),
                   ('| $r1 ($f32) $r2 $r3', 'floats have only'),
                   ('+ $r1 ($u128) $r2 $r3', 'wider than a register'),
                   ('? ($f32) $r1 == ++1 $goto x', 'no increment'),
                   ('? ($vi8) $r1 == $goto x', 'tests a scalar'),
                   ('$ld ($i4) $r1 [$r0 + 0]', 'at least 8 bits'))

    def test_cast_names_the_missing_v(self):
        self.check(('$cast ($i16) $r4 ($vi8) $r6', 'write ($vi16)'))

    def test_register_groups(self):
        """An instruction on several registers must not run past $r31."""
        self.check(('$ld ($u256) $r29 [$r0 + 0]', 'past $r31'),
                   ('$st ($u128) [$r0 + 0] $r31', 'past $r31'),
                   ('$cast ($vi16) $r31 ($vi8) $r6', 'past $r31'),
                   ('$cast ($vi8) $r6 ($vi16) $r31', 'past $r31'),
                   ('$pack 128 $r31 64 $r2', 'past $r31'),
                   ('$pack 256 $r29 64 $r2', 'past $r31'),
                   ('$pack 64 $r2 8 $r25', 'past $r31'),
                   ('$pack 256 $r8 4 $r0', 'reads 64 registers'),
                   ('$pack 64 $r8 1 $r0', 'reads 64 registers'))
        # the last ones that fit
        for text in ('$ld ($u256) $r28 [$r0 + 0]', '$st ($u128) [$r0 + 0] $r30',
                     '$cast ($vi16) $r30 ($vi8) $r6', '$cast ($vi8) $r6 ($vi16) $r30',
                     '$pack 128 $r30 64 $r2', '$pack 256 $r28 64 $r2', '$pack 64 $r2 8 $r24',
                     '$pack 256 $r8 8 $r0'):
            words('|| %s ;' % text)

    def test_syntax(self):
        fails(self, '|| + $r1 ($i64) $r2 $r3', 'not closed')
        fails(self, '|| ;' + HALT, 'empty bundle')
        fails(self, '|| + $r1 ($i64) $r2 @ 5 ;' + HALT, 'unexpected character')
        fails(self, '|| $halt ; end:', 'end of file')

    def test_program_size(self):
        self.assertEqual(len(words('|| $halt ;' * 4096)), 4096)
        fails(self, '|| $halt ;' * 4097, 'needs 4097 IMEM words')
