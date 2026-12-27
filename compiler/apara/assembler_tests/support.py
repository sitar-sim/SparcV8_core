"""Shared by the assembler's tests."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.dirname(HERE)
sys.path.insert(0, TOOLS)
import mcode  # noqa: E402


def words(source):
    return [w for _, w in mcode.object_words(mcode.assemble(source)[0])]


def branch(source):
    return [i for b in mcode.assemble(source)[0] for i in b.instructions if i.op == 'BRANCH'][0]


def fails(test, source, fragment):
    """The source must not assemble, with `fragment` in the message."""
    with test.assertRaises(mcode.AsmError, msg=source) as e:
        mcode.check_size(mcode.assemble(source)[0])
    test.assertIn(fragment, e.exception.message, source)
