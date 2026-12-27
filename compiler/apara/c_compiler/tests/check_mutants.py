#!/usr/bin/env python3
"""Tests the tests: plants one bug at a time in a copy of apcc.py, and
runs the compiler's tests on it. Each bug must make some test fail.

    python3 check_mutants.py               # all, about 10 minutes
    python3 check_mutants.py 'spill|save'  # those whose description matches
    python3 check_mutants.py --list

A bug that is not caught shows what the tests do not cover. When a new
rule or pass goes into the compiler, add a way of breaking it here. If
apcc.py changes so that a bug's text is no longer found, the script says
so, and the text must be brought up to date.
"""
import argparse
import multiprocessing
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

TESTS = os.path.dirname(os.path.abspath(__file__))
C_COMPILER = os.path.dirname(TESTS)
REPO = os.path.abspath(os.path.join(C_COMPILER, '..', '..', '..'))

# (stage, what is broken, the text in apcc.py, its replacement)
MUTANTS = [
    # the front end
    ('front end', 'a minus sign binds loosely', "['<<', '>>'], ['+', '-'], ['*', '/', '%'],",
     "['+', '-'], ['<<', '>>'], ['*', '/', '%'],"),
    ('front end', 'a hexadecimal literal loses a final f', "t = text.rstrip('uUlL')", "t = text.rstrip('uUlLfF')"),
    ('front end', 'a constant cast does not wrap', "    v &= (1 << to.bits) - 1\n    return v - (1 << to.bits) if to.signed and v >> (to.bits - 1) else v\n",
     "    return v\n"),
    ('front end', 'constant division rounds down', "q = abs(a) // abs(b) * (1 if (a < 0) == (b < 0) else -1)   # toward zero",
     "q = a // b"),
    ('front end', 'an inner scope leaks', "            if scoped:\n                self.scopes.pop()", "            if False:\n                self.scopes.pop()"),
    ('front end', 'initializers are little-endian', "shift = (8 - offset - ctype.size) * 8", "shift = offset * 8"),
    ('front end', 'the overlap of two globals is not seen', "if base < b + s and b < base + size:", "if base == b and s == 0:"),
    # code generation
    ('codegen', 'a narrow variable is not wrapped', "            if to.is_int and to.bits < 64:\n                return self.normalize(op, to)\n",
     ""),
    ('codegen', 'an unsigned value is sign-extended', "'($i64)' if to.signed else '($u64)', R(t.reg), shift", "'($i64)', R(t.reg), shift"),
    ('codegen', 'unsigned division is signed', "ct == U64 and op in ('/', '%', '>>')", "ct == U64 and op in ('>>',)"),
    ('codegen', 'an unsigned constant is ignored in the type', "else arith_type(a.ctype, self.type_of(right))\n            t = dest",
     "else self.promoted(a.ctype)\n            t = dest"),
    ('codegen', 'the sides of ?: are not converted', "self.move(out.reg, self.convert(b, ct).reg)", "self.move(out.reg, b.reg)"),
    ('codegen', '<= is inverted to >=', "'<=': '>', '>=': '<', '==': '!=', '!=': '=='}", "'<=': '>=', '>=': '<', '==': '!=', '!=': '=='}"),
    ('codegen', '&& evaluates like ||', "if (e.op == '&&') == when:", "if (e.op == '||') == when:"),
    ('codegen', 'the index of A[i++] += x is evaluated twice', "        if e.op != '=' and target.kind == 'index':\n            return self.update(",
     "        if False:\n            return self.update("),
    ('codegen', 'a kept index survives a change of its variable',
     "self.cse = {key: v for key, v in self.cse.items() if key[0] not in ins.dst}", "pass"),
    ('codegen', 'a kept index survives a label', "        self.code.append(Ins(name, kind='label'))\n        self.cse = {}\n",
     "        self.code.append(Ins(name, kind='label'))\n"),
    ('codegen', 'a constant shared by a loop is overwritten',
     "            t = self.temp(I64)\n            self.emit('+ %s ($i64) %s %s' % (R(t.reg), R(b.reg), R(idx.reg)), dst=[t.reg], src=[b.reg, idx.reg])\n            return t\n",
     "            self.emit('+ %s ($i64) %s %s' % (R(b.reg), R(b.reg), R(idx.reg)), dst=[b.reg], src=[b.reg, idx.reg])\n            return b\n"),
    ('codegen', 'a $set constant loses its third piece', "for k, v in pieces[1:]:", "for k, v in pieces[1:2]:"),
    ('codegen', 'minus zero is lost', "if e.op == '-' and ct.is_float:", "if e.op == '-' and ct.is_float and False:"),
    ('codegen', 'continue skips the step', "self.jump(self.loops[-1][1 if k == 'break' else 0])", "self.jump(self.loops[-1][1])"),
    # liveness and coloring
    ('allocation', 'liveness ignores the way back in a loop', "                out |= live_in[s]\n",
     "                out |= live_in[s] if s > i else set()\n"),
    ('allocation', 'a value may share a register with one alive', "                    edge(d, l)\n            dv = ",
     "                    edge(d, l) if len(out) < 12 else None\n            dv = "),
    ('allocation', 'any copy may be merged', "if ins.move and d == ins.move[0] and l == ins.move[1]:", "if ins.move and d == ins.move[0]:"),
    ('allocation', 'a group is not kept consecutive', "ks = [k + i for i in range(len(g))]", "ks = [k + i * (k % 2 + 1) for i in range(len(g))]"),
    ('allocation', 'registers of inline mcode are handed out', "colors = [r for r in c.colors if r not in f.reserved]", "colors = list(c.colors)"),
    ('allocation', 'the most used value is spilled first', "v = min(remaining, key=lambda v: (cost[v] / max(1, deg[v]), v))",
     "v = max((v for v in remaining if cost[v] < 1e9), key=lambda v: (cost[v], v), default=min(remaining))"),
    ('allocation', 'no store after a spilled value is written', "            if defs:\n                out.append(self.mem('$st",
     "            if False:\n                out.append(self.mem('$st"),
    ('allocation', 'a spilled float keeps 32 bits', "'$ld ($u64) %s [$r31 + %d]' % (R(t), off)", "'$ld ($u32) %s [$r31 + %d]' % (R(t), off)"),
    # calls and frames
    ('calls', 'nothing is saved around calls', "if l in saved and l not in ins.dst and color[l] in ins.clobber - ins.keep:", "if False:"),
    ('calls', 'a callee\'s own calls are forgotten', "            if not ins.intra:\n                writes |= ins.dst\n",
     "            if ins.kind != 'ctl':\n                writes |= ins.dst\n"),
    ('calls', 'arguments are moved one by one', "members = [Ins('+ $r%d ($i64) $r%d $r0' % pq, dst=[pq[0]], src=[pq[1]]) for pq in ins.pairs]",
     "members = [Ins('+ $r%d ($i64) $r%d $r0' % pq, dst=[pq[0]], src=[pq[1]]) for pq in ins.pairs[:1]]\n"
     "            block.extend(Node_([Ins('+ $r%d ($i64) $r%d $r0' % pq, dst=[pq[0]], src=[pq[1]])], len(block)) for pq in ins.pairs[1:])"),
    ('calls', 'the frame is not closed on a return', "if ins.kind == 'ctl' and ins.text == '$return' and f.frame:",
     "if ins.kind == 'ctl' and ins.text == '$return' and f.frame and ins is f.code[-1]:"),
    ('calls', 'local arrays start inside the slots', "array_base = (8 * f.slots + 31) & ~31", "array_base = (8 * f.slots) & ~31"),
    ('calls', 'the 64-call limit is off by one', "if chain(e) > RAS_DEPTH:", "if chain(e) > RAS_DEPTH + 1:"),
    # scheduling
    ('scheduling', 'a read may share the bundle of the write',
     "strict = bool(b.src & a.dst) or bool(b.dst & a.dst)\n            loose = bool(b.dst & a.src)",
     "strict = bool(b.dst & a.dst)\n            loose = bool(b.dst & a.src) or bool(b.src & a.dst)"),
    ('scheduling', 'a write may pass an earlier read', "loose = bool(b.dst & a.src)", "loose = False"),
    ('scheduling', 'two writes may change places', "strict = bool(b.src & a.dst) or bool(b.dst & a.dst)", "strict = bool(b.src & a.dst)"),
    ('scheduling', 'a load may pass an earlier store', "for y in b.loads + b.stores:", "for y in b.stores:"),
    ('scheduling', 'a store may pass an earlier load', "                for x in a.loads:\n                    for y in b.stores:",
     "                for x in a.loads:\n                    for y in []:"),
    ('scheduling', 'an index from memory changes the region',
     "            term = self.scaled(self.convert(self.gen(idx), I64), k)\n",
     "            self.last_region = region\n            term = self.scaled(self.convert(self.gen(idx), I64), k)\n            region = self.last_region\n"),
    ('scheduling', 'neighbouring bytes count as apart when they overlap', "return a[2][0] < b[2][1] and b[2][0] < a[2][1]", "return a[2][0] == b[2][0]"),
    ('scheduling', 'an address from a pointer is taken as harmless', "    if a is None or b is None:\n        return True", "    if a is None or b is None:\n        return False"),
    ('scheduling', 'work moves past the block\'s branch', "            if b.ctl and not strict:\n                loose = True   # nothing",
     "            if False:\n                loose = True   # nothing"),
    ('scheduling', 'five memory operations in a bundle', "if mem + x.mem > 4:", "if mem + x.mem > 5:"),
    ('scheduling', 'nothing is ever packed', "if slots + x.n > 8:", "if slots + x.n > 8 or cur:"),
    # directives
    ('directives', '__bundle accepts a read of an earlier write', "                if both:\n                    raise", "                if False:\n                    raise"),
    ('directives', '__unroll forgets the remainder', "if trip is None or trip % n:", "if trip is None:"),
    ('directives', '__unroll runs one group too many', "main_cond = Node('binary', line, op=c.op, left=shifted(n - 1)", "main_cond = Node('binary', line, op=c.op, left=shifted(n - 2)"),
    ('directives', 'a stepping load does not note its step', "dst=[t.reg] + written", "dst=[t.reg]"),
]


