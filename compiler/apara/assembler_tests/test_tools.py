"""The command-line tools: apara_as.py, apara_dis.py, apara_obj_to_c.py."""
import os
import subprocess
import sys
import tempfile
import unittest

from support import TOOLS


class Tools(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)

    def path(self, name):
        return os.path.join(self.folder.name, name)

    def write(self, name, content):
        with open(self.path(name), 'wb') as f:
            f.write(content if isinstance(content, bytes) else content.encode())
        return self.path(name)

    def read(self, name):
        with open(self.path(name)) as f:
            return f.read()

    def run_tool(self, tool, *args):
        r = subprocess.run([sys.executable, os.path.join(TOOLS, tool)] + list(args),
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True)
        self.assertNotIn('Traceback', r.stderr)
        return r

    def test_assemble_and_disassemble(self):
        source = self.write('p.mcode', 'a: || $set $r1 0 5 ; b: || ? ($i64) $r1 > --1 $goto b ; || $halt ;')
        r = self.run_tool('apara_as.py', source, '--aligned', self.path('a.mcode'), '--listing', self.path('p.lst'))
        self.assertEqual((r.returncode, r.stderr), (0, ''))
        self.assertEqual(self.run_tool('apara_as.py', self.path('a.mcode')).returncode, 0)
        self.assertEqual(self.read('a.obj'), self.read('p.obj'))
        r = self.run_tool('apara_dis.py', self.path('p.obj'), '-o', self.path('d.mcode'))
        self.assertEqual((r.returncode, r.stderr), (0, ''))
        self.assertEqual(self.run_tool('apara_as.py', self.path('d.mcode')).returncode, 0)
        self.assertEqual(self.read('d.obj'), self.read('p.obj'))

    def test_an_error_leaves_no_output(self):
        r = self.run_tool('apara_as.py', self.write('p.mcode', '|| $halt ;\n|| $call x ;\n'))
        self.assertEqual(r.returncode, 1)
        self.assertIn('p.mcode:2: error: undefined label x', r.stderr)
        self.assertFalse(os.path.exists(self.path('p.obj')))

    def test_program_too_large(self):
        source = self.write('p.mcode', '|| $halt ;\n' * 5000)
        for tool in ('apara_as.py', 'apara_obj_to_c.py'):
            r = self.run_tool(tool, source)
            self.assertEqual(r.returncode, 1)
            self.assertIn('p.mcode:4097: error: the program needs 5000 IMEM words', r.stderr)

    def test_files(self):
        source = self.write('p.mcode', b'|| $halt ;  // \xe9 is not UTF-8\n')
        self.assertEqual(self.run_tool('apara_as.py', source).returncode, 0)
        r = self.run_tool('apara_as.py', source, '-o', self.path('nowhere/p.obj'))
        self.assertEqual(r.returncode, 1)
        self.assertIn('error: ', r.stderr)
        # the source is never overwritten
        same = self.write('q.obj', '|| $halt ;')
        self.assertEqual(self.run_tool('apara_as.py', same).returncode, 1)
        self.assertEqual(self.read('q.obj'), '|| $halt ;')

    def test_disassembler_warns(self):
        r = self.run_tool('apara_dis.py', self.write('p.obj', '0: 80000000\n'))
        self.assertEqual(r.returncode, 0)
        self.assertIn('warning: the output does not assemble back', r.stderr)

    def test_header(self):
        r = self.run_tool('apara_obj_to_c.py', self.write('k.mcode', '_a: || $null ; b.c: || $halt ;'))
        self.assertEqual(r.returncode, 0, r.stderr)
        header = self.read('k.mcode.h')
        self.assertIn('#define K_PROGRAM_WORDS 2', header)
        self.assertIn('#define K__A 0x0', header)
        self.assertIn('#define K_B_C 0x1', header)

    def test_header_names(self):
        for source in ('loop: || $null ; LOOP: || $halt ;', 'program_words: || $halt ;'):
            r = self.run_tool('apara_obj_to_c.py', self.write('k.mcode', source))
            self.assertEqual(r.returncode, 1)
            self.assertIn('two names give the macro', r.stderr)
        digit = self.write('1st.mcode', '|| $halt ;')
        self.assertIn('--name', self.run_tool('apara_obj_to_c.py', digit).stderr)
        self.assertEqual(self.run_tool('apara_obj_to_c.py', digit, '--name', 'first').returncode, 0)

    def test_c_names_with_underscores(self):
        source = self.write('k.c', 'int r;\nint _f(int a) { return a * 3 + r; }\n'
                                   'int _h1f(int a) { return a * 5 + r; }\n'
                                   'void main(void) { r = _f(4) + _h1f(5); }\n')
        r = self.run_tool('apara_obj_to_c.py', source)
        self.assertEqual(r.returncode, 0, r.stderr)
