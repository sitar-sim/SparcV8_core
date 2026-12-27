"""What the compiler cannot do today, one test for each limit.

Each limit has a program, the outcome today, and the outcome wanted. A
limit test passes as long as today's outcome is exactly what is written
here, so that a limit never changes without notice:
- the wanted outcome appears: the limit is gone. The run says LIFTED, and
  asks for the test to be moved to unit/ as an ordinary one, and for the
  limit to be taken out of the documentation;
- anything else appears: the run fails.

An outcome is one of
    Refused(text)      a compile error that contains the text
    Stops(error bits)  the thread halts with these bits in ERROR
    Gives(x=1, ...)    the thread halts normally, with these globals
"""
from support import apcc, compile_checked, run
from checkers import interpreter


class Refused(str):
    pass


class Stops(int):
    pass


class Gives(dict):
    pass


def chain(n):
    """main calls f1, which calls f2, ..., n calls deep. The result is n."""
    f = ['int64_t f%d(int64_t x) { return x + 1; }' % n]
    f += ['int64_t f%d(int64_t x) { return f%d(x + 1); }' % (i, i + 1) for i in range(n - 1, 0, -1)]
    return ' '.join(f) + ' int64_t r; void main(void) { r = f1(0); }'


def recursion(n):
    return 'int64_t f(int64_t n) { return n == 1 ? 1 : 1 + f(n - 1); } int64_t r; void main(void) { r = f(%d); }' % n


def slots(n):
    """n values alive at once."""
    load = ' '.join('int64_t v%d = A[%d];' % (i, i) for i in range(n))
    add = ' '.join('s += v%d;' % i for i in range(n))
    return 'int64_t A[%d] = {%s}; int64_t r; void main(void) { %s int64_t s = 0; %s r = s; }' % (
        n, ', '.join(['1'] * n), load, add)


def long_loop(n):
    """A loop whose body has n statements that cannot share bundles."""
    body = ' '.join('x = x * %d + i;' % (3 + k % 5) for k in range(n))
    return 'int64_t r; void main(void) { int64_t x = 0; for (int64_t i = 0; i < 1; i++) { %s } r = 1; }' % body


# (name, why it is so, program, options, today, wanted)
LIMITS = [
    ('64 nested calls are the most, without recursion',
     'return addresses are in the 64-entry RAS (R10), and a program cannot read or write it',
     chain(65), {}, Refused('return-address stack holds 64'), Gives(r=65)),
    ('64 nested calls are the most, with recursion',
     'the same, but the depth is known only when the program runs',
     recursion(65), {}, Stops(interpreter.RAS_ERROR), Gives(r=65)),
    ('a stack that is too deep writes over the next thread\'s region',
     'nothing checks $r31 against the end of the region (R12: DMEM has no protection)',
     'int64_t f(int64_t n) { int64_t t[8]; t[0] = n; if (n) f(n - 1); return t[0]; } int64_t r; int64_t kept; '
     'void main(void) { for (int64_t p = 0xF700; p < 0xF800; p += 8) __st64(p, 77); r = f(40); '
     'for (int64_t p = 0xF700; p < 0xF800; p += 8) kept += __ld64(p) == 77; kept = kept == 32; }', {},
     Gives(r=40, kept=0), Refused('the stack')),
    ('8 parameters are the most',
     'recursive functions pass parameters in $r1 to $r8, and nothing passes them in memory',
     'int64_t f(%s) { return a1 + a9; } int64_t r; void main(void) { r = f(1, 2, 3, 4, 5, 6, 7, 8, 9); }' %
     ', '.join('int64_t a%d' % i for i in range(1, 10)), {}, Refused('at most 8 parameters'), Gives(r=10)),
    ('63 frame slots are the most',
     'a slot is reached with a 10-bit offset from $r31 (R13)',
     slots(92), {}, Refused('needs 64 frame slots for spills and saves (at most 63)'), Gives(r=92)),
    ('a program must fit in IMEM', '4096 words (R11)',
     'int64_t A[8]; int64_t r; void main(void) { %s r = 1; }' % ' '.join('A[%d] = %d;' % (k & 7, k) for k in range(2200)),
     {}, Refused('IMEM words, and the engine has 4096'), Gives(r=1)),
    ('a loop must be within a branch\'s reach', 'a branch reaches 2048 words (R11), and there is no jump that reaches further',
     long_loop(1100), {}, Refused('a loop or an if spans more IMEM than a branch can cross'), Gives(r=1)),
    ('a local array cannot have an initializer', 'not written yet',
     'int64_t r; void main(void) { int64_t a[2] = {4, 5}; r = a[0] + a[1]; }', {},
     Refused('a local array cannot have an initializer'), Gives(r=9)),
    ('no pointers to local variables', 'they are in registers',
     'int64_t r; void main(void) { int64_t a = 1; int64_t p = (int64_t) &a; __st64(p, 5); r = a; }', {},
     Refused('no pointers to locals'), Gives(r=5)),
    ('32-bit arithmetic is done in 64 bits', 'wrapping every result would cost two instructions each',
     'uint32_t x = 0xffffffff; int64_t r; void main(void) { r = x + 1 == 0; }', {}, Gives(r=0), Gives(r=1)),
    ('operands of a comparison must differ by less than 2^63',
     'a branch only compares with 0 (R15), so the compiler tests the sign of the difference',
     'int64_t a = -9223372036854775807; int64_t r; void main(void) { r = a < 2; }', {}, Gives(r=0), Gives(r=1)),
    ('large unsigned operands compare as signed ones', 'the same',
     'uint64_t a = 0xffffffffffffffff; int64_t r; void main(void) { r = a > 1; }', {}, Gives(r=0), Gives(r=1)),
    ('a function-like macro is not expanded', 'not written yet',
     '#define TWICE(x) ((x) * 2)\nint64_t r; void main(void) { r = TWICE(4); }', {},
     Refused('TWICE, which is not defined'), Gives(r=8)),
    ('#if is ignored, and both branches are compiled', 'not written yet',
     'int64_t r;\nvoid main(void) {\n#if 0\nr = 5;\n#endif\n}', {}, Gives(r=5), Gives(r=0)),
    ('the C comma operator, switch and goto do not exist', 'not written yet',
     'int64_t r = 2; void main(void) { switch (r) { case 2: r = 9; } }', {}, Refused('expected'), Gives(r=9)),
]

