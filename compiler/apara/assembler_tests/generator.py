"""Random mcode programs that keep every rule of the language, for the
comparison with the reference assembler and for the disassembler's tests."""

INTEGERS = ['$i4', '$i8', '$i16', '$i32', '$i64', '$u4', '$u8', '$u16', '$u32', '$u64']
FLOATS = ['$f4', '$f8', '$f16', '$f32', '$f64']
VECTORS = ['$v' + e + w for e in 'uif' for w in ('4', '8', '16', '32')]
WIDE = ['$u128', '$u256']
CONDITIONS = ['==', '>', '<', '>=', '<=', '!=']

ALU = ['+', '-', '*', '/', '|', '&', '^', '~|', '~&', '~^', '<<', '>>']
PACKS = [(128, 64), (64, 64), (64, 32), (32, 32), (32, 16), (16, 8), (8, 4), (4, 4), (2, 1)]

# The kinds of instruction, by how often they are drawn. 'cmov' is separate:
# the reference's mcode_align cannot print one that mcode_assemble reads.
ALL = ['alu'] * 3 + ['mem'] * 3 + ['valu', 'dot', 'fsqrt', 'vreduce', 'cast', 'pack', 'set', 'slice',
                                   'null', 'halt', 'control']


def bits(t):
    return int(''.join(c for c in t if c.isdigit()))


class NoRegister(Exception):
    """No free register to write in this bundle."""


