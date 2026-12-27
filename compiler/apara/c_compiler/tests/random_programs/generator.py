"""Random C programs for the compiler, from a seed.

A program is only useful if C says exactly what it must do, and if this
compiler promises to do the same. So the generator keeps to these rules:
- integer arithmetic is on 64-bit operands (narrower values are cast to
  int64_t, literals have an L), since the compiler computes in 64 bits;
- shift counts, array indices and divisors are masked into range, and the
  operands of comparisons are masked, so that they never differ by 2^63;
- functions are called only as whole statements, and an expression with a
  side effect does not use what it changes, since C leaves such orders open;
- floats stay far from overflow, and are cast to integers only when small;
- all loops end, and recursion has a counter.
Its results are in global variables. Arrays that __ld64 reads hold
int64_t elements, or are used element-wise only, since the host's byte
order differs from the engine's.
"""
import random

NARROW = ['int8_t', 'uint8_t', 'int16_t', 'uint16_t', 'int32_t', 'uint32_t']
INTEGER = NARROW + ['int64_t'] * 4 + ['uint64_t'] * 2


class Generator:
    def __init__(self, seed):
        self.r = random.Random(seed)
        r = self.r
        self.size = r.choice([1, 1, 2, 4])       # how long blocks are: 4 needs more registers than there are
        self.count = 0
        self.floats = r.random() < 0.4
        self.directives = r.random() < 0.5
        self.functions = []                      # (name, number of parameters)
        self.scalars = ['g%d' % i for i in range(r.randint(2, 5))]
        self.arrays = ['a%d' % i for i in range(3)]
        self.local_arrays = []
        self.counters = []                       # loop variables, 0 to 6

    def new(self):
        self.count += 1
        return 'v%d' % self.count

    # -- expressions ---------------------------------------------------------

    def literal(self):
        r = self.r
        return '%dL' % r.choice([r.randint(-9, 9), r.randint(-600, 600), r.randint(-(1 << 40), 1 << 40)])

    def element(self, V, depth):
        r = self.r
        c = r.random()
        index = lambda n: '(%s) & %d' % (self.integer(V, depth), n - 1)
        if self.counters and r.random() < 0.3:   # a plain variable, whose scaled value is kept
            v = r.choice(self.counters)
            return r.choice(['%s[%s]' % (r.choice(self.arrays), v), '%s[%s + %d]' % (r.choice(self.arrays), v, r.randint(1, 8)),
                             'm[%s & 3][%s]' % (v, r.randint(0, 3))])
        if self.local_arrays and c < 0.3:
            return '%s[%s]' % (r.choice(self.local_arrays), index(8))
        if c < 0.4:
            return 'm[%s][%s]' % (index(4), index(4))
        return '%s[%s]' % (r.choice(self.arrays), index(16))

    def integer(self, V, depth):
        """An expression with a 64-bit integer type."""
        r = self.r
        c = r.random()
        if depth <= 0 or c < 0.18:
            c = r.random()
            if V and c < 0.6:
                return '(int64_t) ' + v if (v := r.choice(V)).startswith('n') else v
            if c < 0.72:
                return '(int64_t) ' + r.choice(self.scalars)
            if c < 0.86 and depth > 0:
                return '(int64_t) ' + self.element(V, depth - 1)
            return self.literal()
        a, b = self.integer(V, depth - 1), self.integer(V, depth - 1)
        if c < 0.55:
            return '(%s %s %s)' % (a, r.choice('+-*&|^+-'), b)
        if c < 0.63:
            return '(%s %s (%s & 63))' % (a, r.choice(['<<', '>>']), b)
        if c < 0.67:
            return '((%s & 0xffff) %s ((%s & 63) + 1))' % (a, r.choice('/%'), b)
        if c < 0.70:
            return '(%s %s %dL)' % (a, r.choice('/%'), r.choice([2, 3, 7, 16, 1000]))
        if c < 0.77:
            return '((int64_t) ((%s & 0xffffff) %s (%s & 0xffffff)))' % (a, r.choice(['<', '>', '<=', '>=', '==', '!=']), b)
        if c < 0.83:
            return '((%s & 3) ? %s : %s)' % (a, b, self.integer(V, depth - 1))
        if c < 0.87:
            return '((int64_t) ((%s & 1) %s (%s & 2)))' % (a, r.choice(['&&', '||']), b)
        if c < 0.91:
            return '(int64_t) (%s) (%s)' % (r.choice(NARROW), a)
        if c < 0.94:
            return '(int64_t) (uint64_t) (%s)' % a
        if c < 0.97 and self.floats:
            return '((int64_t) (%s))' % self.small_float(V)
        return '(%s(%s))' % (r.choice('-~'), a)

    def small_float(self, V):
        """A float or double below 2^21."""
        r = self.r
        c = r.random()
        if c < 0.4:
            return r.choice(['f0', 'd0', 'fa[(%s) & 7]' % self.integer(V, 0)])
        x = '(%s) (%s & 1023)' % (r.choice(['float', 'double']), self.integer(V, 1))
        return '(%s %s %s)' % (x, r.choice('+-*'), r.choice(['1.5f', '0.1', '-3.25f', '1000.0']))

    def floating(self, V, depth):
        r = self.r
        if depth <= 0:
            return self.small_float(V)
        a, b = self.floating(V, depth - 1), self.floating(V, depth - 1)
        c = r.random()
        if c < 0.7:
            return '(%s %s %s)' % (a, r.choice('+-*'), b)
        if c < 0.8:
            return '(%s / %s)' % (a, r.choice(['3.0f', '0.7', '-8.0']))
        if c < 0.9:
            return '((%s & 1) ? %s : %s)' % (self.integer(V, 0), a, b)
        return '(-%s)' % a

    # -- statements ----------------------------------------------------------

    def declare(self, V, value):
        """A new variable. A narrow one's name starts with n."""
        r = self.r
        t = r.choice(INTEGER)
        v = self.new()
        if t in NARROW:
            v = 'n' + v
        V.append(v)
        return '%s %s = %s;' % (t, v, value)

    def bundle(self, V, fixed):
        """A __bundle, which the compiler may refuse (Ref judge.compile)."""
        r = self.r
        W = [v for v in V if v not in fixed and not v.startswith('n')]
        targets = r.sample(W, min(len(W), r.randint(2, 4)))
        out = []
        for k, v in enumerate(targets):
            free = [x for x in V if x not in targets[:k] and not x.startswith('n')] or ['1L']
            out.append('%s = %s %s %s;' % (v, r.choice(free), r.choice('+-*^'), r.choice(free + ['3L'])))
        if r.random() < 0.5:
            out.append('b1[%d] = %s;' % (r.randint(0, 7), r.choice([x for x in V if x not in targets] or ['1L'])))
        return '__bundle { %s }' % ' '.join(out)

    def vectors(self, V):
        """Vector intrinsics and wide transfers."""
        r = self.r
        c = r.random()
        t, size = r.choice([('vi8', 8), ('vi16', 4)])
        name = 'c%d' % (8 if size == 8 else 16)
        at = lambda: '__ld64(&%s[%s])' % (name, r.choice(['0', str(size), '%d * (%s & 1)' % (size, self.integer(V, 0))]))
        if c < 0.35:
            v = self.new()
            if r.random() < 0.5:
                out = ['int64_t %s = __dot("%s", %s, %s);' % (v, t, at(), at())]
            else:
                out = ['int64_t %s = __dot_acc("%s", %s, %s, %s);' % (v, t, self.integer(V, 0), at(), at())]
            V.append(v)   # only now, so that its initializer does not read it
            return out
        if c < 0.65:
            return ['__st64(&%s[%d], %s("%s", %s, %s));' % (
                name, size * r.randint(0, 1), r.choice(['__vadd', '__vsub', '__vmul']), t, at(), at())]
        names = [self.new() for _ in range(4)]
        if c < 0.8:
            V += names
            return ['int64_t %s;' % ', '.join(names), '__ld256(&w[%d], %s);' % (4 * r.randint(0, 1), ', '.join(names))]
        if c < 0.9 and V:
            return ['__st128(&w[%d], %s, %s);' % (2 * r.randint(0, 3), self.integer(V, 0), self.integer(V, 0))]
        p, v = names[:2]
        V += [p, v]
        return ['int64_t %s = 8 * (%s & 3);' % (p, self.integer(V[:-2], 0)),
                'int64_t %s = __ld64_inc(&w[0], %s, %d);' % (v, p, r.randint(-2, 3))]

    def block(self, V, fixed, indent, depth, loops):
        """Statements in a new scope. V: the variables visible. fixed:
        loop variables, which must not be assigned."""
        r = self.r
        V, out, pad = list(V), [], '    ' * indent
        arrays = list(self.local_arrays)
        e = lambda d=2: self.integer(V, d if loops < 2 else 1)
        for _ in range(r.randint(1, 4 * self.size)):
            c = r.random()
            W = [v for v in V if v not in fixed]
            line = lambda s: out.append(pad + s)
            if c < 0.24 or not W:
                line(self.declare(V, e()))
            elif c < 0.33 and self.functions and loops < 2:
                f, n = r.choice(self.functions)
                args = ', '.join(self.integer(V, 1) for _ in range(n))
                v = self.new()
                line('int64_t %s = %s(%s);' % (v, f, args))
                V.append(v)
            elif c < 0.42:
                line('%s %s %s;' % (r.choice(W), r.choice(['=', '+=', '^=', '-=', '*=', '|=', '&=']), e()))
            elif c < 0.52:
                line('%s = %s;' % (self.element(V, 1), e()))
            elif c < 0.60:
                line('%s %s %s;' % (self.element(V, 1), r.choice(['+=', '-=', '^=', '*=']), e()))
            elif c < 0.63:
                v = r.choice(W)
                others = [x for x in V if x != v]
                line('%s[(%s%s) & 15] += %s;' % (r.choice(self.arrays), '' if not v.startswith('n') else '(int64_t) ',
                                               v + r.choice(['++', '--']), self.integer(others, 1)))
            elif c < 0.66:
                line(self.element(V, 0) + r.choice(['++;', '--;']))
            elif c < 0.71:
                line('%s = %s;' % (r.choice(self.scalars), e()))
            elif c < 0.75 and self.floats:
                line(r.choice(['f0 = %s;', 'd0 = %s;', 'fa[%d] = %%s;' % r.randint(0, 7)]) % self.small_float(V))
                line('fo[%d] = %s;' % (r.randint(0, 7), self.floating(V, r.randint(1, 2))))
            elif c < 0.79 and self.directives:
                if r.random() < 0.5 and len(W) > 1:
                    line(self.bundle(V, fixed))
                else:
                    for s in self.vectors(V):
                        line(s)
            elif c < 0.82 and loops == 0:
                name = 't%d' % self.count
                self.count += 1
                line('int64_t %s[8];' % name)
                line('for (int64_t i = 0; i < 8; i++) %s[i] = %s;' % (name, self.integer(V + ['i'], 1)))
                self.local_arrays.append(name)
                if r.random() < 0.6:
                    line('poke((int64_t) &%s[%d], %s);' % (name, r.randint(0, 7), self.integer(V, 1)))
                    v = self.new()
                    line('int64_t %s = peek((int64_t) &%s[0], %s);' % (v, name, self.integer(V, 0)))
                    V.append(v)
            elif depth > 0 and c < 0.90:
                line('if (%s & 1) {' % e())
                out += self.block(V, fixed, indent + 1, depth - 1, loops)
                if r.random() < 0.5:
                    line('} else {')
                    out += self.block(V, fixed, indent + 1, depth - 1, loops)
                line('}')
            elif depth > 0 and loops < 2:
                out += self.loop(V, fixed, indent, depth, loops)
            else:
                line('%s ^= %s;' % (r.choice(self.scalars), e(1)))
        self.local_arrays = arrays
        self.visible = V
        return out

    def loop(self, V, fixed, indent, depth, loops):
        r = self.r
        pad, v, n = '    ' * indent, self.new(), r.randint(0, 6)
        c = r.random()
        if c < 0.15:
            head, tail = 'int64_t %s = %d; do {' % (v, r.randint(1, 4)), '} while (--%s > 0);' % v
        else:
            head = r.choice(['for (int64_t %s = 0; %s < %d; %s++) {' % (v, v, n, v),
                             'for (int64_t %s = %d; %s >= 0; %s -= 2) {' % (v, n, v, v)])
            tail = '}'
        self.counters.append(v)
        body = self.block(V + [v], fixed | {v}, indent + 1, depth - 1, loops + 1)
        if self.directives and c > 0.7:
            head = '__unroll(%d) ' % r.randint(2, 4) + head
        elif c >= 0.15 and r.random() < 0.3:
            body.append(pad + '    if (%s & 4) %s;' % (self.integer(V + [v], 1), r.choice(['break', 'continue'])))
        self.counters.pop()
        return [pad + head] + body + [pad + tail]

    # -- the program ---------------------------------------------------------

    def program(self):
        r = self.r
        out = ['#include "apara.h"']
        for g in self.scalars:
            out.append('%s %s = %d;' % (r.choice(INTEGER), g, r.randint(-100, 100)))
        for a in self.arrays:
            where = r.choice(['', '', ' __bank(1)', ' __at(0x%x)' % (0x4000 + 0x400 * int(a[1]))])
            out.append('%s %s[16]%s;' % (r.choice(INTEGER), a, where))
        out += ['%s m[4][4];' % r.choice(INTEGER), 'int8_t c8[16] = {1, -2, 3, 4, -5, 6, 7, 8, 9, 10};',
                'int16_t c16[8] = {100, -200, 300, 4, 5};', 'int64_t w[16] __align(32) = {5, 6, 7, 8, 9, 10, 11, 12};',
                'int64_t b1[8] __bank(1);', 'float f0 = 1.25;', 'double d0 = -0.5;', 'float fa[8] = {0.5, 1.5};',
                'double fo[8];', 'int64_t out[64];',
                'int64_t peek(int64_t p, int64_t k) { return __ld64(p + 8 * (k & 7)); }',
                'void poke(int64_t p, int64_t x) { __st64(p, x); }']
        if self.floats:
            out.append('double scale(float x, double y, int64_t k) { return (x + k) * y; }')
        for i in range(r.randint(0, 4)):
            n = r.randint(0, 8 if r.random() < 0.2 else 4)
            P = ['p%d' % j for j in range(n)]
            body = self.block(P, frozenset(), 1, 1, 1)
            out += ['int64_t fn%d(%s) {' % (i, ', '.join('int64_t ' + p for p in P) or 'void')] + body
            out += ['    return %s;' % self.integer(self.visible, 2), '}']
            self.functions.append(('fn%d' % i, n))
        main = []
        c = r.random()
        if c < 0.25:
            out += ['int64_t rec(int64_t n, int64_t x) {', '    if (n <= 0) return x;',
                    '    int64_t y = %s;' % self.integer(['n', 'x'], 2),
                    '    int64_t z = rec(n - 1, x ^ y);', '    return z + (y & 255) + n;', '}']
            main.append('    out[63] = rec(%d, %s);' % (r.randint(1, 9), self.literal()))
        elif c < 0.4:
            out += ['int64_t pong(int64_t n, int64_t x, int64_t y);',
                    'int64_t ping(int64_t n, int64_t x, int64_t y) {', '    if (n <= 0) return x - y;',
                    '    int64_t s = %s;' % self.integer(['n', 'x', 'y'], 2),
                    '    int64_t a = pong(n - 1, y, s);', '    int64_t b = pong(n - 2, s, x);', '    return a * 3 + b + s;', '}',
                    'int64_t pong(int64_t n, int64_t x, int64_t y) {', '    if (n <= 0) return y;', '    int64_t t[2];',
                    '    t[n & 1] = x;', '    int64_t a = ping(n - 1, y, x);', '    return a ^ t[n & 1];', '}']
            main.append('    out[62] = ping(%d, %s, %s);' % (r.randint(1, 7), self.literal(), self.literal()))
        body = self.block([], frozenset(), 1, 2, 0)
        V = self.visible
        if self.floats:
            body.append('    double x = scale(%s, d0, %s & 1023);' % (self.small_float(V), self.integer(V, 0)))
            body.append('    fo[7] = x;')
        body += ['    out[%d] = %s;' % (i, v) for i, v in enumerate(V[:60])]
        return '\n'.join(out + ['void main(void) {'] + body + main + ['}']) + '\n'


def program(seed):
    return Generator(seed).program()


if __name__ == '__main__':
    import sys
    print(program(int(sys.argv[1])), end='')
