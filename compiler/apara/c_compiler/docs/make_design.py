#!/usr/bin/env python3
"""Builds apcc_design.pdf, and checks that it still describes the compiler.

    python3 make_design.py           # writes listings/, then the PDF (needs pdflatex)
    python3 make_design.py --check   # changes nothing (part of tests/run_tests.py)

The listings in the document are the compiler's real output. The check
fails if they have changed, if the text names a function, test, file or
rule that does not exist, or if the PDF is older than its sources.
"""
import argparse
import hashlib
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
C_COMPILER = os.path.dirname(HERE)
REPO = os.path.abspath(os.path.join(C_COMPILER, '..', '..', '..'))
LISTINGS = os.path.join(HERE, 'listings')
sys.path.insert(0, C_COMPILER)
import apcc  # noqa: E402

FOLLOWED = '''int32_t A[8] = {1, 2, 3, 4, 5, 6, 7, 8};
int64_t total;

int64_t scale(int64_t x) {
    return 3 * x + 1;
}

void main(void) {
    int64_t s = 0;
    for (int64_t i = 0; i < 8; i++)
        s += scale(A[i]);
    total = s;
}
'''

FIB = '''int64_t r;

int64_t fib(int64_t n) {
    if (n < 2) return n;
    return fib(n - 1) + fib(n - 2);
}

void main(void) {
    r = fib(10);
}
'''

PACKED = '''int64_t A[4] = {1, 2, 3, 4};
int64_t B[4];

void main(void) {
    B[0] = A[0] * A[1];
    B[1] = A[2] + 5;
    A[3] = B[0] - 1;
}
'''

INDEX = '''int64_t A[4];
int64_t B[4] = {3, 2, 1, 0};
int64_t r;

void main(void) {
    A[B[3]] = 50;
    r = A[0];
}
'''


def compile_stages(src):
    stages = {}

    def trace(stage, f, code):
        if f is not None:
            stages[(stage, f.name)] = [show(i) for i in code]
            if stage == 'generated':
                stages[('live', f.name)] = [sorted(r for r in live if r >= apcc.VBASE) for live in apcc.liveness(code)]
    return apcc.compile_source(src, 'example.c', trace=trace), stages


def show(i):
    if i.kind == 'label':
        return i.text + ':'
    text = {'entry': '(entry)', 'par': '(arguments of %s: %s)' % (i.call, ', '.join('{v%d}' % a for a in i.args or []))}
    text = text.get(i.kind, i.text) if i.kind != 'par' or not i.text else i.text
    return '    ' + re.sub(r'\{(v\d+)\}', r'\1', text)


def program_text(r):
    """The mcode, without the DMEM map at its top."""
    return r.mcode.split('not this file.\n\n')[1]


def listings():
    """{file name: text}"""
    out = {'followed.c': FOLLOWED, 'fib.c': FIB, 'packed.c': PACKED, 'index.c': INDEX}
    r, s = compile_stages(FOLLOWED)
    out['followed_generated.txt'] = '\n'.join(s[('generated', 'main')] + [''] + s[('generated', 'scale')]) + '\n'
    out['followed_live.txt'] = ''.join(('%-44s %s' % (t, ' '.join('v%d' % v for v in live))).rstrip() + '\n' for t, live in
                                       zip(s[('generated', 'main')], s[('live', 'main')]))
    out['followed_finished.txt'] = '\n'.join(s[('finished', 'main')] + [''] + s[('finished', 'scale')]) + '\n'
    out['followed_mcode.txt'] = program_text(r)
    out['followed_report.txt'] = r.report
    r, s = compile_stages(FIB)
    out['fib_finished.txt'] = '\n'.join(s[('finished', 'fib')]) + '\n'
    out['fib_mcode.txt'] = program_text(r)
    r, s = compile_stages(PACKED)
    out['packed_finished.txt'] = '\n'.join(s[('finished', 'main')]) + '\n'
    out['packed_mcode.txt'] = program_text(r)
    out['index_mcode.txt'] = program_text(compile_stages(INDEX)[0])
    return out


def read(*path):
    with open(os.path.join(*path)) as f:
        return f.read()


def sources_hash():
    h = hashlib.sha256(read(HERE, 'apcc_design.tex').encode())
    for name in sorted(os.listdir(LISTINGS)):
        h.update(name.encode() + read(LISTINGS, name).encode())
    return h.hexdigest()