def try_mutant(number):
    """Returns (number, 'caught' | 'MISSED' | 'not found', by what, seconds)."""
    stage, what, old, new = MUTANTS[number]
    with open(os.path.join(C_COMPILER, 'apcc.py')) as f:
        source = f.read()
    if source.count(old) != 1:
        return number, 'not found', 'its text is in apcc.py %d times' % source.count(old), 0
    start = time.time()
    root = tempfile.mkdtemp(prefix='apcc_mutant_')
    try:
        there = os.path.join(root, 'compiler', 'apara')
        os.makedirs(there)
        shutil.copytree(C_COMPILER, os.path.join(there, 'c_compiler'), ignore=shutil.ignore_patterns('__pycache__', 'docs'))
        shutil.copy(os.path.join(C_COMPILER, '..', 'mcode.py'), there)
        for d in ('validation', 'model'):
            os.symlink(os.path.join(REPO, d), os.path.join(root, d))
        with open(os.path.join(there, 'c_compiler', 'apcc.py'), 'w') as f:
            f.write(source.replace(old, new))
        run = subprocess.Popen([sys.executable, '-B', os.path.join(there, 'c_compiler', 'tests', 'run_tests.py'), '-x', '-j', '1'],
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, start_new_session=True)
        try:
            out, _ = run.communicate(timeout=600)
        except subprocess.TimeoutExpired:
            os.killpg(run.pid, 9)
            return number, 'caught', 'the tests do not end', time.time() - start
        seconds = time.time() - start
        if run.returncode == 0:
            return number, 'MISSED', '', seconds
        # the test and its message, from the first failure
        name = re.search(r'^(?:FAIL|ERROR): (\S+ \(\S+\))', out, re.M)
        lines = [l for l in out.splitlines() if re.match(r'\S*(Error|Failure)\b.*:', l)]
        by = ' '.join(x for x in ((name.group(1) + ':') if name else '', lines[-1] if lines else '') if x)
        return number, 'caught', by or out.strip().splitlines()[0], seconds
    finally:
        shutil.rmtree(root, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('pattern', nargs='?', default='', help='only the bugs whose stage or description matches')
    ap.add_argument('--list', action='store_true')
    ap.add_argument('-j', '--jobs', type=int, default=max(1, min(4, (os.cpu_count() or 1) - 1)))
    a = ap.parse_args()
    chosen = [n for n, m in enumerate(MUTANTS) if re.search(a.pattern, m[0] + ': ' + m[1])]
    if a.list:
        print('\n'.join('%-11s %s' % MUTANTS[n][:2] for n in chosen))
        return 0
    bad = 0
    with multiprocessing.Pool(a.jobs) as pool:
        for n, verdict, by, seconds in pool.imap(try_mutant, chosen, chunksize=1):
            bad += verdict != 'caught'
            print('%-9s %-11s %s (%.0f s)%s' % (verdict, MUTANTS[n][0], MUTANTS[n][1], seconds, '\n%22s%s' % ('', by[:150]) if by else ''))
            sys.stdout.flush()
    print('%d of %d planted bugs caught' % (len(chosen) - bad, len(chosen)))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
