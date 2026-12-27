"""Checks the scheduler's work on one program (Ref apcc.schedule).

It compares the instructions as they were before scheduling, one after
another, with the bundles in the final mcode, and checks that
- every instruction is there, once, in its own basic block, and nothing
  crosses a label, a control transfer or inline mcode;
- a value is read in a later bundle than the one that writes it, a
  register is not written before an earlier instruction has read it, and
  two writes of it stay in order;
- memory accesses that may touch the same bytes keep their order;
- every bundle obeys the engine's rules on slots.

It reads registers and addresses from the instructions themselves. It
does not use the compiler's own notes on them (Ins.src, Ins.dst and
Ins.region), since a wrong note is one of the bugs it is there to find.

Memory order needs care, since a compiler may exchange A[i] and B[j] only
because they are different arrays. When a store and another access have
changed places, one of these must hold:
1. their addresses, followed symbolically through the block, differ by a
   constant, and the bytes do not overlap. Registers and frame slots that
   hold a constant when the block starts are known (Ref constants_at);
2. in a run of the program, each access always stayed within some object
   (a global, a local array, the frame's slots), and the two never shared
   one. Two accesses to one array whose distance is not known must keep
   their order, even if they did not collide in this run.
A pair that did not run cannot be judged by 2, and is counted in
`unproved`.
"""
import mcode
from checkers import interpreter
from checkers.interpreter import reads, writes

M64 = (1 << 64) - 1


class CheckError(AssertionError):
    pass


class Item:
    """What was one unit before scheduling: an instruction, or several that
    go in one bundle (argument moves, a __bundle)."""

    def __init__(self, text, label, line, asm=False):
        self.text, self.label, self.line, self.asm = text, label, line, asm
        self.function = None


def snapshot(code):
    """The trace's 'program' stage as Items (texts, so that nothing the
    compiler does later changes them)."""
    items, label, function = [], [], None
    for ins in code:
        if ins.kind == 'label':
            label.append(ins.text)
            continue
        if ins.kind == 'asm':
            t = ins.text.strip()
            x = Item(t if '||' in t else '|| ' + t.rstrip(';').strip() + ' ;', label, ins.line, True)
        elif ins.kind == 'par':
            x = Item(ins.text, label, ins.line)
        elif ins.kind == 'group':
            x = Item('|| ' + '  '.join(m.text for m in ins.members) + ' ;', label, ins.line)
        else:
            x = Item('|| ' + ins.text + ' ;', label, ins.line)
        items.append(x)
        label = []
    if label:
        items.append(Item('|| $null ;', label, 0))
    return items


def parse(text):
    return mcode.Parser(mcode.tokenize(text)).program()


def key(i):
    return i.text(i.label) if i.label else i.text()


def ends_block(i):
    return i.is_control() or i.op == 'HALT'


# ----------------------------------------------------------------------
# Addresses, followed symbolically through a block
# ----------------------------------------------------------------------


