"""Checks register allocation, spills, saves and frames (Ref
apcc.Allocator and Compiler.finish).

It takes each function's instructions as generated, on virtual registers,
and the finished ones, on physical registers with the spills, saves and
frame added, and walks both together along every path. At each point it
knows which values each register and each frame slot holds. It proves that
- every instruction finds, in the registers it reads, the values the
  generated instruction reads;
- a value live across a call is still there afterwards, given every
  register the callee, and whatever the callee calls, may write;
- parameters and results are where both sides of a call expect them;
- the stack pointer is moved down once and back up on every way out,
  slots and local arrays do not overlap, and all lie within the frame.

A value the program never set may be anywhere, since reading it has no
meaning in C either. The walk is a data flow analysis: where paths meet, a
register holds only what it holds on all of them.

It reads the registers from the instruction texts. It also checks the
compiler's notes (Ins.dst, Ins.src), which liveness and the scheduler rely
on, against the texts.
"""
import functools
import re

import mcode
from checkers.interpreter import reads, writes

SP = 31
REGISTER = re.compile(r'\{v(\d+)\}|\$r(\d+)\b')
COPY = re.compile(r'\+ \S+ \(\$i64\) \S+ \$r0$')
SLOT = re.compile(r'\$(ld|st) \(\$u64\) .*\[\$r31 \+ (\d+)\]')


class CheckError(AssertionError):
    pass


def name_of(r):
    """A value's name: v123 for a virtual register, p5 for a physical one."""
    return ('v%d' if r >= 100 else 'p%d') % r


def mask(m):
    """An instruction's text without its registers, but for $r0."""
    return '$r0' if m.group(2) == '0' else '$'


class Record:
    """An instruction, copied: its text and notes as they were at a stage."""

    def __init__(self, ins):
        self.id, self.kind, self.text, self.line = id(ins), ins.kind, ins.text, ins.line
        self.ins = ins   # keeps the id from being used again
        self.dst, self.src = set(ins.dst), set(ins.src)
        self.call, self.offset = ins.call, ins.offset
        self.group = list(ins.group) if ins.group else None
        self.args = list(ins.args) if ins.args else []
        self.params = list(ins.params) if ins.params else []
        self.pairs = list(getattr(ins, 'pairs', []))
        self.members = [Record(m) for m in ins.members] if ins.members else None


