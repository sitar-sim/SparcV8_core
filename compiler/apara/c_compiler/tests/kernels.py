"""The repository's C kernels, put through both checkers: every C program
of validation/apara/ and validation/sparc_apara/, at -O0 and -O1. The
kernels' results are tested there, on the engine models. Here the
question is only whether the compiler kept their meaning."""
import os
import sys

import support
from support import REPO, apcc

sys.path.insert(0, os.path.join(REPO, 'validation', 'apara'))
import apara_vprj  # noqa: E402

FOLDERS = ('validation/apara', 'validation/sparc_apara')


def find():
    """[(C file, its .vprj or None)], as paths in the repository."""
    out = []
    for folder in FOLDERS:
        for path, dirs, files in os.walk(os.path.join(REPO, folder)):
            dirs[:] = sorted(d for d in dirs if d != 'build')
            for f in sorted(files):
                rel = os.path.relpath(os.path.join(path, f), REPO)
                if f.endswith('.c') and (folder == 'validation/apara' or f + '.h' in files):
                    v = rel[:-2] + '.vprj'
                    out.append((rel, v if folder == 'validation/apara' and os.path.exists(os.path.join(REPO, v)) else None))
    return out


def runs_of(r, vprj):
    """The threads a .vprj starts, as [(entry, registers)]."""
    d = apara_vprj.parse(os.path.join(REPO, vprj))
    out = []
    for t, name in enumerate((d['THREADS'] or r.entries[0]).split()):
        regs = {what: value for kind, thread, what, value, _, _ in d['INIT'] if kind == 'reg' and thread == t}
        out.append((name if name in r.entries else r.entries[0], regs))
    return out


def check(source, vprj):
    """Returns (ok, message)."""
    with open(os.path.join(REPO, source)) as f:
        text = f.read()
    counts = {}
    try:
        for level in (0, 1):
            runs = None
            if vprj:
                runs = runs_of(apcc.compile_source(text, source, level), vprj)
            r = support.compile_checked(text, source, runs, optimize=level)
            for k, v in r.checked.items():
                counts[k] = counts.get(k, 0) + v
    except (apcc.CompileError, AssertionError) as e:
        return False, '%s: %s' % (source, e.args[0])
    return True, '%s: %d bundles, %d reordered pairs of accesses judged by a run, %d not judged' % (
        source, counts['bundles'], counts['swapped'] - counts['unproved'], counts['unproved'])
