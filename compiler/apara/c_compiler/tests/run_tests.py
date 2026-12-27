#!/usr/bin/env python3
"""The C compiler's own tests (Ref ../README.md).

    python3 run_tests.py                  # everything, about a minute
    python3 run_tests.py schedule codegen # only unit/test_schedule.py and unit/test_codegen.py
    python3 run_tests.py kernels          # only the repository's kernels, through the checkers
    python3 run_tests.py --long           # 3000 random programs instead of 100, about 20 minutes
    python3 run_tests.py -v               # also one line for each part that passes
"""
import argparse
import io
import multiprocessing
import os
import shutil
import sys
import time
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import support  # noqa: E402
import kernels  # noqa: E402

DOCS = os.path.join(os.path.dirname(support.TESTS), 'docs')
sys.path.insert(0, DOCS)
for _folder in ('unit', 'limits', 'random_programs'):
    sys.path.insert(0, os.path.join(support.TESTS, _folder))
import limits  # noqa: E402
import generator  # noqa: E402
import judge  # noqa: E402
import random_test  # noqa: E402

UNIT = os.path.join(support.TESTS, 'unit')


# Each part of the work is (kind, argument). It runs in a process of its
# own, and returns (passed, message, number of tests).

def unit_part(name):
    """One test class, 'test_schedule.MemoryOrder'."""
    out = io.StringIO()
    suite = unittest.defaultTestLoader.loadTestsFromName(name)
    r = unittest.TextTestRunner(stream=out, verbosity=0).run(suite)
    return r.wasSuccessful(), name if r.wasSuccessful() else '%s\n%s' % (name, out.getvalue()), r.testsRun


def kernel_part(arg):
    ok, message = kernels.check(*arg)
    return ok, message, 1


def limit_part(number):
    return limits.check(number) + (1,)


def random_part(what):
    """A program of random_programs/found/, or ten seeds from `what` on."""
    if isinstance(what, str):
        with open(what) as f:
            verdict, message = random_test.try_program(f.read())
        return verdict == 'ok', '%s: %s %s' % (os.path.relpath(what, support.TESTS), verdict, message), 1
    bad = []
    for seed in range(what, what + 10):
        verdict, message = random_test.try_program(generator.program(seed))
        if verdict not in ('ok', 'too large'):
            bad.append('random program %d: %s: %s' % (seed, verdict, message))
    return not bad, '\n      '.join(bad) or 'random programs %d to %d' % (what, what + 9), 10


def document_part(_):
    """The design document must match the compiler."""
    import make_design
    bad = make_design.check()
    return not bad, '%s\n      (python3 docs/make_design.py rebuilds the document)' % '\n      '.join(bad), 1


KINDS = {'unit': unit_part, 'kernels': kernel_part, 'limits': limit_part, 'random': random_part, 'document': document_part}


def run_part(part):
    kind, arg = part
    try:
        return (kind,) + KINDS[kind](arg)
    except Exception as e:    # a test that breaks is a failure, not the end of the run
        return kind, False, '%s %s: %s: %s' % (kind, arg, type(e).__name__, e), 1


def unit_files():
    return sorted(f[len('test_'):-3] for f in os.listdir(UNIT) if f.startswith('test_') and f.endswith('.py'))


def parts_of(names, long):
    parts = []
    if not names or 'random' in names:   # first, since they take longest
        parts += [('random', f) for f in random_test.found()]
        parts += [('random', seed) for seed in range(0, 3000 if long else 100, 10)]
    for f in unit_files():
        if not names or f in names or 'unit' in names:
            module = __import__('test_' + f)
            for n, c in sorted(vars(module).items()):
                if isinstance(c, type) and issubclass(c, unittest.TestCase) and c.__module__ == module.__name__:
                    parts.append(('unit', 'test_%s.%s' % (f, n)))
    if not names or 'kernels' in names:
        parts += [('kernels', k) for k in kernels.find()]
    if (not names or 'document' in names) and os.path.exists(DOCS):   # check_mutants.py leaves the document out
        parts += [('document', None)]
    if not names or 'limits' in names:
        parts += [('limits', n) for n in range(len(limits.LIMITS) + len(limits.WORKS))]
    return parts


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('names', nargs='*', help='what to run: unit, kernels, limits, random, document, or a unit test file '
                                             'without test_ and .py (default: all)')
    ap.add_argument('--long', action='store_true', help='many more random programs')
    ap.add_argument('-j', '--jobs', type=int, default=max(1, min(4, (os.cpu_count() or 1) - 1)),
                    help='processes to use (default: one less than the cores, at most 4)')
    ap.add_argument('-v', '--verbose', action='store_true')
    ap.add_argument('-x', '--stop', action='store_true', help='stop at the first failure, quick parts first')
    a = ap.parse_args()
    known = list(KINDS) + unit_files()
    for n in a.names:
        if n not in known:
            ap.error('no tests called %s (there are: %s)' % (n, ', '.join(known)))
    parts = parts_of(a.names, a.long)
    if a.stop:
        parts.sort(key=lambda p: ('unit', 'limits', 'kernels', 'random', 'document').index(p[0]))
    start = time.time()
    totals, failed = {}, 0
    with multiprocessing.Pool(a.jobs) as pool:
        for kind, ok, message, count in pool.imap_unordered(run_part, parts):
            passed, tests = totals.get(kind, (0, 0))
            totals[kind] = (passed + (count if ok else 0), tests + count)
            if not ok:
                failed += 1
                print('FAIL  %s' % message)
                if a.stop:
                    pool.terminate()
                    break
            elif a.verbose:
                print('ok    %s' % message)
            sys.stdout.flush()
    if not shutil.which(judge.CC):
        print('note: no host C compiler (%s), so random programs were compared only with themselves' % judge.CC)
    for kind in KINDS:
        if kind in totals:
            print('%-10s %d/%d passed' % ((kind,) + totals[kind]))
    print('%s (%.0f s)' % ('FAIL' if failed else 'PASS', time.time() - start))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
