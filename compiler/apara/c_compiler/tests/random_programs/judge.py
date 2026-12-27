"""Judges one C program: does the compiled program do what C says?

- The host's C compiler gives the right answer (skipped if there is none).
- The program is compiled at -O0 and -O1, through both checkers, and run
  in the tests' interpreter.
- If the engine's cpp_model is built, it runs both as well.
- With $MCODE_RUN naming the reference simulator, a program that does not
  use what is known to differ there is compared on it too.

A failure says where to look. An allocation or scheduling error comes from
a checker. If -O0 is already wrong, the fault is in the front end, or in
code generation. If only a simulator differs from the interpreter on the
same mcode, the fault is not in the compiler.
"""
import os
import re
import shutil
import subprocess
import tempfile

from support import C_COMPILER, REPO, apcc, compile_checked, mcode
from checkers import allocation_check, bundle_check, interpreter

CC = os.environ.get('HOST_CC', 'gcc')
MODEL = os.path.join(REPO, 'model', 'system_models', 'apara', 'cpp_model', 'executable', 'apara_sim_cpp')
TOO_LARGE = ('IMEM words', 'the program is too large', 'frame slots', 'too many values', 'consecutive free registers')


class Failure(Exception):
    """args: (what kind of failure, message)."""


def elements(ct, dims):
    n = 1
    for d in dims:
        n *= d
    return n, ct.size


def host_values(src, globals_, folder):
    """{(name, index): the element's bits}, as the host computes them. It
    refuses a program that reads a variable before it is set, since C does
    not say what that gives."""
    prints = []
    for name, (_, ct, dims) in globals_.items():
        n, size = elements(ct, dims)
        prints.append('show("%s", &%s, %d, %d);' % (name, name, n, size))
    text = ('#include <stdio.h>\n#include "apara.h"\n#define main program_main\n%s\n#undef main\n'
            'static void show(const char* name, const void* p, int n, int size)\n{\n'
            '    const unsigned char* b = p;\n    for (int i = 0; i < n; i++) {\n        printf("%%s %%d ", name, i);\n'
            '        for (int k = size - 1; k >= 0; k--) printf("%%02x", b[i * size + k]);\n        puts("");\n    }\n}\n'
            'int main(void)\n{\n    program_main();\n    %s\n    return 0;\n}\n') % (src, '\n    '.join(prints))
    c_file, exe = os.path.join(folder, 'host.c'), os.path.join(folder, 'host')
    with open(c_file, 'w') as f:
        f.write(text)
    cc = subprocess.run([CC, '-std=gnu11', '-O1', '-fwrapv', '-Werror=return-type', '-Werror=uninitialized',
                         '-I', os.path.join(C_COMPILER, 'include'), c_file, '-o', exe, '-lm'], capture_output=True, text=True)
    if cc.returncode:
        raise Failure('host', 'the host compiler refused it: ' + cc.stderr[:300])
    run = subprocess.run([exe], capture_output=True, text=True, timeout=20)
    if run.returncode:
        raise Failure('host', 'the host program stopped with %d' % run.returncode)
    return {(n, int(i)): int(v, 16) for n, i, v in (l.split() for l in run.stdout.splitlines())}


def values(memory, globals_):
    out = {}
    for name, (off, ct, dims) in globals_.items():
        n, size = elements(ct, dims)
        for i in range(n):
            out[(name, i)] = int.from_bytes(memory[off + i * size:off + (i + 1) * size], 'big')
    return out


def model_files(r, folder):
    bundles, labels, _ = mcode.assemble(r.mcode)
    p = os.path.join(folder, 'p')
    with open(p + '.obj', 'w') as f:
        f.write(mcode.format_object(mcode.object_words(bundles)))
    with open(p + '.data', 'w') as f:
        f.write(''.join(l + '\n' for l in r.data_lines) or '0: 0x0\n')
    with open(p + '.regs', 'w') as f:      # register numbers are hexadecimal
        f.write('0 1f 0x%x\n' % r.stack_tops[0] if r.stack_tops else '0 1 0x0\n')
    return ['-p', '0x%x' % labels['main'], '-i', p + '.obj', '-d', p + '.data', '-a', p + '.regs'], p + '.results'