class Symbolic:
    """Register values as (constant, {unknown: factor}), modulo 2^64, and
    those of the frame's slots. Only [$r31 + n] is taken to reach a slot."""

    def __init__(self, constants=()):
        """constants: {register, or ('slot', offset): value}"""
        self.regs, self.slots, self.fresh = {0: (0, {})}, {}, 0
        for k, v in dict(constants).items():
            (self.slots if isinstance(k, tuple) else self.regs)[k] = (v, {})

    def constants(self):
        return {k: v[0] for k, v in list(self.regs.items()) + list(self.slots.items()) if not v[1]}

    def unknown(self):
        self.fresh += 1
        return (0, {self.fresh: 1})

    def get(self, r):
        if r not in self.regs:
            self.regs[r] = self.unknown()
        return self.regs[r]

    @staticmethod
    def combine(a, b, sign):
        t = dict(a[1])
        for u, f in b[1].items():
            t[u] = (t.get(u, 0) + sign * f) & M64
        return ((a[0] + sign * b[0]) & M64, {u: f for u, f in t.items() if f})

    @staticmethod
    def times(a, f):
        return ((a[0] * f) & M64, {u: (g * f) & M64 for u, g in a[1].items() if (g * f) & M64})

    def value(self, i):
        """What a one-result instruction computes."""
        if i.op == 'SET':
            return ((i.value << (8 * i.byte_index)) & M64, {})
        if i.op in ('ADD', 'SUB', 'MUL', 'SHL', 'OR') and not i.vector and i.type.bits == 64 and not i.type.float:
            a = self.get(i.rs1)
            b = (i.imm & M64, {}) if i.imm is not None else self.get(i.rs2)
            if i.op == 'ADD' or (i.op == 'OR' and (a == (0, {}) or b == (0, {}))):
                return self.combine(a, b, 1)
            if i.op == 'SUB':
                return self.combine(a, b, -1)
            if i.op == 'OR' and not a[1] and not b[1]:
                return (a[0] | b[0], {})
            if i.op == 'SHL' and not b[1]:
                return self.times(a, 1 << (b[0] & 63))
            if i.op == 'MUL' and (not a[1] or not b[1]):
                return self.times(a, b[0]) if not b[1] else self.times(b, a[0])
        return self.unknown()

    def address(self, i):
        base = self.get(i.rs1)
        return self.combine(base, (i.imm & M64, {}) if i.imm is not None else self.get(i.rs2), 1)

    def step(self, instructions):
        """One item. Returns the address of each load and store in it."""
        addresses = [self.address(i) if i.is_memory() else None for i in instructions]
        new, stored = {}, {}
        for i in instructions:
            w = writes(i)
            slot = ('slot', i.imm) if i.is_memory() and i.rs1 == 31 and i.imm is not None and i.type.bits == 64 else None
            for r in w:
                if slot and i.op == 'LOAD':
                    new[r] = self.slots.setdefault(slot, self.unknown())
                else:
                    new[r] = self.value(i) if len(w) == 1 and not i.is_memory() else self.unknown()
            if slot and i.op == 'STORE':
                stored[slot] = self.get(i.rd)
        self.regs.update(new)
        self.slots.update(stored)
        if 31 in new:   # another frame
            self.slots = {}
        self.regs[0] = (0, {})
        return addresses


def disjoint(a, size_a, b, size_b):
    """Whether two symbolic addresses are known not to overlap."""
    d = Symbolic.combine(b, a, -1)
    if d[1]:
        return False
    return size_a <= d[0] <= (1 << 64) - size_b


# ----------------------------------------------------------------------
# The objects each access touched, in a run
# ----------------------------------------------------------------------