@functools.lru_cache(maxsize=50000)
def operands(text):
    """One instruction, on virtual or physical registers: its registers in
    the order they appear, the places read, the places written, how many
    registers it transfers, and the place of the first of those. The
    register in place k is renamed to $r(5k + 1), so that the assembler's
    parser tells which place is which, with room for a wide transfer's
    other registers, which the text does not name."""
    names = []

    def rename(m):
        if m.group(2) == '0':
            return '$r0'
        names.append('v' + m.group(1) if m.group(1) else 'p' + m.group(2))
        return '$r%d' % (5 * len(names) - 4)
    i = mcode.Parser(mcode.tokenize('|| ' + REGISTER.sub(rename, text) + ' ;')).program()[0].instructions[0]
    wide = i.transfer_registers() if i.is_memory() else 1
    place = lambda regs: {x // 5 for x in regs if x % 5 == 1}
    return tuple(names), frozenset(place(reads(i))), frozenset(place(writes(i))), wide, i.rd // 5


class State:
    """at[place] = the names of the values a register ('p5') or a slot
    ('s8') holds; unset = the names not set yet on this path, which count
    as held everywhere."""

    def __init__(self, at, unset):
        self.at, self.unset = at, unset

    def copy(self):
        return State(dict(self.at), set(self.unset))

    def holds(self, place, name):
        return name in self.unset or name in self.at.get(place, ())

    def forget(self, names):
        """These names are about to get new values."""
        for p in list(self.at):
            if self.at[p] & names:
                self.at[p] = self.at[p] - names
        self.unset -= names

    def define(self, place, name):
        """`place` gets a new value, and it is `name`'s."""
        self.forget({name})
        self.at[place] = frozenset([name])

    def also(self, name, other):
        """name = other, a copy that needed no instruction."""
        held = [p for p in self.at if other in self.at[p]]
        unset = other in self.unset
        for p in list(self.at):
            if name in self.at[p] and p not in held:
                self.at[p] = self.at[p] - {name}
        for p in held:
            self.at[p] = self.at[p] | {name}
        self.unset.discard(name)
        if unset:
            self.unset.add(name)

    def meet(self, o):
        at = {}
        for p in set(self.at) | set(o.at):
            a, b = self.at.get(p, frozenset()), o.at.get(p, frozenset())
            both = (a & b) | (a & o.unset) | (b & self.unset)
            if both:
                at[p] = frozenset(both)
        return State(at, self.unset & o.unset)

    def __eq__(self, o):
        return self.unset == o.unset and {p: n for p, n in self.at.items() if n} == {p: n for p, n in o.at.items() if n}


class Stages:
    """Collects a compilation's trace (Ref apcc.compile_source)."""

    def __init__(self):
        self.functions, self.program = {}, []

    def __call__(self, stage, f, code):
        if stage == 'start':
            self.functions, self.program = {}, []
        elif stage == 'program':
            from checkers import bundle_check
            self.program = bundle_check.snapshot(code)
        else:
            s = self.functions.setdefault(f.name, {'f': f})
            s[stage] = [Record(i) for i in code]
            if stage == 'finished':
                s['p_in'], s['retv'] = list(f.p_in), f.retv


def check(stages, result):
    """Raises CheckError if the allocation of any function is wrong."""
    written = clobbers(stages)
    for name, s in stages.functions.items():
        check_notes(name, s['generated'])
        FunctionCheck(name, s, stages, written, result).run()
    return {'functions': len(stages.functions)}


def clobbers(stages):
    """The registers a call of each function may change, its callees'
    included, from the texts of the finished instructions."""
    own, calls = {}, {}
    for name, s in stages.functions.items():
        own[name], calls[name] = set(), set()
        for x in s['finished']:
            if x.kind == 'label':
                continue
            for t in texts(x):
                for i in (i for b in mcode.Parser(mcode.tokenize(t)).program() for i in b.instructions):
                    own[name] |= writes(i)
                    if i.op == 'CALL':
                        calls[name].add(i.label)
    changed = True
    while changed:
        changed = False
        for n in own:
            for c in calls[n]:
                if not own[c] <= own[n]:
                    own[n] |= own[c]
                    changed = True
    return {n: w - {SP} for n, w in own.items()}


def texts(x):
    if x.members:
        return ['|| ' + '  '.join(m.text for m in x.members) + ' ;']
    t = x.text.strip()
    return [t if '||' in t else '|| ' + t.rstrip(';').strip() + ' ;']


def check_notes(name, code):
    """Ins.dst and Ins.src against the registers in the text."""
    for x in code:
        for m in x.members or [x]:
            if m.kind in ('label', 'entry', 'par', 'asm', 'frameaddr') or m.call or \
                    m.text.startswith(('$return', '$halt', '$call')):
                continue
            names, r, w, wide, rd = operands(m.text)
            r, w = {names[k] for k in r}, {names[k] for k in w}
            if wide > 1:
                (w if m.kind == 'mem' else r).update('v%d' % v for v in m.group)
            note = lambda regs: {name_of(v) for v in regs}
            if note(m.dst) != w or note(m.src) != r:
                raise CheckError('%s, line %d: "%s" is noted as writing %s and reading %s' % (
                    name, m.line, m.text, sorted(note(m.dst)), sorted(note(m.src))))
        if x.members:
            done = set()
            for m in x.members:   # C runs a __bundle's statements in order
                if m.src & done or m.dst & done:
                    raise CheckError('%s, line %d: "%s" uses what the same __bundle writes' % (name, m.line, m.text))
                done |= m.dst


class FunctionCheck:
    def __init__(self, name, s, stages, written, result):
        self.name, self.s, self.stages, self.written = name, s, stages, written
        self.f = s['f']
        self.entry = name in result.entries
        self.steps = self.pair_up()

    def fail(self, x, why):
        raise CheckError('%s, line %d: "%s": %s' % (self.name, x.line, x.text, why))

    # -- which finished instruction is which generated one ---------------

    def pair_up(self):
        """[(generated or None, finished or None)], in program order. A
        generated instruction without a finished one was dropped (a copy of
        a register to itself). A finished one without a generated one was
        added (a spill, a save, the frame)."""
        gen = {x.id: x for x in self.s['generated']}
        fin = {x.id: k for k, x in enumerate(self.s['finished'])}
        steps, done, seen, order = [], 0, set(), []
        for x in self.s['allocated']:   # says only where a dropped instruction was
            if x.id in fin:
                k = fin[x.id]
                if k < done:
                    self.fail(x, 'instructions changed places')
                for y in self.s['finished'][done:k]:
                    steps.append((None, y))
                steps.append((gen.get(x.id), self.s['finished'][k]))
                done = k + 1
            elif x.id in gen:
                steps.append((gen[x.id], None))
            else:
                self.fail(x, 'an added instruction was dropped')
            if x.id in gen:
                order.append(x.id)
                seen.add(x.id)
        steps += [(None, y) for y in self.s['finished'][done:]]
        if order != [x.id for x in self.s['generated']]:
            raise CheckError('%s: instructions were lost or changed places' % self.name)
        return steps

    def successors(self):
        labels = {v.text: k for k, (v, p) in enumerate(self.steps) if v is not None and v.kind == 'label'}
        out = []
        for k, (v, p) in enumerate(self.steps):
            nxt = [k + 1] if k + 1 < len(self.steps) else []
            if p is not None and p.kind == 'ctl':
                if p.text.startswith(('$return', '$halt')):
                    nxt = []
                elif p.text.startswith('?'):
                    target = labels[p.text.split()[-1]]
                    nxt = [target] + ([] if p.text.startswith('? ($i64) $r0 ==') else nxt)
            out.append(nxt)
        return out

    # -- the walk ----------------------------------------------------------

    def run(self):
        self.frame()
        names = set()
        for v, _ in self.steps:
            for x in ((v.members or [v]) if v is not None else []):
                names |= {name_of(r) for r in x.dst | x.src}
        succ = self.successors()
        start = State({}, set(names))
        into = {0: start}
        work = [0]
        while work:
            k = work.pop()
            state = into[k].copy()
            self.step(k, state, check=False)
            for n in succ[k]:
                new = state if n not in into else into[n].meet(state)
                if n not in into or not new == into[n]:
                    into[n] = new.copy()
                    work.append(n)
        for k in sorted(into):    # the states are final: now the checks
            self.step(k, into[k].copy(), check=True)

    def need(self, state, place, name, x, check):
        if check and not state.holds(place, name):
            self.fail(x, '%s should hold %s here, and holds %s' % (
                place, name, sorted(state.at.get(place, ())) or 'nothing known'))

    def step(self, k, state, check):
        v, p = self.steps[k]
        if v is None:
            return self.added(p, state)
        if v.kind == 'label':
            return None
        if v.kind == 'entry':
            places = self.f.p_in if self.entry or self.f.recursive else self.f.param_regs
            for q, r in zip(self.s['p_in'], places):
                state.define('p%d' % r, name_of(q))
            return None
        if v.kind == 'par':
            return self.arguments(v, p, state, check)
        if v.kind == 'frameaddr':
            return state.define(operands(p.text)[0][0], name_of(min(v.dst)))
        if v.kind == 'asm':
            return self.inline(v, p, state, check)
        if v.kind == 'ctl' and v.text.startswith('$call'):
            return self.call(v, p, state, check)
        if v.kind == 'ctl' and v.text.startswith('$return'):
            for r in v.src:
                place = 1 if self.f.recursive else self.f.ret_reg
                self.need(state, 'p%s' % place, name_of(r), p, check)
            return None
        if v.kind == 'ctl' and v.text.startswith('$halt'):
            return None
        return self.plain(v.members or [v], v, p, state, check)

    def plain(self, members, v, p, state, check):
        """Instructions that are the same before and after, but for the
        names of their registers. All read, and then all write."""
        kept = {x.id: x for x in (p.members or [p])} if p is not None else {}
        before = state.copy()
        defines, dropped = [], []       # (place, names of its new value), (name, name)
        for m in members:
            names, r, w, wide, first = operands(m.text)
            is_copy = COPY.match(m.text) and len(names) == 2
            q = kept.get(m.id)
            if q is None:
                if not is_copy:
                    self.fail(m, 'was dropped')
                dropped.append((names[0], names[1]))
                continue
            if REGISTER.sub(mask, m.text) != REGISTER.sub(mask, q.text):
                self.fail(q, 'was "%s"' % m.text)
            regs = operands(q.text)[0]
            for k in r:
                self.need(before, regs[k], names[k], q, check)
            for k in w:
                also = set()
                if is_copy:             # both names hold the value afterwards
                    also = set(before.at.get(regs[1], ())) | ({names[1]} & before.unset)
                defines.append((regs[k], names[k], also))
            if wide > 1:
                self.transfer(m, q, int(regs[first][1:]), wide, before, defines, check)
        if len({place for place, _, _ in defines}) != len(defines):
            self.fail(p, 'two results in one register')
        for a, b in dropped:
            state.also(a, b)
        new = {name for _, name, _ in defines}
        state.forget(new)
        for place, name, also in defines:
            state.at[place] = frozenset({name} | (also - new))

    def transfer(self, m, q, first, wide, before, defines, check):
        """A wide load or store, of the registers from `first` up."""
        if len(m.group) != wide or first + wide - 1 > (SP - 1 if self.f.frame else SP):
            self.fail(q, 'not %d registers for %s' % (wide, m.group))
        for n, g in enumerate(m.group):
            place, name = 'p%d' % (first + n), 'v%d' % g
            if q.kind == 'mem':
                if n:
                    defines.append((place, name, set()))
            else:
                self.need(before, place, name, q, check)

    def added(self, p, state):
        """A spill, a save, a reload, or an adjustment of the stack pointer."""
        m = SLOT.match(p.text)
        names = operands(p.text)[0]
        if m and m.group(1) == 'ld':
            state.at[names[0]] = state.at.get('s' + m.group(2), frozenset())
        elif m:
            state.at['s' + m.group(2)] = state.at.get(names[1], frozenset())
        else:
            _, _, places, _, _ = operands(p.text)
            for k in places:
                state.at[names[k]] = frozenset()

    def arguments(self, v, p, state, check):
        """The arguments' moves to the callee's parameter registers, all at once."""
        moved = dict(p.pairs) if p is not None else {}
        news = []
        for q, a in zip(v.params, v.args):
            a = name_of(a)
            self.need(state, 'p%d' % moved.get(q, q), a, v, check)
            news.append((q, a))
        if len(v.params) != len(v.args):
            self.fail(v, 'the number of arguments')
        if set(moved) - set(v.params):
            self.fail(v, 'a move to a register that is not a parameter')
        for q, a in news:
            if q in moved:
                state.define('p%d' % q, 'p%d' % q)
            else:   # the argument was already there, and still is
                state.also('p%d' % q, a)
        return None

    def call(self, v, p, state, check):
        callee = self.stages.functions[v.call]
        g = callee['f']
        params = list(range(1, len(g.node.params) + 1)) if g.recursive else g.param_regs
        for r in params:
            self.need(state, 'p%d' % r, 'p%d' % r, p, check)
        lost = self.written[v.call]
        for r in lost:
            state.at['p%d' % r] = frozenset()
        for place in list(state.at):
            state.at[place] = frozenset(n for n in state.at[place] if not n.startswith('p'))
        ret = 1 if g.recursive else g.ret_reg
        if g.node.rtype.kind != 'void' and ret:
            state.define('p%d' % ret, 'p%d' % ret)

    def inline(self, v, p, state, check):
        a = [m for m in REGISTER.finditer(v.text)]
        b = [m for m in REGISTER.finditer(p.text)]
        if REGISTER.sub(mask, v.text) != REGISTER.sub(mask, p.text):
            self.fail(p, 'inline mcode was changed')
        news = {}
        for x, y in zip(a, b):
            if x.group(1):
                self.need(state, 'p' + y.group(2), 'v' + x.group(1), p, check)
                news['p' + y.group(2)] = 'v' + x.group(1)
        for y in b:    # registers named in the text itself
            if 'p' + y.group(2) not in news and y.group(2) != '0':
                state.at['p' + y.group(2)] = frozenset()
        for place, name in news.items():
            state.define(place, name)

    # -- the frame ---------------------------------------------------------

    def frame(self):
        """The stack pointer along every path, and the layout of the frame."""
        adjust = {}
        slots, base, arrays = set(), None, 0
        f = self.f
        for k, (v, p) in enumerate(self.steps):
            if p is None:
                continue
            m = re.match(r'([-+]) \$r31 \(\$i64\) \$r31 (\d+)$', p.text)
            if m and v is None:
                adjust[k] = int(m.group(2)) * (1 if m.group(1) == '+' else -1)
            elif v is None and SLOT.match(p.text):
                slots.add(int(SLOT.match(p.text).group(2)))
            elif v is not None and v.kind == 'frameaddr':
                m = re.match(r'\+ \$r\d+ \(\$i64\) \$r31 (\d+)$', p.text)
                if m:
                    off = int(m.group(1))
                else:
                    set_ = self.steps[k - 1][1]
                    m = re.match(r'\$set \$r(\d+) 0 _h([0-9a-f]+)$', set_.text)
                    if not m or p.text != '+ $r%s ($i64) $r%s $r31' % (m.group(1), m.group(1)):
                        self.fail(p, 'not the address of a local array')
                    off = int(m.group(2), 16)
                if base is not None and off - v.offset != base:
                    self.fail(p, 'the local arrays start at %d and at %d' % (base, off - v.offset))
                base = off - v.offset
        arrays = max([a.offset + a.size for a in f.arrays] or [0])
        spans = sorted((a.offset, a.offset + a.size, a.name) for a in f.arrays)
        for (_, e, n), (b, _, m) in zip(spans, spans[1:]):
            if b < e:
                raise CheckError('%s: the local arrays %s and %s overlap' % (self.name, n, m))
        used = max([s + 8 for s in slots] or [0])
        if base is not None and (base < used or base % 32 or base + arrays > f.frame):
            raise CheckError('%s: slots to %d, arrays at %d to %d, frame %d' % (self.name, used, base, base + arrays, f.frame))
        if used > f.frame or f.frame % 32:
            raise CheckError('%s: slots to %d in a frame of %d' % (self.name, used, f.frame))
        depth, succ, work = {0: 0}, self.successors(), [0]
        while work:
            k = work.pop()
            d = depth[k] + adjust.get(k, 0)
            v, p = self.steps[k]
            if p is not None and p.kind == 'ctl' and p.text.startswith('$return') and d != 0:
                self.fail(p, 'returns with the stack pointer moved by %d' % d)
            if p is not None and k not in adjust and '$r31' in p.text and f.frame and d != -f.frame and p.kind != 'asm':
                self.fail(p, 'uses the frame while the stack pointer is at %d, not %d' % (d, -f.frame))
            for n in succ[k]:
                if n not in depth:
                    depth[n] = d
                    work.append(n)
                elif depth[n] != d:
                    self.fail(p or v, 'the stack pointer differs between two paths')