class Bundle:
    def __init__(self, rnd, labels):
        self.rnd, self.labels = rnd, labels
        self.written = set()
        self.count = {'divide': 0, 'memory': 0, 'control': 0}

    def write(self, n=1):
        """The first of n registers no instruction of the bundle writes yet."""
        for _ in range(50):
            r = self.rnd.randrange(33 - n)
            group = set(range(r, r + n)) - {0}
            if not group & self.written:
                self.written |= group
                return r
        raise NoRegister

    def read(self, n=1):
        return self.rnd.randrange(33 - n)

    def step(self, low, high):
        """An optional increment of a register: (register, text)."""
        n = self.rnd.randint(low, high)
        if n == 0 or self.rnd.random() < 0.4:
            return self.read(), ''
        return self.write(), ' %s%d' % ('++' if n > 0 else '--', abs(n))

    def instruction(self, kind):
        """(text, the limited class it belongs to, or None)"""
        rnd = self.rnd
        if kind in ('null', 'halt'):
            return '$' + kind, None
        if kind == 'alu':
            t = rnd.choice(INTEGERS + FLOATS)
            op = rnd.choice(ALU[:4] if t in FLOATS else ALU)
            last = '$r%d' % self.read() if rnd.random() < 0.5 else str(rnd.choice([-512, 511, 0, -1, rnd.randint(-512, 511)]))
            return '%s $r%d (%s) $r%d %s' % (op, self.write(), t, self.read(), last), 'divide' if op == '/' else None
        if kind == 'valu':
            return '$v %s $r%d (%s) $r%d $r%d%s' % (rnd.choice('+-*'), self.write(), rnd.choice(VECTORS), self.read(),
                                                   self.read(), rnd.choice(['', ' $replicate'])), None
        if kind == 'dot':
            return '$dot %s$r%d (%s) $r%d $r%d' % (rnd.choice(['', '$accumulate ']), self.write(),
                                                  rnd.choice(VECTORS + INTEGERS + FLOATS), self.read(), self.read()), None
        if kind == 'fsqrt':
            return '$fsqrt $r%d (%s) $r%d' % (self.write(), rnd.choice(['$f32', '$f64']), self.read()), 'divide'
        if kind == 'vreduce':  # the reference has only these two
            t = rnd.choice(VECTORS)
            return '$vreduce %s $r%d (%s) $r%d' % (rnd.choice('+*') if bits(t) == 32 else '+', self.write(), t, self.read()), None
        if kind == 'cast':
            if rnd.random() < 0.5:
                to, source = rnd.choice(INTEGERS + FLOATS), rnd.choice(INTEGERS + FLOATS)
                return '$cast (%s) $r%d (%s) $r%d' % (to, self.write(), source, self.read()), None
            source = rnd.choice(VECTORS)
            to = rnd.choice([t for t in VECTORS if bits(source) / 2 <= bits(t) <= bits(source) * 2])
            return '$cast (%s) $r%d (%s) $r%d' % (to, self.write(2 if bits(to) > bits(source) else 1), source,
                                                 self.read(2 if bits(to) < bits(source) else 1)), None
        if kind == 'pack':
            p, w = rnd.choice(PACKS)
            return '$pack %d $r%d %d $r%d' % (p, self.write(max(1, p // 64)), w, self.read(p // w)), None
        if kind == 'set':
            v = rnd.choice([str(rnd.randint(-32768, 65535)), '_h%x' % rnd.getrandbits(16), '_h%04X' % rnd.getrandbits(16)])
            return '$set $r%d %d %s' % (self.write(), rnd.randrange(8), v), None
        if kind == 'slice':
            low = rnd.randrange(64)
            return '$slice $r%d %d %d $r%d' % (self.write(), rnd.randint(low, 63), low, self.read()), None
        if kind == 'cmov':
            t = rnd.choice(INTEGERS + FLOATS)
            r, step = self.step(-2, 1) if t in INTEGERS else (self.read(), '')
            if not step:
                self.written |= {r} - {0}   # the reference counts it as written
            return '$cmov (%s) $r%d %s%s $r%d $r%d' % (t, self.read(), rnd.choice(CONDITIONS), step, self.write(), r), None
        if kind == 'mem':
            t = rnd.choice([t for t in INTEGERS + FLOATS + VECTORS + WIDE if bits(t) >= 8])
            n = max(1, bits(t) // 64)
            if rnd.random() < 0.5:
                address = '[$r%d + $r%d%s]' % ((self.read(),) + self.step(-16, 15))
            else:
                address = '[$r%d + %d]' % (self.read(), rnd.randint(-512, 511))
            if rnd.random() < 0.6:
                return '$ld (%s) $r%d %s' % (t, self.write(n), address), 'memory'
            return '$st (%s) %s $r%d' % (t, address, self.read(n)), 'memory'
        assert kind == 'control'
        x = rnd.random()
        if x < 0.6:
            t = rnd.choice(INTEGERS + FLOATS)
            r, step = self.step(-2, 1) if t in INTEGERS else (self.read(), '')
            return '? (%s) $r%d %s%s $goto %s' % (t, r, rnd.choice(CONDITIONS), step, rnd.choice(self.labels)), 'control'
        return rnd.choice(['$call ' + rnd.choice(self.labels), '$call $r%d' % self.read(), '$return']), 'control'

    def add(self, kinds):
        """One more instruction, or None if the bundle has no room for the
        one drawn."""
        saved = set(self.written)
        try:
            text, limited = self.instruction(self.rnd.choice(kinds))
        except NoRegister:
            text, limited = None, None
        if text is None or (limited and self.count[limited] >= (4 if limited == 'memory' else 1)):
            self.written = saved
            return None
        if limited:
            self.count[limited] += 1
        return text


def program(rnd, bundles, kinds=ALL, largest=8):
    """`bundles` labelled bundles of 1 to `largest` instructions."""
    labels = ['L%d%s' % (i, rnd.choice(['', '_x', '.b'])) for i in range(bundles)]
    out = []
    for label in labels:
        b, instructions, size = Bundle(rnd, labels), [], rnd.randint(1, largest)
        while len(instructions) < size:
            text = b.add(kinds)
            if text:
                instructions.append(text)
        out.append('%s:\n    || %s ;' % (label, '\n       '.join(instructions)))
    return '\n'.join(out) + '\n'