class Objects:
    """Names the object at a DMEM address."""

    def __init__(self, result, frames):
        self.globals = []
        for n, (off, ct, dims) in result.globals.items():
            size = ct.size
            for d in dims:
                size *= d
            self.globals.append((off, off + size, n))
        self.low = 0x10000 - (result.stack_size * result.stack_threads if result.uses_stack else 0)
        self.frames = frames   # function: (frame size, array base, [(offset, size, name)])

    def at(self, address, function, sp):
        for lo, hi, n in self.globals:
            if lo <= address < hi:
                return 'global ' + n
        if address >= self.low and function in self.frames:
            size, base, arrays = self.frames[function]
            off = address - (sp % interpreter.DMEM_SIZE)
            for o, s, n in arrays:
                if base + o <= off < base + o + s:
                    return 'local %s at %d' % (n, o)
            if 0 <= off < base:
                return 'slot %d' % (off // 8)
            return "a caller's frame"
        return 'padding %d' % (address // 8)


def frames_of(result):
    out = {}
    for name, f in result.functions.items():
        out[name] = (f.frame, (8 * f.slots + 31) & ~31, [(a.offset, a.size, a.name) for a in f.arrays])
    return out


def sequential_bundles(items):
    """The program before scheduling, each item a bundle (inline mcode may
    be several), and for each bundle its item's number."""
    bundles, owner = [], []
    for n, it in enumerate(items):
        bs = parse(it.text)
        labels = list(it.label)
        while len(labels) > 1:      # labels in a row: an empty bundle for each but the last
            b = mcode.Bundle(labels.pop(0))
            bundles.append(b)
            owner.append(None)
        for k, b in enumerate(bs):
            b.label = labels[0] if labels and k == 0 else b.label
            bundles.append(b)
            owner.append(n)
    return bundles, owner


# ----------------------------------------------------------------------
# The check
# ----------------------------------------------------------------------


def check(items, result, runs=None, limit=200000):
    """runs: [(entry, {register: value})] (default: each entry function,
    with zero parameters). Raises CheckError. Returns a dict of counts."""
    before, owner = sequential_bundles(items)
    after = [b for b in mcode.assemble(result.mcode)[0] if not b.pad]
    check_slots(after)
    blocks = blocks_of(items)
    where, position = match(blocks, items, after)
    swapped = check_order(blocks, items, where, position, result.functions)
    stats = {'blocks': len(blocks), 'bundles': len(after), 'swapped': len(swapped), 'unproved': 0, 'ran': 0}
    stats.update(check_runs(items, before, owner, after, result, swapped, runs, limit))
    return stats


def check_slots(bundles):
    for b in bundles:
        ins = b.instructions
        real = [i for i in ins if i.op != 'NULL']
        full = any(i.is_control() or i.is_memory() or i.is_div_sqrt() for i in real)
        if len(ins) not in (1, 2, 4, 8) or (full and len(ins) != 8):
            raise CheckError('a bundle of %d slots: %s' % (len(ins), [key(i) for i in real]))
        for slot, i in enumerate(ins):
            if i.is_control() and slot != 0 or i.is_div_sqrt() and slot != 1 or i.is_memory() and slot < 4:
                raise CheckError('%s is in slot %d' % (key(i), slot))
        if b.address % len(ins):
            raise CheckError('a bundle of %d at %d' % (len(ins), b.address))


def blocks_of(items):
    """Lists of item numbers: each ends at a control transfer, or before a
    label. Inline mcode is a block of its own."""
    out, cur = [], []
    for n, it in enumerate(items):
        if (it.label or it.asm) and cur:
            out.append(cur)
            cur = []
        cur.append(n)
        it.bundles = parse(it.text)
        if it.asm or any(ends_block(i) for b in it.bundles for i in b.instructions):
            out.append(cur)
            cur = []
    if cur:
        out.append(cur)
    return out


def match(blocks, items, after):
    """Finds each instruction in the final bundles. Returns
    where[(item, k)] = bundle number, and position[(item, k)] = its place
    among the memory slots of the bundle."""
    where, position, at = {}, {}, 0
    real = lambda b: [i for i in b.instructions if i.op != 'NULL']
    for block in blocks:
        first = items[block[0]]
        for lab in first.label[:-1]:
            if at >= len(after) or after[at].label != lab or real(after[at]):
                raise CheckError('no empty bundle for label %s' % lab)
            at += 1
        label = first.label[-1] if first.label else None
        if first.asm:
            for b in first.bundles:
                if at >= len(after) or sorted(map(key, real(after[at]))) != sorted(map(key, real(b))):
                    raise CheckError('inline mcode changed: %s' % first.text)
                if label and after[at].label != label:
                    raise CheckError('label %s is lost' % label)
                label = None
                at += 1
            continue
        wanted = {}
        for n in block:
            for k, i in enumerate(x for b in items[n].bundles for x in b.instructions if x.op != 'NULL'):
                wanted.setdefault(key(i), []).append((n, k))
        left = sum(len(v) for v in wanted.values())
        start = at
        while left or at == start:
            if at >= len(after):
                raise CheckError('%d instructions of the block at line %d are missing' % (left, first.line))
            b = after[at]
            if at == start and label and b.label != label:
                raise CheckError('label %s is lost' % label)
            if (at > start or not label) and b.label is not None:
                raise CheckError('%d instructions of the block at line %d moved past label %s'
                                 % (left, first.line, b.label))
            for slot, i in enumerate(b.instructions):
                if i.op == 'NULL':
                    continue
                if not wanted.get(key(i)):
                    raise CheckError('%s is not from the block at line %d, or is there twice' % (key(i), first.line))
                nk = wanted[key(i)].pop(0)
                where[nk], position[nk] = at, slot
                left -= 1
            at += 1
    if at != len(after):
        raise CheckError('%d bundles too many' % (len(after) - at))
    return where, position


def constants_at(blocks, items, functions):
    """For each block, what is a known constant whenever it starts: {register
    or slot: value}. A value is known if every way into the block gives the
    same one. A call forgets every register that its callee, or a function
    called from there, may write."""
    code = [[i for n in block for b in items[n].bundles for i in b.instructions if i.op != 'NULL'] for block in blocks]
    start, inside, function = {}, [], None
    for k, block in enumerate(blocks):
        for lab in items[block[0]].label:
            start[lab] = k
            function = lab if lab in functions else function
        inside.append(function)
    writes_of, calls = {f: set() for f in functions}, {f: set() for f in functions}
    for f, ins in zip(inside, code):
        for i in ins:
            writes_of[f] |= writes(i)
            if i.op == 'CALL':
                calls[f].add(i.label)
    changed = True
    while changed:
        changed = False
        for f in functions:
            more = set().union(*[writes_of.get(c, set(range(1, 32))) for c in calls[f]]) - writes_of[f] - {31}
            writes_of[f] |= more
            changed = changed or bool(more)
    known = {start[f]: {} for f in functions if f in start}
    work = sorted(known)
    while work:
        k = work.pop()
        sym = Symbolic(known[k])
        for n in blocks[k]:
            for b in items[n].bundles:
                sym.step([i for i in b.instructions if i.op != 'NULL'])
        out = sym.constants()
        last = [i for i in code[k] if ends_block(i)]
        after = [k + 1]
        for i in last:
            if i.op in ('RETURN', 'HALT'):
                after = []
            elif i.op == 'BRANCH':
                after.append(start[i.label])
            elif i.op == 'CALL':
                lost = writes_of.get(i.label, set(range(1, 31)))
                out = {r: v for r, v in out.items() if r not in lost}
        for t in after:
            if t >= len(blocks):
                continue
            new = out if t not in known else {r: v for r, v in known[t].items() if out.get(r) == v}
            if t not in known or new != known[t]:
                known[t] = new
                work.append(t)
    return [known.get(k, {}) for k in range(len(blocks))]


def check_order(blocks, items, where, position, functions):
    """The register dependences, the control transfer last, and memory
    order. Returns the pairs of accesses whose order changed, except those
    that are known to be apart: [((item, k), (item, k))]."""
    swapped = []
    for block, constants in zip(blocks, constants_at(blocks, items, functions)):
        if items[block[0]].asm:
            continue
        sym, seen = Symbolic(constants), []
        for n in block:
            ins = [i for b in items[n].bundles for i in b.instructions if i.op != 'NULL']
            if not ins:
                continue
            at = {where[(n, k)] for k in range(len(ins))}
            if len(at) != 1:
                raise CheckError('line %d: %s is split over bundles' % (items[n].line, items[n].text))
            at = at.pop()
            r, w = set().union(*map(reads, ins)), set().union(*map(writes, ins))
            addresses = sym.step(ins)
            last = any(ends_block(i) for i in ins)
            for m, (at2, r2, w2, ins2, addresses2) in seen:
                say = lambda what: CheckError('%s: line %d "%s" and line %d "%s"' % (
                    what, items[m].line, items[m].text, items[n].line, items[n].text))
                if w2 & r and at <= at2:
                    raise say('a register is read before it is written')
                if w2 & w and at <= at2:
                    raise say('two writes of a register changed places')
                if r2 & w and at < at2:
                    raise say('a register is overwritten before it is read')
                if last and at < at2:
                    raise say('an instruction moved past a control transfer')
                for k2, i2 in enumerate(ins2):
                    for k, i in enumerate(ins):
                        if not (i.is_memory() and i2.is_memory() and 'STORE' in (i.op, i2.op)):
                            continue
                        if (at2, position[(m, k2)]) < (at, position[(n, k)]):
                            continue
                        if not disjoint(addresses2[k2], i2.type.bits // 8, addresses[k], i.type.bits // 8):
                            swapped.append(((m, k2), (n, k)))
            seen.append((n, (at, r, w, ins, addresses)))
    return swapped


def check_runs(items, before, owner, after, result, swapped, runs, limit):
    """Runs the program before and after scheduling. The results must be
    the same, and the accesses that changed places must be to different
    objects."""
    if runs is None:
        runs = [(e, {}) for e in result.entries]
    objects = Objects(result, frames_of(result))
    function, inside = None, []
    for it in items:
        for lab in it.label:
            function = lab if lab in result.functions else function
        inside.append(function)
    interesting = {x for pair in swapped for x in pair}
    order = {}   # the place of each load and store of an item, in slot order
    for n, it in enumerate(items):
        k = -1
        for i in (x for b in it.bundles for x in b.instructions if x.op != 'NULL'):
            k += 1
            if i.is_memory():
                order.setdefault(n, []).append(k)
    ran = 0
    touched = {}
    for entry, regs in runs:
        regs = dict(regs)
        if result.uses_stack:
            regs.setdefault(31, result.stack_tops[0])

        def watch(b, r, accesses):
            n = owner[b]
            if n is None or items[n].asm:
                return
            for k, (_, address, size, _) in zip(order[n], accesses):
                if (n, k) in interesting:
                    touched.setdefault((n, k), set()).update(
                        objects.at(a, inside[n], r[31]) for a in range(address, address + size))
        try:
            m1 = interpreter.Machine(before, memory_of(result))
            e1 = m1.run(entry, regs, watch, limit)
            if e1 == 0:
                continue
            m2 = interpreter.Machine(after, memory_of(result))
            e2 = m2.run(entry, regs, None, limit)
        except interpreter.Unsupported:
            continue
        ran += 1
        halted = lambda e: e & ~0xFFFFFF   # the slot of an exception may change
        if halted(e1) != halted(e2):
            raise CheckError('%s: ERROR 0x%x before scheduling, 0x%x after' % (entry, e1, e2))
        if e1 == interpreter.HALTED and m1.memory != m2.memory:
            a = next(a for a in range(len(m1.memory)) if m1.memory[a] != m2.memory[a])
            raise CheckError('%s: DMEM differs at 0x%x after scheduling' % (entry, a))
    unproved = 0
    for x, y in swapped:
        if x not in touched or y not in touched:
            unproved += 1
            continue
        both = touched[x] & touched[y]
        if both:
            raise CheckError('accesses to the same object (%s) changed places: line %d "%s" and line %d "%s"' % (
                ', '.join(sorted(both)), items[x[0]].line, items[x[0]].text, items[y[0]].line, items[y[0]].text))
    return {'ran': ran, 'unproved': unproved}


def memory_of(result):
    d = bytearray(interpreter.DMEM_SIZE)
    for line in result.data_lines:
        i, v = line.split(':')
        d[int(i, 16) * 8:int(i, 16) * 8 + 8] = int(v, 16).to_bytes(8, 'big')
    return d
