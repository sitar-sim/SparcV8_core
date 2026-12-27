#!/usr/bin/env python3
"""The C compiler's own tests (Ref ../README.md).

    python3 run_tests.py                  # everything
    python3 run_tests.py schedule codegen # only unit/test_schedule.py and unit/test_codegen.py
"""
import argparse
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import support  # noqa: E402


def unit_tests(names):
    unit = os.path.join(support.TESTS, 'unit')
    sys.path.insert(0, unit)
    found = sorted(f[len('test_'):-3] for f in os.listdir(unit) if f.startswith('test_') and f.endswith('.py'))
    for n in names:
        if n not in found:
            sys.exit('no unit/test_%s.py (there are: %s)' % (n, ', '.join(found)))
    suite = unittest.TestSuite(unittest.defaultTestLoader.loadTestsFromName('test_' + n) for n in names or found)
    return unittest.TextTestRunner(verbosity=1).run(suite).wasSuccessful()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('names', nargs='*', help='unit test files to run, without test_ and .py (default: all)')
    a = ap.parse_args()
    ok = unit_tests(a.names)
    print('PASS' if ok else 'FAIL')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
