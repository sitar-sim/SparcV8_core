#!/usr/bin/env python3
"""Runs the C tests of the engine suites on the host, as an independent check
of the tests and of the compiler.

    python3 validation/apara/check_c_on_host.py                      # every C test
    python3 validation/apara/check_c_on_host.py validation/apara/c_stack ...

Each C test's program is compiled with the host's C compiler and
compiler/apara/c_compiler/include/apara.h (which defines the engine's
intrinsics in plain C), and its entry functions are run one after another,
thread by thread, with the arguments the .vprj's INIT gives them. Its global
variables are then laid out as in the engine's DMEM (big-endian, at the
addresses apcc.py gives them), and compared with the .vprj's RESULTS.

The host shares no code with apcc.py, so a test that passes both here and
on the engine has expected results that two different implementations of
C agree on. Skipped: programs with inline mcode (__asm__), which only the
engine runs, and tests that expect a thread to stop with an error (such as
the 64-call limit), which the host does not have.
"""
import os
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, 'compiler', 'apara', 'c_compiler'))
import apara_vprj  # noqa: E402
import apcc  # noqa: E402

CC = os.environ.get('HOST_CC', 'gcc')


def find_tests(paths):
    out = []
    for p in paths:
        if p.endswith('.vprj'):
            out.append(p)
            continue
        for root, dirs, files in os.walk(p):
            dirs[:] = sorted(d for d in dirs if d != 'build')
            out += [os.path.join(root, f) for f in sorted(files) if f.endswith('.vprj')]
    return [t for t in out if apara_vprj.parse(t)['SOURCES'].endswith('.c')]


def c_type(ct):
    return repr(ct) if not ct.is_float else ('float' if ct.bits == 32 else 'double')


def check(vprj):
    """Returns (status, message): status PASS, FAIL or SKIP."""
    d = apara_vprj.parse(vprj)
    src = os.path.join(os.path.dirname(vprj), d['SOURCES'])
    text = open(src).read()
    if '__asm__' in text or 'asm(' in text:
        return 'SKIP', 'inline mcode'
    if any(e[0] == 'error' and e[3] != 0x2000000 for e in d['RESULTS']):
        return 'SKIP', 'expects a thread to stop with an error'
    r = apcc.compile_source(text, src)
    funcs = {n: f.node for n, f in r.functions.items()}
    threads = (d['THREADS'] or r.entries[0]).split()
    calls = []
    for t, name in enumerate(threads):
        if name not in funcs:
            return 'SKIP', 'thread %d starts at an address, not at a function' % t
        args = []
        for k, (pt, pn) in enumerate(funcs[name].params):
            v = next((e[3] for e in d['INIT'] if e[0] == 'reg' and e[1] == t and e[2] == k + 1), 0)
            args.append('(%s) %dLL' % (c_type(pt), v - (1 << 64) if v >> 63 else v))
        calls.append('\t%s(%s);' % ('kernel_main' if name == 'main' else name, ', '.join(args)))
    prints = []
    for name, (off, ct, dims) in sorted(r.globals.items()):
        n = 1
        for x in dims:
            n *= x
        base = '((%s*) &%s)' % (c_type(ct), name)
        if ct.is_float:
            fmt = 'printf("%s %%d %%u\\n", i, (unsigned) __u.u);' if ct.bits == 32 else \
                  'printf("%s %%d %%llu\\n", i, (unsigned long long) __u.u);'
            utype = 'uint32_t' if ct.bits == 32 else 'uint64_t'
            prints.append('\tfor (int i = 0; i < %d; i++) { union { %s f; %s u; } __u; __u.f = %s[i]; %s }'
                          % (n, c_type(ct), utype, base, fmt % name))
        else:
            prints.append('\tfor (int i = 0; i < %d; i++) printf("%s %%d %%lld\\n", i, (long long) %s[i]);'
                          % (n, name, base))
    harness = ('#include <stdio.h>\n#include "apara.h"\n#define main kernel_main\n#include "%s"\n#undef main\n'
               'int main(void)\n{\n%s\n%s\n\treturn 0;\n}\n') % (os.path.abspath(src), '\n'.join(calls), '\n'.join(prints))
    with tempfile.TemporaryDirectory() as tmp:
        c_file, exe = os.path.join(tmp, 'host.c'), os.path.join(tmp, 'host')
        with open(c_file, 'w') as f:
            f.write(harness)
        cc = subprocess.run([CC, '-std=gnu11', '-O1', '-fwrapv', '-w', '-I',
                             os.path.join(REPO, 'compiler', 'apara', 'c_compiler', 'include'), c_file, '-o', exe, '-lm'],
                            capture_output=True, text=True)
        if cc.returncode:
            return 'FAIL', 'the host compiler failed: ' + cc.stderr.strip().splitlines()[0]
        run = subprocess.run([exe], capture_output=True, text=True, timeout=60)
        if run.returncode:
            return 'FAIL', 'the host program failed (%d)' % run.returncode
    # DMEM as the engine lays it out: each element big-endian at its address
    dmem = bytearray(apcc.DMEM_SIZE)
    for line in run.stdout.splitlines():
        name, i, v = line.split()
        off, ct, dims = r.globals[name]
        size = ct.size
        v = int(v) & ((1 << (8 * size)) - 1)
        a = off + int(i) * size
        dmem[a:a + size] = v.to_bytes(size, 'big')
    bad = []
    for kind, t, what, value, mask, n in d['RESULTS']:
        if kind != 'mem':
            continue
        a = apara_vprj.address(what, r.symbols)
        got = struct.unpack('>Q', bytes(dmem[a:a + 8]))[0]
        m = 0xFFFFFFFFFFFFFFFF if mask is None else mask
        if (got ^ value) & m:
            bad.append('m[%s] = 0x%x, expected 0x%x' % (what, got, value))
    if bad:
        return 'FAIL', '; '.join(bad[:3]) + (' ...' if len(bad) > 3 else '')
    return 'PASS', ''


def main():
    paths = sys.argv[1:] or [os.path.join(HERE, d) for d in sorted(os.listdir(HERE))
                             if os.path.isdir(os.path.join(HERE, d)) and d != 'build']
    counts = {'PASS': 0, 'FAIL': 0, 'SKIP': 0}
    for t in find_tests(paths):
        status, msg = check(t)
        counts[status] += 1
        print('%-4s  %s%s' % (status, os.path.relpath(t, HERE), ('  (%s)' % msg) if msg else ''))
    print('\nhost check: %d passed, %d failed, %d skipped' % (counts['PASS'], counts['FAIL'], counts['SKIP']))
    return 1 if counts['FAIL'] else 0


if __name__ == '__main__':
    sys.exit(main())
