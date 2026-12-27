#!/usr/bin/env python3
"""run_tests.py: the tests of the APARA assembler and its tools.

    run_tests.py [-v] [name...]       e.g. run_tests.py test_errors

Every test_*.py here, or the ones named. Ref README.md.
"""
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)


def main():
    names = [a for a in sys.argv[1:] if a != '-v']
    loader = unittest.defaultTestLoader
    suite = loader.loadTestsFromNames(names) if names else loader.discover(HERE)
    return 0 if unittest.TextTestRunner(verbosity=2 if '-v' in sys.argv else 1).run(suite).wasSuccessful() else 1


if __name__ == '__main__':
    sys.exit(main())