def check():
    """What is out of date, as a list of messages."""
    bad = []
    fresh = listings()
    for name in sorted(set(fresh) | set(os.listdir(LISTINGS))):
        if name not in fresh or not os.path.exists(os.path.join(LISTINGS, name)) or read(LISTINGS, name) != fresh[name]:
            bad.append('listings/%s is not what the compiler gives now' % name)
    tex = re.sub(r'(?<!\\)%.*|\\newcommand.*', '', read(HERE, 'apcc_design.tex'))
    unescape = lambda t: t.replace('\\_', '_')
    source = read(C_COMPILER, 'apcc.py')
    for name in sorted(set(re.findall(r'\\fn\{([^}]*)\}', tex))):
        if not re.search(r'^\s*(def|class) %s\b' % re.escape(unescape(name)), source, re.M):
            bad.append('apcc.py has no %s' % unescape(name))
    unit = os.path.join(C_COMPILER, 'tests', 'unit')
    for file, name in sorted(set(re.findall(r'\\test\{([^}]*)\}\{([^}]*)\}', tex))):
        path = os.path.join(unit, 'test_%s.py' % unescape(file))
        if not os.path.exists(path) or not re.search(r'^\s*(def|class) %s\b' % re.escape(unescape(name)), read(path), re.M):
            bad.append('tests/unit/test_%s.py has no %s' % (unescape(file), unescape(name)))
    for path in sorted(set(re.findall(r'\\file\{([^}]*)\}', tex))):
        if not any(os.path.exists(os.path.join(root, unescape(path))) for root in (C_COMPILER, REPO)):
            bad.append('there is no %s' % unescape(path))
    rules = re.findall(r'\\defrule\{(\d+)\}', tex)
    if rules != [str(n) for n in range(1, len(rules) + 1)]:
        bad.append('the rules are not numbered 1, 2, 3, ...')
    table = tex.split('\\label{sec:changes}')[-1]
    for n in rules:
        if '\\rul{%s}' % n not in table:
            bad.append('rule R%s is not in the table of changes' % n)
    cited = set(re.findall(r'\\rul\{(\d+)\}', tex))
    for folder, _, files in os.walk(os.path.join(C_COMPILER, 'tests')):
        for f in files:
            if f.endswith('.py'):
                cited |= set(re.findall(r'\bR(\d+)\b', read(folder, f)))
    bad += ['a rule R%s is cited, and does not exist' % n for n in sorted(cited - set(rules), key=int)]
    pdf = os.path.join(HERE, 'apcc_design.pdf')
    if not os.path.exists(pdf):
        bad.append('there is no apcc_design.pdf')
    else:
        with open(pdf, 'rb') as f:
            if sources_hash().encode() not in f.read():
                bad.append('apcc_design.pdf is older than its sources')
    return bad


def build():
    os.makedirs(LISTINGS, exist_ok=True)
    fresh = listings()
    for name in os.listdir(LISTINGS):
        if name not in fresh:
            os.remove(os.path.join(LISTINGS, name))
    for name, text in fresh.items():
        with open(os.path.join(LISTINGS, name), 'w') as f:
            f.write(text)
    line = '\\def\\sourceshash{%s}\\input{apcc_design}' % sources_hash()
    for _ in range(3):   # the contents and the references need three passes
        run = subprocess.run(['pdflatex', '-interaction=nonstopmode', '-halt-on-error', '-jobname=apcc_design', line],
                             cwd=HERE, capture_output=True, text=True, errors='replace')
        if run.returncode:
            print(run.stdout[-3000:])
            return 1
    with open(os.path.join(HERE, 'apcc_design.log'), errors='replace') as f:
        log = f.read()
    for l in re.findall(r'^(?:LaTeX Warning: .*|Overfull \\hbox.*)$', log, re.M):
        print(l)
    for ext in ('aux', 'log', 'out', 'toc'):
        if os.path.exists(os.path.join(HERE, 'apcc_design.' + ext)):
            os.remove(os.path.join(HERE, 'apcc_design.' + ext))
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check', action='store_true')
    a = ap.parse_args()
    if not a.check and build():
        return 1
    bad = check()
    print('\n'.join(bad) or 'apcc_design.pdf is up to date')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
