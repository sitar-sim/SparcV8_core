"""A small interpreter of the APARA engine, for the compiler's tests.

It runs decoded bundles, one at a time, one thread. Every instruction of
a bundle reads the registers as they were before it, and the bundle's
loads and stores act in slot order. It is written from the instruction
set page (docs/source/apara/isa.md), and shares no code with the engine
models, so that a test of the compiler does not depend on them. The
narrow float formats (f4, f8, f16) are not covered.
"""
import math
import struct

M64 = (1 << 64) - 1
DMEM_SIZE = 0x10000
RAS_DEPTH = 64
HALTED, RAS_ERROR, EXCEPTION = 1 << 25, 1 << 26, 1 << 24


class Unsupported(Exception):
    """An instruction this interpreter does not cover."""


class Fault(Exception):
    """An exception of the engine: its code, 1 to 7."""


def reads(i):
    """The registers an instruction reads."""
    op = i.op
    if op in ('NULL', 'NOP', 'HALT', 'RETURN', 'SET'):
        r = []
    elif op == 'CALL':
        r = [i.rs2] if i.label is None else []
    elif op in ('BRANCH', 'SLICE'):
        r = [i.rs2]
    elif op == 'CAST':
        r = [i.rs2 + k for k in range(i.cast_counts()[0])]
    elif op in ('FSQRT', 'VREDUCE'):
        r = [i.rs1]
    elif op == 'DOT':
        r = [i.rs1, i.rs2] + ([i.rd] if i.flag else [])
    elif op == 'CMOV':
        r = [i.rs1, i.rs2, i.rd]
    elif op == 'PACK':
        r = [i.rs2 + k for k in range(i.packed_bits // i.word_bits)]
    elif op in ('LOAD', 'STORE'):
        r = [i.rs1] + ([i.rs2] if i.imm is None else [])
        if op == 'STORE':
            r += [i.rd + k for k in range(i.transfer_registers())]
    else:
        r = [i.rs1] + ([i.rs2] if i.imm is None else [])
    return {x for x in r if x}


def writes(i):
    """The registers an instruction writes."""
    return set(i.written_registers())


def signed(v, bits):
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v


def to_float(v, bits):
    if bits not in (32, 64):
        raise Unsupported('f%d' % bits)
    return struct.unpack('>f' if bits == 32 else '>d', (v & ((1 << bits) - 1)).to_bytes(bits // 8, 'big'))[0]


def from_float(x, bits):
    if bits not in (32, 64):
        raise Unsupported('f%d' % bits)
    try:
        return int.from_bytes(struct.pack('>f' if bits == 32 else '>d', x), 'big')
    except OverflowError:   # beyond the largest float: infinity
        return int.from_bytes(struct.pack('>f', math.copysign(math.inf, x)), 'big')


def operand(v, t):
    """A scalar integer operand, as its type reads it."""
    return v if t.unsigned else signed(v, t.bits)


def integer(op, a, b, t):
    if op == 'ADD':
        return a + b
    if op == 'SUB':
        return a - b
    if op == 'MUL':
        return a * b
    if op == 'DIV':
        if b == 0:
            raise Fault(1)
        q = abs(a) // abs(b)
        return q if (a < 0) == (b < 0) else -q
    if op == 'SHL':
        return a << (b & 63)
    if op == 'SHR':
        return a >> (b & 63)
    if op in ('OR', 'NOR'):
        v = a | b
    elif op in ('AND', 'NAND'):
        v = a & b
    else:
        v = a ^ b
    return ~v if op in ('NOR', 'NAND', 'XNOR') else v


def floating(op, a, b):
    if op == 'DIV' and b == 0:
        raise Fault(2)
    try:
        r = a + b if op == 'ADD' else a - b if op == 'SUB' else a * b if op == 'MUL' else a / b
    except OverflowError:
        r = math.inf
    if r != r:
        raise Fault(3)
    return r


def elements(v, t):
    """A vector's elements, element 0 from the most significant bits."""
    out = []
    for k in range(64 // t.bits):
        e = (v >> (64 - t.bits * (k + 1))) & ((1 << t.bits) - 1)
        out.append(to_float(e, t.bits) if t.float else e if t.unsigned else signed(e, t.bits))
    return out


def condition(code, v):
    return {1: v == 0, 2: v > 0, 3: v < 0, 4: v >= 0, 5: v <= 0, 6: v != 0}[code]


def single(x):
    return to_float(from_float(x, 32), 32)


class Machine:
    """bundles: as mcode.assemble returns them (or before placement, since
    only labels are used to find a target). memory: DMEM, a bytearray."""

    def __init__(self, bundles, memory):
        self.code = [b.instructions for b in bundles]
        self.labels = {b.label: k for k, b in enumerate(bundles) if b.label is not None}
        self.memory = memory
        self.error = 0
        self.executed = 0

    def run(self, entry, registers=None, watch=None, limit=200000):
        """Runs one thread from a label until it halts, or `limit` bundles.
        registers: {number: value}. watch(k, registers, accesses), if given,
        is called after each bundle k that touches memory, with its (slot,
        address, size, is a store). Returns ERROR (0 if the limit came)."""
        regs = [0] * 32
        for r, v in (registers or {}).items():
            regs[r] = v & M64
        ras, pc = [], self.labels[entry]
        self.regs = regs
        for _ in range(limit):
            if not 0 <= pc < len(self.code):
                return self.stop(EXCEPTION | 7, pc)
            nxt, out, undo, accesses, halt = pc + 1, [], [], [], False
            push = pop = False
            slot = 0
            try:
                for slot, i in enumerate(self.code[pc]):
                    op = i.op
                    if op == 'NULL':
                        continue
                    if op in ('LOAD', 'STORE'):
                        self.transfer(i, regs, out, undo, accesses, slot)
                    elif op == 'BRANCH':
                        v = regs[i.rs2]
                        if i.increment:
                            out.append((i.rs2, v + i.increment))
                        if condition(i.condition, to_float(v, i.type.bits) if i.type.float else operand(v, i.type)):
                            nxt = self.labels[i.label]
                    elif op == 'CALL':
                        nxt, push = self.labels[i.label], True
                    elif op == 'RETURN':
                        pop = True
                    elif op == 'HALT':
                        halt = True
                    else:
                        self.compute(i, regs, out)
            except Fault as f:
                for address, old in reversed(undo):
                    self.memory[address:address + len(old)] = old
                return self.stop(EXCEPTION | f.args[0] << (3 * slot), pc)
            if (push and len(ras) == RAS_DEPTH) or (pop and not ras):
                for address, old in reversed(undo):
                    self.memory[address:address + len(old)] = old
                return self.stop(RAS_ERROR, pc)
            if watch and accesses:
                watch(pc, regs, accesses)
            if push:
                ras.append(pc + 1)
            if pop:
                nxt = ras.pop()
            for r, v in out:
                if r:
                    regs[r] = v & M64
            self.executed += 1
            if halt:
                return self.stop(HALTED, pc)
            pc = nxt
        return self.stop(0, pc)

    def stop(self, error, pc):
        self.error, self.pc = error, pc
        return error

    def transfer(self, i, regs, out, undo, accesses, slot):
        t, size, base = i.type, i.type.bits // 8, regs[i.rs1]
        address = base + (i.imm if i.imm is not None else regs[i.rs2])
        if address % size:
            raise Fault(6)
        if i.imm is None and i.increment:
            out.append((i.rs2, regs[i.rs2] + i.increment * size))
        a = address % DMEM_SIZE
        accesses.append((slot, a, size, i.op == 'STORE'))
        if i.op == 'LOAD':
            for k in range(i.transfer_registers()):
                n = min(size, 8)
                v = int.from_bytes(self.memory[a + 8 * k:a + 8 * k + n], 'big')
                if not t.unsigned and not t.float:
                    v = signed(v, t.bits)
                out.append((i.rd + k, v))
        else:
            data = b''.join((regs[i.rd + k] & ((1 << min(t.bits, 64)) - 1)).to_bytes(min(size, 8), 'big')
                            for k in range(i.transfer_registers()))
            undo.append((a, bytes(self.memory[a:a + size])))
            self.memory[a:a + size] = data

    def compute(self, i, regs, out):
        op, t = i.op, i.type
        put = lambda v: out.append((i.rd, v))
        if op == 'SET':
            return put(i.value << (8 * i.byte_index))
        if op == 'SLICE':
            return put((regs[i.rs2] >> i.low) & ((1 << (i.high - i.low + 1)) - 1))
        if op == 'CMOV':
            v = regs[i.rs2]
            if i.increment:
                out.append((i.rs2, v + i.increment))
            if condition(i.condition, to_float(v, t.bits) if t.float else operand(v, t)):
                put(regs[i.rs1])
            return None
        if op == 'CAST':
            return put(self.cast(regs[i.rs2], i.src_type, t))
        if op == 'FSQRT':
            v = to_float(regs[i.rs1], t.bits)
            if v < 0:
                raise Fault(5)
            return put(from_float(math.sqrt(v), t.bits))
        if op == 'DOT':
            a, b = elements(regs[i.rs1], t), elements(regs[i.rs2], t)
            if t.float:
                s = to_float(regs[i.rd], 32) if i.flag else 0.0
                for x, y in zip(a, b):
                    s = single(s + single(x * y))
                return put(from_float(s, 32))
            return put(sum(x * y for x, y in zip(a, b)) + (regs[i.rd] if i.flag else 0))
        if op == 'VREDUCE':
            es = elements(regs[i.rs1], t)
            r = es[0]
            for e in es[1:]:
                r = single(floating(i.subop, r, e)) if t.float else integer(i.subop, r, e, t)
            return put(from_float(r, 32) if t.float else r)
        if i.vector:
            a, b = elements(regs[i.rs1], t), elements(regs[i.rs2], t)
            v = 0
            for x, y in zip(a, [b[-1]] * len(b) if i.flag else b):
                e = from_float(floating(op, x, y), t.bits) if t.float else integer(op, x, y, t)
                v = v << t.bits | (e & ((1 << t.bits) - 1))
            return put(v)
        if op == 'PACK':
            raise Unsupported(op)
        b = regs[i.rs2] if i.imm is None else i.imm & M64
        if t.float:
            return put(from_float(floating(op, to_float(regs[i.rs1], t.bits), to_float(b, t.bits)), t.bits))
        return put(integer(op, operand(regs[i.rs1], t), operand(b, t), t))

    @staticmethod
    def cast(v, src, dst):
        if src.vector or dst.vector:
            raise Unsupported('a vector cast')
        x = to_float(v, src.bits) if src.float else (v & ((1 << src.bits) - 1) if src.unsigned else signed(v, src.bits))
        if dst.float:
            return from_float(float(x), dst.bits)
        if src.float:
            low, high = (0, (1 << dst.bits) - 1) if dst.unsigned else (-(1 << (dst.bits - 1)), (1 << (dst.bits - 1)) - 1)
            x = 0 if x != x else low if x <= low else high if x >= high else int(x)
        return x & ((1 << dst.bits) - 1)
