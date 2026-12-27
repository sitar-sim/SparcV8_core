#!/usr/bin/env python3
"""The C compiler's own tests (Ref ../README.md).

    python3 run_tests.py                  # everything, about a minute
    python3 run_tests.py schedule codegen # only unit/test_schedule.py and unit/test_codegen.py
    python3 run_tests.py kernels          # only the repository's kernels, through the checkers
    python3 run_tests.py -v               # also one line for each part that passes
"""
import argparse
import io
import multiprocessing
import os
import sys
import time
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import support  # noqa: E402
import kernels  # noqa: E402

UNIT = os.path.join(support.TESTS, 'unit')
sys.path.insert(0, UNIT)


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


KINDS = {'unit': unit_part, 'kernels': kernel_part}


def run_part(part):
    kind, arg = part
    try:
        return (kind,) + KINDS[kind](arg)
    except Exception as e:    # a test that breaks is a failure, not the end of the run
        return kind, False, '%s %s: %s: %s' % (kind, arg, type(e).__name__, e), 1


def unit_files():
    return sorted(f[len('test_'):-3] for f in os.listdir(UNIT) if f.startswith('test_') and f.endswith('.py'))


def parts_of(names):
    parts = []
    for f in unit_files():
        if not names or f in names or 'unit' in names:
            module = __import__('test_' + f)
            for n, c in sorted(vars(module).items()):
                if isinstance(c, type) and issubclass(c, unittest.TestCase) and c.__module__ == module.__name__:
                    parts.append(('unit', 'test_%s.%s' % (f, n)))
    if not names or 'kernels' in names:
        parts += [('kernels', k) for k in kernels.find()]
    return parts


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('names', nargs='*', help='what to run: unit, kernels, or a unit test file without test_ and .py '
                                             '(default: all)')
    ap.add_argument('-j', '--jobs', type=int, default=max(1, min(4, (os.cpu_count() or 1) - 1)),
                    help='processes to use (default: one less than the cores, at most 4)')
    ap.add_argument('-v', '--verbose', action='store_true')
    a = ap.parse_args()
    known = ['unit', 'kernels'] + unit_files()
    for n in a.names:
        if n not in known:
            ap.error('no tests called %s (there are: %s)' % (n, ', '.join(known)))
    start = time.time()
    totals, failed = {}, 0
    with multiprocessing.Pool(a.jobs) as pool:
        for kind, ok, message, count in pool.imap_unordered(run_part, parts_of(a.names)):
            passed, tests = totals.get(kind, (0, 0))
            totals[kind] = (passed + (count if ok else 0), tests + count)
            if not ok:
                failed += 1
                print('FAIL  %s' % message)
            elif a.verbose:
                print('ok    %s' % message)
            sys.stdout.flush()
    for kind in KINDS:
        if kind in totals:
            print('%-10s %d/%d passed' % ((kind,) + totals[kind]))
    print('%s (%.0f s)' % ('FAIL' if failed else 'PASS', time.time() - start))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