# The last value that works, next to each limit of size.
WORKS = [
    ('64 nested calls, without recursion', chain(64), Gives(r=64)),
    ('64 nested calls, with recursion', recursion(64), Gives(r=64)),
    ('63 frame slots', slots(91), Gives(r=91)),
    ('a loop of 2000 words', long_loop(500), Gives(r=1)),
    ('operands that differ by 2^63 - 1',
     'int64_t a = -9223372036854775806; int64_t r; void main(void) { r = a < 1; }', Gives(r=1)),
]


def outcome(src, options, expected):
    """What the program does, as one of the three kinds. Globals are
    reported as far as `expected` names some."""
    out = []
    for level in (0, 1):
        try:
            r = compile_checked(src, 'limit.c', optimize=level, **options)
        except apcc.CompileError as e:
            return Refused(e.args[0])
        error, got = run(r)
        out.append(Gives({k: got[k] for k in expected}) if error == interpreter.HALTED else Stops(error))
    if out[0] != out[1]:
        return Refused('-O0 gives %s, and -O1 %s' % (show(out[0]), show(out[1])))
    return out[0]


def same(got, expected):
    if type(got) is not type(expected):
        return False
    return expected in got if isinstance(got, str) else (got & expected == expected) if isinstance(got, int) else got == expected


def show(o):
    return 'the error "%s"' % o if isinstance(o, Refused) else 'ERROR 0x%x' % o if isinstance(o, Stops) else str(dict(o))


def check(number):
    """Limit or working case `number`. Returns (ok, message)."""
    if number >= len(LIMITS):
        name, src, wanted = WORKS[number - len(LIMITS)]
        got = outcome(src, {}, wanted)
        return same(got, wanted), '%s: %s' % (name, show(got) if not same(got, wanted) else 'works')
    name, why, src, options, today, wanted = LIMITS[number]
    keys = {**(today if isinstance(today, Gives) else {}), **(wanted if isinstance(wanted, Gives) else {})}
    got = outcome(src, options, keys)
    if isinstance(got, Gives):   # compare only the globals each side names
        if isinstance(today, Gives) and all(got[k] == v for k, v in today.items()):
            return True, 'limit: ' + name
        if isinstance(wanted, Gives) and all(got[k] == v for k, v in wanted.items()):
            return False, 'LIFTED: %s. Move its test from limits/limits.py to unit/, and update the documentation' % name
    elif same(got, today):
        return True, 'limit: ' + name
    elif same(got, wanted):
        return False, 'LIFTED: %s. Move its test from limits/limits.py to unit/, and update the documentation' % name
    return False, 'limit "%s": expected today %s, got %s' % (name, show(today), show(got))