def model_memory(r, folder):
    """DMEM after a run on the engine's cpp_model."""
    args, results = model_files(r, folder)
    subprocess.run([MODEL] + args + ['--dump-results', results], capture_output=True, text=True, timeout=60)
    with open(results) as f:
        text = f.read()
    m = re.search(r'thread 0 halted, ERROR (0x[0-9a-f]+)', text)
    if not m or int(m.group(1), 16) != interpreter.HALTED:
        raise Failure('model', 'the cpp_model: %s' % (m.group(0) if m else 'no result'))
    memory = bytearray(interpreter.DMEM_SIZE)
    for line in text.splitlines():
        f = line.split()
        if len(f) > 3 and f[1] == 'mem':
            memory[int(f[2], 16) * 8:int(f[2], 16) * 8 + 8] = int(f[3], 16).to_bytes(8, 'big')
    return memory


def reference_agrees(r):
    """Whether the program keeps clear of what the reference simulator does
    differently (Ref docs/source/apara/deviations.md): nested calls (1),
    4-byte loads (2), float tests (6), conversions from and to floats (9),
    and negative steps (12). Its IMEM also ends at 2048 words."""
    nested = any(f.calls for n, f in r.functions.items() if n not in r.entries)
    words = len(mcode.object_words(mcode.assemble(r.mcode)[0]))
    return not nested and words <= 2048 and not re.search(
        r'\$cast \(\$f|\$cast \S+ \S+ \(\$f|\$ld \(\$[iuf]32\)|(\?|\$cmov) \(\$f|--\d', r.mcode)


def check_reference(r, folder):
    """The reference simulator against the results model_memory left."""
    args, results = model_files(r, folder)
    run = subprocess.run([os.environ['MCODE_RUN']] + args + ['-r', results], capture_output=True, text=True, timeout=60,
                         cwd=folder)
    bad = [l for l in (run.stdout + run.stderr).splitlines() if 'PostCondition' in l and 'expected' in l]
    if bad:
        raise Failure('reference', 'the reference simulator: ' + bad[0])


def compile_program(src, level):
    """Compiles, with the checkers. A __bundle or __unroll that the compiler
    refuses, with a reason, is taken out, since refusing is allowed."""
    while True:
        try:
            return compile_checked(src, 'random.c', optimize=level)
        except allocation_check.CheckError as e:
            raise Failure('allocation', '-O%d: %s' % (level, e))
        except bundle_check.CheckError as e:
            raise Failure('scheduling', '-O%d: %s' % (level, e))
        except apcc.CompileError as e:
            word = next((w for w in ('__bundle', '__unroll') if w + ':' in e.message), None)
            if not word or word not in src:
                raise
            lines = src.split('\n')
            k = e.line - 1
            if word not in lines[k]:
                k = max(i for i in range(e.line) if word in lines[i])
            lines[k] = re.sub(r'__bundle|__unroll\(\d+\)', '', lines[k])
            src = '\n'.join(lines)


def judge(src):
    """Returns 'ok', or 'too large'. Raises Failure."""
    folder = tempfile.mkdtemp(prefix='apcc_')
    try:
        want = None
        for level in (0, 1):
            try:
                r = compile_program(src, level)
            except apcc.CompileError as e:
                if any(t in e.message for t in TOO_LARGE):
                    return 'too large'
                raise Failure('refused', '-O%d: %s' % (level, e.args[0]))
            m = interpreter.Machine(mcode.assemble(r.mcode)[0], bundle_check.memory_of(r))
            error = m.run('main', {31: r.stack_tops[0]} if r.uses_stack else {}, None, 1000000)
            if error != interpreter.HALTED:
                raise Failure('stopped', '-O%d: ERROR 0x%x' % (level, error))
            got = values(m.memory, r.globals)
            if want is None:
                want = host_values(src, r.globals, folder) if shutil.which(CC) else got
            bad = [k for k in want if want[k] != got[k]]
            if bad:
                raise Failure('wrong', '-O%d: %s[%d] is 0x%x, and should be 0x%x' % (
                    (level,) + bad[0] + (got[bad[0]], want[bad[0]])))
            if os.path.exists(MODEL):
                if values(model_memory(r, folder), r.globals) != got:
                    raise Failure('model', '-O%d: the cpp_model and the interpreter differ' % level)
                if os.environ.get('MCODE_RUN') and reference_agrees(r):
                    check_reference(r, folder)
        return 'ok'
    finally:
        shutil.rmtree(folder, ignore_errors=True)
