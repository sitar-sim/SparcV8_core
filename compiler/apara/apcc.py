#!/usr/bin/env python3
"""
apcc.py: a small C compiler for the APARA engine.

    python3 compiler/apara/apcc.py prog.c                 # writes prog.mcode and prog.data
    python3 compiler/apara/apcc.py prog.c -o out.mcode --data out.data --symbols out.sym -O0

Compiles a C subset to mcode, the engine's assembly language (Ref
docs/source/apara/compiler.md for the language, and
compiler/apara/include/apara.h for the intrinsics). The program and its
data are assumed to be in the engine's own IMEM and DMEM already: the
compiler writes the program (.mcode, for apara_as.py), and the initial
DMEM contents of its global arrays (.data, a data file) and their
addresses (.sym).

The language, in brief:
- Types: int8_t .. int64_t, uint8_t .. uint64_t (and char, short, int,
  long, unsigned ...), float (f32), double (f64), void.
- Global variables and 1-D or 2-D arrays live in DMEM, laid out from
  address 0 in declaration order (each 8-byte aligned), or at a fixed
  address with __at(addr). They may have initializers.
- Local variables and parameters are scalars, kept in registers. Local
  arrays (constant sizes, no initializer) live in the function's frame.
  Locals are block-scoped.
- Statements: declarations, assignments (= += -= *= /= %= &= |= ^= <<= >>=),
  ++/--, if/else, while, do/while, for, break, continue, return, blocks,
  and __asm__("mcode") with %name standing for a variable's register.
- Expressions: the usual arithmetic, bitwise, shift, comparison and
  logical operators, casts, array indexing, &array[i] (a DMEM byte
  address), and calls, anywhere in an expression.
- Functions, recursive ones included. A function marked __entry is a
  thread's entry point. Its parameters arrive in $r1, $r2, ... (set
  before the thread starts), and returning from it halts the thread.
  main is always an entry point. Other functions are called with $call,
  and return addresses stay on the engine's 64-entry return-address
  stack, so a thread can nest at most 64 calls. A deeper chain without
  recursion is a compile error. Deeper recursion stops the thread at run
  time with ERROR bit 26 (the RAS error).
- #define NAME value (object-like macros). Other preprocessor lines are
  ignored.

Code generation produces instructions on virtual registers. Register
allocation then colors each function's interference graph, callees
before callers. A value live across a call goes, if it can, in a
register the callee never writes. Otherwise it is saved to the frame
around the call. When values outnumber registers, some are spilled to the
frame. A program that needs neither saves, spills nor local arrays has no
stack. One that does uses $r31 as the stack pointer, and each thread has
its own stack region at the top of DMEM (--stack bytes each, for
--stack-threads threads). The host sets each thread's $r31 to its
region's top, and an entry function started with $r31 = 0 takes thread
0's. Loops test at the bottom. With -O1 (the default) a scheduler packs
independent instructions into bundles, and -O0 gives one instruction per
bundle.

Limits, by design (it is a teaching compiler). Comparisons test the sign
of the difference, so 64-bit operands must differ by less than 2^63.
There are no pointers other than integer addresses, and no structs.
"""
import argparse
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mcode  # noqa: E402  (the assembler, used to check the output)

# ----------------------------------------------------------------------
# Types
# ----------------------------------------------------------------------


class CType:
    def __init__(self, kind, bits=64, signed=True):
        self.kind, self.bits, self.signed = kind, bits, signed

    @property
    def is_float(self):
        return self.kind == 'float'

    @property
    def is_int(self):
        return self.kind == 'int'

    @property
    def size(self):
        return self.bits // 8

    def mcode(self):
        if self.is_float:
            return '($f%d)' % self.bits
        return '(%s%d)' % ('$i' if self.signed else '$u', self.bits)

    def __eq__(self, o):
        return isinstance(o, CType) and (self.kind, self.bits, self.signed) == (o.kind, o.bits, o.signed)

    def __repr__(self):
        if self.kind == 'void':
            return 'void'
        if self.is_float:
            return 'float' if self.bits == 32 else 'double'
        return '%sint%d_t' % ('' if self.signed else 'u', self.bits)


VOID = CType('void', 0)
I64, U64 = CType('int', 64, True), CType('int', 64, False)
F32, F64 = CType('float', 32), CType('float', 64)

BASE_TYPES = {
    'int8_t': CType('int', 8), 'int16_t': CType('int', 16), 'int32_t': CType('int', 32), 'int64_t': I64,
    'uint8_t': CType('int', 8, False), 'uint16_t': CType('int', 16, False),
    'uint32_t': CType('int', 32, False), 'uint64_t': U64,
    'char': CType('int', 8), 'short': CType('int', 16), 'int': CType('int', 32), 'long': I64,
    'float': F32, 'double': F64, 'void': VOID,
}
UNSIGNED_OF = {'char': 'uint8_t', 'short': 'uint16_t', 'int': 'uint32_t', 'long': 'uint64_t'}

INTRINSICS = {
    # name: (number of string (mcode type/operator) arguments, number of value arguments)
    '__dot': (1, 2), '__dot_acc': (1, 3),
    '__vadd': (1, 2), '__vsub': (1, 2), '__vmul': (1, 2),
    '__vadd_rep': (1, 2), '__vsub_rep': (1, 2), '__vmul_rep': (1, 2),
    '__vreduce': (2, 1), '__fsqrt': (0, 1), '__slice': (0, 3),
    '__ld64': (0, 1), '__st64': (0, 2), '__halt': (0, 0),
}
VECTOR_TYPES = {'v%s%d' % (k, b) for k in 'iuf' for b in (4, 8, 16, 32)}


class CompileError(Exception):
    def __init__(self, line, message):
        Exception.__init__(self, '%d: %s' % (line, message))
        self.line, self.message = line, message


# ----------------------------------------------------------------------
# Lexer and a minimal preprocessor
# ----------------------------------------------------------------------

TOKEN_RE = re.compile(r'''
    (?P<ws>[ \t\r]+) |
    (?P<nl>\n) |
    (?P<comment>//[^\n]*|/\*.*?\*/) |
    (?P<pp>\#[^\n]*) |
    (?P<num>(?:0[xX][0-9a-fA-F]+|(?:\d+\.\d*|\.\d+|\d+)(?:[eE][+-]?\d+)?)[uUlLfF]*) |
    (?P<str>"(?:[^"\\\n]|\\.)*") |
    (?P<id>[A-Za-z_]\w*) |
    (?P<op><<=|>>=|\+\+|--|\+=|-=|\*=|/=|%=|&=|\|=|\^=|<<|>>|<=|>=|==|!=|&&|\|\||[-+*/%&|^~!<>=?:;,(){}\[\]])
''', re.S | re.X)


class Tok:
    def __init__(self, kind, text, line):
        self.kind, self.text, self.line = kind, text, line

    def __repr__(self):
        return '%s(%r)' % (self.kind, self.text)


def tokenize(text):
    toks, line, pos, defines = [], 1, 0, {}
    while pos < len(text):
        m = TOKEN_RE.match(text, pos)
        if not m:
            raise CompileError(line, 'unexpected character %r' % text[pos])
        kind, s = m.lastgroup, m.group()
        pos = m.end()
        if kind == 'nl':
            line += 1
        elif kind == 'comment':
            line += s.count('\n')
        elif kind == 'pp':
            d = re.match(r'#\s*define\s+([A-Za-z_]\w*)\s+(.*)$', s)
            if d:
                body = [t for t in tokenize_plain(d.group(2), line)]
                defines[d.group(1)] = body
        elif kind != 'ws':
            if kind == 'id' and s in defines:
                for t in defines[s]:
                    toks.append(Tok(t.kind, t.text, line))
            else:
                toks.append(Tok(kind, s, line))
    return toks


def tokenize_plain(text, line):
    out = []
    for m in TOKEN_RE.finditer(text):
        if m.lastgroup in ('num', 'str', 'id', 'op'):
            out.append(Tok(m.lastgroup, m.group(), line))
    return out


# ----------------------------------------------------------------------
# AST
# ----------------------------------------------------------------------


class Node:
    def __init__(self, kind, line, **kw):
        self.kind, self.line = kind, line
        self.__dict__.update(kw)


# ----------------------------------------------------------------------
# Parser
# ----------------------------------------------------------------------

BINARY_PRECEDENCE = [
    ['||'], ['&&'], ['|'], ['^'], ['&'], ['==', '!='], ['<', '>', '<=', '>='],
    ['<<', '>>'], ['+', '-'], ['*', '/', '%'],
]
ASSIGN_OPS = ('=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=')


class Parser:
    def __init__(self, toks):
        self.toks, self.i = toks, 0

    def peek(self, k=0):
        j = self.i + k
        return self.toks[j] if j < len(self.toks) else None

    def line(self):
        t = self.peek()
        return t.line if t else (self.toks[-1].line if self.toks else 0)

    def next(self, what='a token'):
        t = self.peek()
        if t is None:
            raise CompileError(self.line(), 'expected %s, found the end of the file' % what)
        self.i += 1
        return t

    def accept(self, text):
        t = self.peek()
        if t is not None and t.text == text and t.kind != 'str':
            self.i += 1
            return True
        return False

    def expect(self, text):
        t = self.next(repr(text))
        if t.text != text:
            raise CompileError(t.line, 'expected %r, found %r' % (text, t.text))
        return t

    def ident(self):
        t = self.next('a name')
        if t.kind != 'id':
            raise CompileError(t.line, 'expected a name, found %r' % t.text)
        return t.text

    def at_type(self):
        t = self.peek()
        return t is not None and t.kind == 'id' and (t.text in BASE_TYPES or t.text in ('unsigned', 'signed', 'const'))

    def type_name(self):
        while self.accept('const'):
            pass
        line = self.line()
        if self.accept('unsigned'):
            t = self.peek()
            if t is not None and t.text in UNSIGNED_OF:
                self.next()
                if t.text == 'long':
                    self.accept('long')
                return BASE_TYPES[UNSIGNED_OF[t.text]]
            return BASE_TYPES['uint32_t']
        if self.accept('signed'):
            t = self.peek()
            if t is not None and t.text in UNSIGNED_OF:
                self.next()
                return BASE_TYPES[t.text]
            return BASE_TYPES['int']
        name = self.ident()
        if name not in BASE_TYPES:
            raise CompileError(line, 'unknown type %s' % name)
        if name == 'long':
            self.accept('long')
        while self.accept('const'):
            pass
        return BASE_TYPES[name]

    # -- top level --------------------------------------------------------

    def program(self):
        globals_, functions = [], []
        while self.peek() is not None:
            line = self.line()
            entry = self.accept('__entry')
            static = self.accept('static')
            entry = entry or self.accept('__entry')
            t = self.type_name()
            name = self.ident()
            if self.accept('('):
                fn = self.function(t, name, entry, line)
                if fn is not None:  # None: a prototype
                    functions.append(fn)
            else:
                if entry:
                    raise CompileError(line, '__entry marks a function')
                globals_ += self.global_decl(t, name, line)
            del static
        return globals_, functions

    def function(self, rtype, name, entry, line):
        params = []
        if self.peek() is not None and self.peek().text == 'void' and \
                self.peek(1) is not None and self.peek(1).text == ')':
            self.next()
        if not self.accept(')'):
            while True:
                pt = self.type_name()
                params.append((pt, self.ident()))
                if self.accept(')'):
                    break
                self.expect(',')
        if len(params) > 8:
            raise CompileError(line, '%s: at most 8 parameters' % name)
        if self.accept(';'):
            return None  # a prototype, which host C compilers may need (apcc.py does not)
        body = self.block()
        return Node('function', line, rtype=rtype, name=name, params=params, body=body, entry=entry)

    def global_decl(self, t, name, line):
        decls = []
        while True:
            dims = []
            while self.accept('['):
                dims.append(self.const_int())
                self.expect(']')
            at = None
            if self.accept('__at'):
                self.expect('(')
                at = self.const_int()
                self.expect(')')
            init = None
            if self.accept('='):
                init = self.initializer()
            decls.append(Node('global', line, ctype=t, name=name, dims=dims, at=at, init=init))
            if self.accept(';'):
                return decls
            self.expect(',')
            name = self.ident()

    def initializer(self):
        if self.accept('{'):
            items = []
            while not self.accept('}'):
                items.append(self.initializer())
                if not self.accept(','):
                    self.expect('}')
                    break
            return items
        return self.const_value()

    def const_value(self):
        e = self.expr()
        v = const_eval(e)
        if v is None:
            raise CompileError(e.line, 'an initializer must be a constant')
        return v

    def const_int(self):
        e = self.conditional()
        v = const_eval(e)
        if not isinstance(v, int):
            raise CompileError(e.line, 'expected an integer constant')
        return v

    # -- statements -------------------------------------------------------

    def block(self):
        line = self.expect('{').line
        stmts = []
        while not self.accept('}'):
            stmts.append(self.statement())
        return Node('block', line, stmts=stmts)

    def statement(self):
        t = self.peek()
        line = self.line()
        if t is None:
            raise CompileError(line, 'unexpected end of file')
        if t.text == '{':
            return self.block()
        if self.at_type():
            ctype = self.type_name()
            decls = []
            while True:
                name = self.ident()
                dims = []
                while self.accept('['):
                    dims.append(self.const_int())
                    self.expect(']')
                init = (self.initializer() if dims else self.expr()) if self.accept('=') else None
                decls.append(Node('local', line, ctype=ctype, name=name, init=init, dims=dims))
                if self.accept(';'):
                    break
                self.expect(',')
            return Node('block', line, stmts=decls, scope=False)
        if self.accept('if'):
            self.expect('(')
            cond = self.expr()
            self.expect(')')
            then = self.statement()
            other = self.statement() if self.accept('else') else None
            return Node('if', line, cond=cond, then=then, other=other)
        if self.accept('while'):
            self.expect('(')
            cond = self.expr()
            self.expect(')')
            return Node('for', line, init=None, cond=cond, step=None, body=self.statement(), test_first=True)
        if self.accept('do'):
            body = self.statement()
            self.expect('while')
            self.expect('(')
            cond = self.expr()
            self.expect(')')
            self.expect(';')
            return Node('for', line, init=None, cond=cond, step=None, body=body, test_first=False)
        if self.accept('for'):
            self.expect('(')
            init = None
            if not self.accept(';'):
                init = self.statement() if self.at_type() else Node('expr', line, expr=self.expr())
                if init.kind == 'expr':
                    self.expect(';')
            cond = None if self.peek().text == ';' else self.expr()
            self.expect(';')
            step = None if self.peek().text == ')' else self.expr()
            self.expect(')')
            return Node('for', line, init=init, cond=cond, step=step, body=self.statement(), test_first=True)
        if self.accept('break'):
            self.expect(';')
            return Node('break', line)
        if self.accept('continue'):
            self.expect(';')
            return Node('continue', line)
        if self.accept('return'):
            value = None if self.peek().text == ';' else self.expr()
            self.expect(';')
            return Node('return', line, value=value)
        if self.accept('__asm__') or self.accept('asm'):
            self.expect('(')
            parts = []
            while self.peek().kind == 'str':
                parts.append(unquote(self.next().text))
            self.expect(')')
            self.expect(';')
            return Node('asm', line, text=''.join(parts))
        if self.accept(';'):
            return Node('block', line, stmts=[])
        e = self.expr()
        self.expect(';')
        return Node('expr', line, expr=e)

    # -- expressions ------------------------------------------------------

    def expr(self):
        return self.assignment()

    def assignment(self):
        left = self.conditional()
        t = self.peek()
        if t is not None and t.text in ASSIGN_OPS:
            self.next()
            if left.kind not in ('var', 'index'):
                raise CompileError(t.line, 'cannot assign to this expression')
            return Node('assign', t.line, op=t.text, target=left, value=self.assignment())
        return left

    def conditional(self):
        c = self.binary(0)
        if self.accept('?'):
            a = self.expr()
            self.expect(':')
            b = self.conditional()
            return Node('ternary', c.line, cond=c, a=a, b=b)
        return c

    def binary(self, level):
        if level == len(BINARY_PRECEDENCE):
            return self.unary()
        left = self.binary(level + 1)
        while True:
            t = self.peek()
            if t is None or t.kind != 'op' or t.text not in BINARY_PRECEDENCE[level]:
                return left
            self.next()
            right = self.binary(level + 1)
            left = Node('binary', t.line, op=t.text, left=left, right=right)

    def unary(self):
        t = self.peek()
        line = self.line()
        if t is not None and t.kind == 'op':
            if t.text in ('-', '~', '!', '+'):
                self.next()
                e = self.unary()
                return e if t.text == '+' else Node('unary', line, op=t.text, e=e)
            if t.text in ('++', '--'):
                self.next()
                return Node('incdec', line, op=t.text, target=self.unary(), prefix=True)
            if t.text == '&':
                self.next()
                e = self.unary()
                if e.kind not in ('index', 'var'):
                    raise CompileError(line, '& applies to a global array element')
                return Node('addr', line, e=e)
            if t.text == '(' and self.peek(1) is not None and self.peek(1).kind == 'id' and \
                    (self.peek(1).text in BASE_TYPES or self.peek(1).text in ('unsigned', 'signed', 'const')):
                self.next()
                ctype = self.type_name()
                self.expect(')')
                return Node('cast', line, ctype=ctype, e=self.unary())
        return self.postfix()

    def postfix(self):
        e = self.primary()
        while True:
            t = self.peek()
            if t is None:
                return e
            if t.text == '[':
                idx = []
                while self.accept('['):
                    idx.append(self.expr())
                    self.expect(']')
                if e.kind != 'var':
                    raise CompileError(t.line, 'only a global array can be indexed')
                e = Node('index', t.line, name=e.name, idx=idx)
            elif t.text in ('++', '--') and t.kind == 'op':
                self.next()
                e = Node('incdec', t.line, op=t.text, target=e, prefix=False)
            else:
                return e

    def primary(self):
        t = self.next('an expression')
        if t.kind == 'num':
            return Node('num', t.line, value=parse_number(t.text), text=t.text)
        if t.kind == 'str':
            return Node('str', t.line, value=unquote(t.text))
        if t.kind == 'id':
            if self.accept('('):
                args = []
                if not self.accept(')'):
                    while True:
                        args.append(self.expr())
                        if self.accept(')'):
                            break
                        self.expect(',')
                return Node('call', t.line, name=t.text, args=args)
            return Node('var', t.line, name=t.text)
        if t.text == '(':
            e = self.expr()
            self.expect(')')
            return e
        raise CompileError(t.line, 'unexpected %r' % t.text)


def unquote(s):
    return bytes(s[1:-1], 'utf-8').decode('unicode_escape')


def parse_number(text):
    if text.lower().startswith('0x'):  # f is a hex digit here, not a suffix
        t = text.rstrip('uUlL')
        return ('int', int(t, 16), 'u' in text[len(t):].lower())
    t = text.rstrip('uUlLfF')
    suffix = text[len(t):].lower()
    if '.' in t or 'e' in t.lower() or 'f' in suffix:
        return ('float', float(t), 'f' in suffix)
    return ('int', int(t, 10), 'u' in suffix)


def const_eval(e):
    """A constant expression's value (int or float), or None."""
    if e.kind == 'num':
        return e.value[1]
    if e.kind == 'unary':
        v = const_eval(e.e)
        if v is None:
            return None
        if e.op == '-':
            return -v
        if e.op == '~' and isinstance(v, int):
            return ~v
        if e.op == '!':
            return int(not v)
        return None
    if e.kind == 'cast':
        v = const_eval(e.e)
        if v is None:
            return None
        return float(v) if e.ctype.is_float else int(v)
    if e.kind == 'binary':
        a, b = const_eval(e.left), const_eval(e.right)
        if a is None or b is None:
            return None
        ops = {'+': lambda: a + b, '-': lambda: a - b, '*': lambda: a * b,
               '/': lambda: (int(a / b) if isinstance(a, int) and isinstance(b, int) else a / b),
               '%': lambda: a - int(a / b) * b, '<<': lambda: a << b, '>>': lambda: a >> b,
               '&': lambda: a & b, '|': lambda: a | b, '^': lambda: a ^ b,
               '<': lambda: int(a < b), '>': lambda: int(a > b), '<=': lambda: int(a <= b),
               '>=': lambda: int(a >= b), '==': lambda: int(a == b), '!=': lambda: int(a != b)}
        return ops[e.op]() if e.op in ops else None
    return None



# ----------------------------------------------------------------------
# Code generation: instructions on virtual registers
# ----------------------------------------------------------------------
#
# Code is generated per function, as a list of Ins on virtual registers
# (numbers from VBASE up; physical registers are 0..31). Each function is
# then given physical registers by graph coloring (Ref Allocator), callees
# before callers, so that a caller knows which registers each call
# overwrites. Frames, spills and saves around calls are added only where a
# function needs them, and the result is packed into bundles.

VBASE = 100            # virtual register numbers start here
RAS_DEPTH = 64         # the engine's return-address stack, per thread
IMEM_WORDS = 4096
DMEM_SIZE = 0x10000
SP = 31                # the stack pointer, in programs that use a stack
MAX_SLOTS = 63         # frame slots reachable with the 10-bit offset


def R(n):
    """A register's name in instruction text: $rN, or {vN} for a virtual
    register until allocation replaces it."""
    return '$r%d' % n if n < VBASE else '{v%d}' % n


class Ins:
    """One instruction, with what liveness and the scheduler need to know.
    kind: alu, mem (load), store, div, ctl (branch, call, return, halt),
    label, asm (inline mcode, as written), par (one bundle of argument
    moves), entry (the function's incoming registers, no text), frameaddr
    (a local array's address)."""

    def __init__(self, text, dst=(), src=(), kind='alu'):
        self.text, self.kind = text, kind
        self.dst, self.src = set(r for r in dst if r), set(r for r in src if r)
        self.line, self.depth = 0, 0
        self.move = None      # (dst, src) of a plain register copy
        self.call = None      # the callee of a par, a $call, or a result copy
        self.args = None      # a par's argument registers
        self.retmove = None   # a result copy's destination register
        self.params = None    # a par's destination registers (the callee's)
        self.clobber = set()  # a $call: registers the callee may overwrite
        self.keep = set()     # a $call: its parameter and result registers
        self.intra = False    # a $call within a recursive group
        self.offset = 0       # a frameaddr's offset within the local arrays

    def __repr__(self):
        return self.text


class Operand:
    def __init__(self, reg, ctype, temp):
        self.reg, self.ctype, self.temp = reg, ctype, temp


def float_bits(v, bits):
    if bits == 32:
        return struct.unpack('>I', struct.pack('>f', v))[0]
    return struct.unpack('>Q', struct.pack('>d', v))[0]


class LocalArray:
    def __init__(self, name, ctype, dims, offset):
        self.name, self.ctype, self.dims, self.offset = name, ctype, dims, offset
        n = 1
        for d in dims:
            n *= d
        self.size = n * ctype.size


class Function:
    def __init__(self, node):
        self.node, self.name = node, node.name
        self.code = []
        self.calls = set()
        self.recursive = False
        self.group = None          # its recursive group (a strongly connected component)
        self.arrays = []           # LocalArray, in declaration order
        self.array_bytes = 0
        self.nospill = set()       # short-lived virtual registers that must not spill
        self.p_in = []             # incoming parameter registers (virtual, or physical)
        self.retv = None           # the register the result leaves in
        self.reserved = set()      # registers named in inline mcode
        self.slots = 0             # frame slots (spills and saves)
        self.spills, self.saves = 0, 0
        self.saved = set()
        self.frame = 0
        # the calling convention, known once the function is allocated
        self.param_regs, self.ret_reg, self.clobber = [], None, set()
        self.color = {}


class NeedStack(Exception):
    """Allocation found that the program needs a stack. It is compiled
    again, with $r31 reserved as the stack pointer."""


class Compiler:
    def __init__(self, globals_, functions, optimize=1, dmem_base=0, reserve_sp=False,
                 stack_size=2048, stack_threads=4):
        self.optimize = optimize
        self.dmem_base = dmem_base
        self.reserve_sp = reserve_sp
        self.stack_size, self.stack_threads = stack_size, stack_threads
        self.label_count = 0
        self.vcount = VBASE
        self.globals = {}
        self.global_nodes = globals_
        self.data = {}      # dword index -> value
        self.layout(globals_)
        self.functions = {f.name: Function(f) for f in functions}
        if len(self.functions) != len(functions):
            raise CompileError(0, 'a function is defined twice')
        # The entry functions are those marked __entry, and main, since a
        # thread that starts at main has nothing to return to either.
        entries = [f for f in functions if f.entry or f.name == 'main']
        if not entries:
            raise CompileError(0, 'no entry function (__entry, or main)')
        self.entries = [f.name for f in entries]
        self.call_graph()

    # -- data layout ------------------------------------------------------

    def layout(self, globals_):
        addr = 0
        used = []
        for g in globals_:
            if g.name in self.globals:
                raise CompileError(g.line, '%s is defined twice' % g.name)
            if g.ctype == VOID:
                raise CompileError(g.line, 'a variable cannot be void')
            n = 1
            for d in g.dims:
                if d <= 0:
                    raise CompileError(g.line, 'an array size must be positive')
                n *= d
            size = n * g.ctype.size
            base = g.at if g.at is not None else addr
            if base % 8:
                raise CompileError(g.line, '__at(0x%x) is not a multiple of 8' % base)
            if base + size > DMEM_SIZE:
                raise CompileError(g.line, '%s does not fit in DMEM (64 KB)' % g.name)
            for (b, s, name) in used:
                if base < b + s and b < base + size:
                    raise CompileError(g.line, '%s overlaps %s in DMEM' % (g.name, name))
            used.append((base, size, g.name))
            if g.at is None:
                addr = (base + size + 7) & ~7
            self.globals[g.name] = (base + self.dmem_base, g.ctype, g.dims)
            if g.init is not None:
                values = flatten(g.init) if isinstance(g.init, list) else [g.init]
                if len(values) > n:
                    raise CompileError(g.line, 'too many initializers for %s' % g.name)
                for k, v in enumerate(values):
                    self.put_data(base + k * g.ctype.size, g.ctype, v)
        self.global_extents = used

    def put_data(self, addr, ctype, v):
        """addr: a DMEM byte offset."""
        if ctype.is_float:
            bits = float_bits(float(v), ctype.bits)
        else:
            bits = int(v) & ((1 << ctype.bits) - 1)
        index, offset = addr // 8, addr % 8
        shift = (8 - offset - ctype.size) * 8  # big-endian: lower address, higher bits
        word = self.data.get(index, 0)
        mask = ((1 << ctype.bits) - 1) << shift
        self.data[index] = (word & ~mask) | (bits << shift)

    # -- the call graph ---------------------------------------------------

    def call_graph(self):
        """Callees, recursive groups (strongly connected components, found
        callees first), and the static call depth."""
        for f in self.functions.values():
            find_calls(f.node.body, f.calls)
            for c in f.calls:
                if c not in self.functions and c not in INTRINSICS:
                    raise CompileError(f.node.line, '%s calls %s, which is not defined' % (f.name, c))
            f.calls &= set(self.functions)
            for c in f.calls:
                if c in self.entries:
                    raise CompileError(f.node.line, 'an entry function (%s) cannot be called' % c)
        # Tarjan's algorithm: each group comes out after every group it calls
        index, low, on, stack, groups = {}, {}, set(), [], []
        counter = [0]

        def visit(v):
            index[v] = low[v] = counter[0]
            counter[0] += 1
            stack.append(v)
            on.add(v)
            for w in sorted(self.functions[v].calls):
                if w not in index:
                    visit(w)
                    low[v] = min(low[v], low[w])
                elif w in on:
                    low[v] = min(low[v], index[w])
            if low[v] == index[v]:
                group = []
                while True:
                    w = stack.pop()
                    on.discard(w)
                    group.append(w)
                    if w == v:
                        break
                groups.append(sorted(group))
        for name in sorted(self.functions):
            if name not in index:
                visit(name)
        self.groups = groups
        for g in groups:
            rec = len(g) > 1 or g[0] in self.functions[g[0]].calls
            for n in g:
                self.functions[n].recursive = rec
                self.functions[n].group = g
        # The deepest chain of calls, counting a recursive group's calls
        # among themselves once. It is a lower bound, and exact without
        # recursion.
        depth = {}

        def chain(n):
            if n not in depth:
                depth[n] = 0
                f = self.functions[n]
                depth[n] = max([1 + chain(c) for c in f.calls if c not in f.group] +
                               [1 for c in f.calls if c in f.group] + [0])
            return depth[n]
        for e in self.entries:
            if chain(e) > RAS_DEPTH:
                path = [e]
                while True:
                    f = self.functions[path[-1]]
                    nxt = [c for c in f.calls if c not in f.group and chain(c) == chain(path[-1]) - 1]
                    if not nxt:
                        break
                    path.append(sorted(nxt)[0])
                raise CompileError(self.functions[e].node.line,
                                   'the call chain from %s is %d calls deep (%s), and the engine\'s '
                                   'return-address stack holds %d' % (e, chain(e), ' -> '.join(path[:6] + ['...']),
                                                                       RAS_DEPTH))
        self.static_depth = {e: chain(e) for e in self.entries}

    # -- emission helpers -------------------------------------------------

    def newv(self):
        self.vcount += 1
        return self.vcount

    def add(self, ins):
        ins.line, ins.depth = self.cur_line, self.depth
        self.code.append(ins)
        return ins

    def emit(self, text, dst=(), src=(), kind='alu'):
        return self.add(Ins(text, dst, src, kind))

    def new_label(self, what):
        self.label_count += 1
        return 'L%d_%s' % (self.label_count, what)

    def place_label(self, name):
        self.code.append(Ins(name, kind='label'))

    def temp(self, ctype):
        return Operand(self.newv(), ctype, True)

    def free(self, op):
        """Nothing to do. Liveness decides when a register is free."""

    def jump(self, label):
        self.emit('? ($i64) $r0 == $goto %s' % label, kind='ctl')

    def load_const(self, value, ctype, op=None):
        op = op or self.temp(ctype)
        if ctype.is_float:
            bits = float_bits(float(value), ctype.bits)
        else:
            bits = int(value) & ((1 << 64) - 1)
            signed = bits - (1 << 64) if bits >> 63 else bits
            if -512 <= signed <= 511:
                self.emit('+ %s ($i64) $r0 %d' % (R(op.reg), signed), dst=[op.reg])
                return op
        pieces = [(k, (bits >> (16 * k)) & 0xFFFF) for k in range(4) if (bits >> (16 * k)) & 0xFFFF]
        if not pieces:
            self.emit('+ %s ($i64) $r0 0' % R(op.reg), dst=[op.reg])
            return op
        k, v = pieces[0]
        self.emit('$set %s %d _h%x' % (R(op.reg), 2 * k, v), dst=[op.reg])
        for k, v in pieces[1:]:
            t = self.temp(I64)
            self.emit('$set %s %d _h%x' % (R(t.reg), 2 * k, v), dst=[t.reg])
            self.emit('| %s ($i64) %s %s' % (R(op.reg), R(op.reg), R(t.reg)), dst=[op.reg], src=[op.reg, t.reg])
        return op

    def move(self, dst_reg, src_reg):
        if dst_reg != src_reg:
            ins = self.emit('+ %s ($i64) %s $r0' % (R(dst_reg), R(src_reg)), dst=[dst_reg], src=[src_reg])
            ins.move = (dst_reg, src_reg)

    # -- types ------------------------------------------------------------

    def arith_type(self, a, b):
        if a.is_float or b.is_float:
            return F64 if (a == F64 or b == F64) else F32
        return U64 if (not a.signed and a.bits == 64) or (not b.signed and b.bits == 64) else I64

    def convert(self, op, to):
        """op's value as type `to` (a new temp unless no change is needed)."""
        fr = op.ctype
        if fr == to:
            return op
        if fr.is_float == to.is_float and (not to.is_float or fr.bits == to.bits):
            if to.is_int and to.bits < 64:
                return self.normalize(op, to)
            return Operand(op.reg, to, op.temp)
        t = self.temp(to)
        src = fr if fr.is_float else (I64 if fr.signed else U64)
        dst = to if to.is_float else (I64 if to.signed else U64)
        self.emit('$cast %s %s %s %s' % (dst.mcode(), R(t.reg), src.mcode(), R(op.reg)), dst=[t.reg], src=[op.reg])
        if to.is_int and to.bits < 64:
            return self.normalize(t, to)
        return t

    def normalize(self, op, to):
        """Wrap a 64-bit integer to `to`'s width, sign- or zero-extended."""
        shift = 64 - to.bits
        t = op if op.temp else self.temp(to)
        self.emit('<< %s ($i64) %s %d' % (R(t.reg), R(op.reg), shift), dst=[t.reg], src=[op.reg])
        self.emit('>> %s %s %s %d' % (R(t.reg), '($i64)' if to.signed else '($u64)', R(t.reg), shift),
                  dst=[t.reg], src=[t.reg])
        return Operand(t.reg, to, True)

    # -- names ------------------------------------------------------------

    def declare(self, name, what, line):
        if name in self.scopes[-1]:
            raise CompileError(line, '%s is declared twice in this block' % name)
        self.scopes[-1][name] = what

    def find(self, name):
        """('var', reg, ctype) or ('array', LocalArray) for a local name, or None."""
        for s in reversed(self.scopes):
            if name in s:
                return s[name]
        return None

    def lookup(self, name, line):
        v = self.find(name)
        if v is not None and v[0] == 'var':
            return v[1], v[2]
        raise CompileError(line, '%s is not a local variable here' % name)

    # -- expressions ------------------------------------------------------

    def gen(self, e, want=None):
        """Evaluates e. Returns an Operand (a temp, or a variable's own
        register, which the caller must not modify)."""
        self.cur_line = e.line
        k = e.kind
        if k == 'num':
            kind, v, flag = e.value
            if kind == 'float':
                return self.load_const(v, F32 if flag else F64)
            return self.load_const(v, U64 if flag else I64)
        if k == 'var':
            loc = self.find(e.name)
            if loc is not None:
                if loc[0] == 'var':
                    return Operand(loc[1], loc[2], False)
                return self.frame_address(loc[1], 0)  # a local array's name is its address
            if e.name in self.globals:
                base, ct, dims = self.globals[e.name]
                if dims:  # an array name is its address
                    return self.load_const(base, I64)
                return self.load_global(base, ct, None)
            raise CompileError(e.line, '%s is not defined' % e.name)
        if k == 'index':
            base, ct, idx = self.element(e)
            return self.load_global(base, ct, idx)
        if k == 'addr':
            if e.e.kind == 'var':
                loc = self.find(e.e.name)
                if loc is not None and loc[0] == 'array':
                    return self.frame_address(loc[1], 0)
                if loc is not None or e.e.name not in self.globals:
                    raise CompileError(e.line, '& applies to arrays and global variables (there are no pointers to locals)')
                return self.load_const(self.globals[e.e.name][0], I64)
            base, ct, idx = self.element(e.e)
            if idx is None:
                return self.load_const(base, I64)
            if base == 0:
                return idx if idx.temp else self.copy(idx)
            if -512 <= base <= 511:
                t = self.temp(I64)
                self.emit('+ %s ($i64) %s %d' % (R(t.reg), R(idx.reg), base), dst=[t.reg], src=[idx.reg])
                return t
            b = self.load_const(base, I64)
            self.emit('+ %s ($i64) %s %s' % (R(b.reg), R(b.reg), R(idx.reg)), dst=[b.reg], src=[b.reg, idx.reg])
            return b
        if k == 'cast':
            return self.convert(self.gen(e.e), e.ctype)
        if k == 'unary':
            if e.op == '!':
                return self.bool_value(e)
            a = self.gen(e.e)
            ct = a.ctype if a.ctype.is_float else (I64 if a.ctype.signed or a.ctype.bits < 64 else U64)
            t = self.temp(ct)
            if e.op == '-':
                self.emit('- %s %s $r0 %s' % (R(t.reg), ct.mcode() if ct.is_float else '($i64)', R(a.reg)),
                          dst=[t.reg], src=[a.reg])
            else:  # ~
                if ct.is_float:
                    raise CompileError(e.line, '~ needs an integer')
                self.emit('~| %s ($i64) %s $r0' % (R(t.reg), R(a.reg)), dst=[t.reg], src=[a.reg])
            return t
        if k == 'binary':
            if e.op in ('<', '>', '<=', '>=', '==', '!=', '&&', '||'):
                return self.bool_value(e)
            return self.binary(e.op, e.left, e.right, e.line)
        if k == 'assign':
            return self.assign(e)
        if k == 'incdec':
            one = Node('num', e.line, value=('int', 1, False))
            if e.prefix:
                return self.assign(Node('assign', e.line, op='+=' if e.op == '++' else '-=', target=e.target, value=one))
            old = self.gen(e.target)
            keep = self.temp(old.ctype)
            self.move(keep.reg, old.reg)
            self.assign(Node('assign', e.line, op='+=' if e.op == '++' else '-=', target=e.target, value=one))
            return keep
        if k == 'ternary':
            out = self.temp(I64)
            l_else, l_end = self.new_label('else'), self.new_label('end')
            self.branch(e.cond, l_else, False)
            a = self.gen(e.a)
            self.move(out.reg, a.reg)
            out.ctype = a.ctype
            self.jump(l_end)
            self.place_label(l_else)
            b = self.gen(e.b)
            if b.ctype.is_float != a.ctype.is_float:
                raise CompileError(e.line, 'both sides of ?: must be integers, or both floats')
            self.move(out.reg, b.reg)
            self.place_label(l_end)
            return out
        if k == 'call':
            return self.call(e)
        if k == 'str':
            raise CompileError(e.line, 'a string is only an intrinsic\'s type or operator argument')
        raise CompileError(e.line, 'cannot compile %s' % k)

    def frame_address(self, arr, extra):
        """A temp holding the address of byte `extra` of a local array."""
        t = self.temp(I64)
        ins = self.emit('', dst=[t.reg], src=[SP], kind='frameaddr')
        ins.offset = arr.offset + extra
        return t

    def element(self, e):
        """(base address, element type, byte-offset operand or None) of an
        array element. For a local array the base is 0 and the offset
        operand holds the element's whole address."""
        loc = self.find(e.name)
        if loc is not None and loc[0] == 'array':
            arr = loc[1]
            ct, dims, local = arr.ctype, arr.dims, arr
        elif loc is None and e.name in self.globals and self.globals[e.name][2]:
            base, ct, dims = self.globals[e.name]
            local = None
        else:
            raise CompileError(e.line, '%s is not an array' % e.name)
        if len(e.idx) != len(dims):
            raise CompileError(e.line, '%s has %d dimension(s)' % (e.name, len(dims)))
        # The element's byte offset. Constant indices fold into one
        # constant, and each variable index is scaled by its stride.
        strides = []
        for i in range(len(dims)):
            k = ct.size
            for d in dims[i + 1:]:
                k *= d
            strides.append(k)
        const_off, off = 0, None
        for idx, k in zip(e.idx, strides):
            c = const_eval(idx)
            if isinstance(c, int):
                const_off += c * k
                continue
            term = self.scaled(self.convert(self.gen(idx), I64), k)
            if off is None:
                off = term
            else:
                t = off if off.temp else self.temp(I64)
                self.emit('+ %s ($i64) %s %s' % (R(t.reg), R(off.reg), R(term.reg)), dst=[t.reg], src=[off.reg, term.reg])
                off = t
        if local is None:
            return base + const_off, ct, off   # off is only read, so a variable's own register will do
        b = self.frame_address(local, const_off)
        if off is None:
            return 0, ct, b
        self.emit('+ %s ($i64) %s %s' % (R(b.reg), R(b.reg), R(off.reg)), dst=[b.reg], src=[b.reg, off.reg])
        return 0, ct, b

    def scaled(self, v, k):
        """v * k (k > 0, a constant), as a shift when k is a power of two."""
        if k == 1:
            return v
        t = v if v.temp else self.temp(I64)
        if k & (k - 1) == 0:
            self.emit('<< %s ($i64) %s %d' % (R(t.reg), R(v.reg), k.bit_length() - 1), dst=[t.reg], src=[v.reg])
        elif k <= 511:
            self.emit('* %s ($i64) %s %d' % (R(t.reg), R(v.reg), k), dst=[t.reg], src=[v.reg])
        else:
            kk = self.load_const(k, I64)
            self.emit('* %s ($i64) %s %s' % (R(t.reg), R(v.reg), R(kk.reg)), dst=[t.reg], src=[v.reg, kk.reg])
        return t

    def copy(self, op):
        t = self.temp(op.ctype)
        self.move(t.reg, op.reg)
        return t

    def address_of(self, e):
        """The '[rs1 + ...]' operand of a load or store at the address e:
        &A[i] folds A's address into the instruction's offset."""
        if e.kind == 'addr' and e.e.kind == 'index':
            base, ct, idx = self.element(e.e)
            return self.address_operands(base, idx)
        a = self.convert(self.gen(e), I64)
        return '[%s + 0]' % R(a.reg), [a.reg]

    def mem_type(self, ct):
        if ct.is_float:
            return '($u%d)' % ct.bits  # the bits, zero-extended
        return ct.mcode()

    def address_operands(self, base, idx):
        """('[rs1 + ...]' text, source registers) for a load/store."""
        if idx is None:
            if -512 <= base <= 511:
                return '[$r0 + %d]' % base, []
            b = self.load_const(base, I64)
            return '[%s + 0]' % R(b.reg), [b.reg]
        if -512 <= base <= 511:
            return '[%s + %d]' % (R(idx.reg), base), [idx.reg]
        b = self.load_const(base, I64)
        return '[%s + %s]' % (R(b.reg), R(idx.reg)), [b.reg, idx.reg]

    def load_global(self, base, ct, idx):
        addr, srcs = self.address_operands(base, idx)
        t = self.temp(ct)
        self.emit('$ld %s %s %s' % (self.mem_type(ct), R(t.reg), addr), dst=[t.reg], src=srcs, kind='mem')
        return t

    def store_global(self, base, ct, idx, value):
        addr, srcs = self.address_operands(base, idx)
        self.emit('$st %s %s %s' % (self.mem_type(ct), addr, R(value.reg)), src=srcs + [value.reg], kind='store')

    def small_int(self, e):
        v = const_eval(e)
        if isinstance(v, int) and -512 <= v <= 511 and e.kind in ('num', 'unary'):
            return v
        return None

    def binary(self, op, left, right, line, dest=None):
        a = self.gen(left)
        imm = self.small_int(right)
        if imm is not None and (a.ctype.is_int and op in ('+', '-', '*', '|', '&', '^', '<<', '>>')
                                and not (op in ('<<', '>>') and not 0 <= imm < 64)):
            ct = I64 if (a.ctype.signed or a.ctype.bits < 64) else U64
            t = dest if dest is not None else (a if a.temp else self.temp(ct))
            tc = '($u64)' if (ct == U64 and op == '>>') else '($i64)'
            self.emit('%s %s %s %s %d' % (op, R(t.reg), tc, R(a.reg), imm), dst=[t.reg], src=[a.reg])
            return Operand(t.reg, ct, t.temp)
        b = self.gen(right)
        ct = self.arith_type(a.ctype, b.ctype)
        if ct.is_float and op in ('%', '&', '|', '^', '<<', '>>'):
            raise CompileError(line, '%s needs integers' % op)
        if op in ('<<', '>>'):
            ct = I64 if (a.ctype.signed or a.ctype.bits < 64) else U64
            a = self.convert(a, ct) if a.ctype.is_float else a
        else:
            a, b = self.convert(a, ct), self.convert(b, ct)
        if dest is not None:
            t = dest
        else:
            t = a if a.temp else (b if b.temp and op not in ('-', '/', '%', '<<', '>>') else self.temp(ct))
            if t is b and op in ('-', '/', '%', '<<', '>>'):
                t = self.temp(ct)
        tc = ct.mcode() if ct.is_float else ('($u64)' if ct == U64 and op in ('/', '%', '>>') else '($i64)')
        if op == '%':
            q = self.temp(ct)
            self.emit('/ %s %s %s %s' % (R(q.reg), tc, R(a.reg), R(b.reg)), dst=[q.reg], src=[a.reg, b.reg], kind='div')
            self.emit('* %s ($i64) %s %s' % (R(q.reg), R(q.reg), R(b.reg)), dst=[q.reg], src=[q.reg, b.reg])
            self.emit('- %s ($i64) %s %s' % (R(t.reg), R(a.reg), R(q.reg)), dst=[t.reg], src=[a.reg, q.reg])
        else:
            self.emit('%s %s %s %s %s' % (op, R(t.reg), tc, R(a.reg), R(b.reg)), dst=[t.reg], src=[a.reg, b.reg],
                      kind='div' if op == '/' else 'alu')
        return Operand(t.reg, ct, t.temp)

    def compare(self, e):
        """For a relational e: (difference operand, its test type, condition)."""
        a = self.gen(e.left)
        imm = self.small_int(e.right)
        if imm is not None and a.ctype.is_int:
            t = a if a.temp else self.temp(I64)
            self.emit('- %s ($i64) %s %d' % (R(t.reg), R(a.reg), imm), dst=[t.reg], src=[a.reg])
            return t, '($i64)', e.op
        b = self.gen(e.right)
        ct = self.arith_type(a.ctype, b.ctype)
        a, b = self.convert(a, ct), self.convert(b, ct)
        t = self.temp(ct)
        tc = ct.mcode() if ct.is_float else '($i64)'
        self.emit('- %s %s %s %s' % (R(t.reg), tc, R(a.reg), R(b.reg)), dst=[t.reg], src=[a.reg, b.reg])
        return t, tc, e.op

    def bool_value(self, e):
        """0 or 1."""
        out = self.temp(I64)
        if e.kind == 'binary' and e.op in ('<', '>', '<=', '>=', '==', '!='):
            d, tc, cond = self.compare(e)
            one = self.load_const(1, I64)
            self.emit('+ %s ($i64) $r0 0' % R(out.reg), dst=[out.reg])
            self.emit('$cmov %s %s %s %s %s' % (tc, R(one.reg), cond, R(out.reg), R(d.reg)),
                      dst=[out.reg], src=[one.reg, out.reg, d.reg])
            return out
        l_false, l_end = self.new_label('false'), self.new_label('end')
        self.branch(e, l_false, False)
        self.emit('+ %s ($i64) $r0 1' % R(out.reg), dst=[out.reg])
        self.jump(l_end)
        self.place_label(l_false)
        self.emit('+ %s ($i64) $r0 0' % R(out.reg), dst=[out.reg])
        self.place_label(l_end)
        return out

    INVERSE = {'<': '>=', '>': '<=', '<=': '>', '>=': '<', '==': '!=', '!=': '=='}

    def branch(self, e, label, when):
        """Jumps to label if e's truth equals `when`, else falls through."""
        self.cur_line = e.line
        if e.kind == 'unary' and e.op == '!':
            return self.branch(e.e, label, not when)
        if e.kind == 'binary' and e.op in ('&&', '||'):
            if (e.op == '&&') == when:
                # both must hold (&& true) / both must fail (|| false)
                skip = self.new_label('skip')
                self.branch(e.left, skip, not when)
                self.branch(e.right, label, when)
                self.place_label(skip)
            else:
                self.branch(e.left, label, when)
                self.branch(e.right, label, when)
            return
        if e.kind == 'binary' and e.op in self.INVERSE:
            d, tc, cond = self.compare(e)
            if not when:
                cond = self.INVERSE[cond]
            self.emit('? %s %s %s $goto %s' % (tc, R(d.reg), cond, label), src=[d.reg], kind='ctl')
            return
        v = const_eval(e)
        if v is not None:
            if bool(v) == when:
                self.jump(label)
            return
        a = self.gen(e)
        tc = a.ctype.mcode() if a.ctype.is_float else '($i64)'
        self.emit('? %s %s %s $goto %s' % (tc, R(a.reg), '!=' if when else '==', label), src=[a.reg], kind='ctl')

    def assign(self, e):
        target = e.target
        if e.op == '=':
            value = e.value
        else:
            value = Node('binary', e.line, op=e.op[:-1], left=target, right=e.value)
        loc = self.find(target.name) if target.kind == 'var' else None
        if loc is not None and loc[0] == 'array':
            raise CompileError(e.line, 'cannot assign to the array %s' % target.name)
        if loc is not None:
            reg, ct = loc[1], loc[2]
            # x = __dot_acc(T, x, a, b): accumulate in place
            if (value.kind == 'call' and value.name == '__dot_acc' and len(value.args) == 4 and
                    value.args[1].kind == 'var' and value.args[1].name == target.name):
                a, b = self.gen(value.args[2]), self.gen(value.args[3])
                self.emit('$dot $accumulate %s %s %s %s' % (R(reg), vtype(value.args[0]), R(a.reg), R(b.reg)),
                          dst=[reg], src=[reg, a.reg, b.reg])
                return Operand(reg, ct, False)
            dest = Operand(reg, ct, False)
            c = const_eval(value)
            if c is not None and value.kind in ('num', 'unary', 'cast'):
                self.load_const(c, ct, dest)
                return dest
            if value.kind == 'binary' and value.op in ('+', '-', '*', '/', '%', '&', '|', '^', '<<', '>>') \
                    and ct.bits == 64:
                v = self.binary(value.op, value.left, value.right, value.line, dest)
                if v.ctype == ct or (ct.is_int and v.ctype.is_int):
                    return dest
                v = self.convert(Operand(reg, v.ctype, False), ct)
                self.move(reg, v.reg)
                return dest
            v = self.convert(self.gen(value), ct)
            self.move(reg, v.reg)
            return dest
        if target.kind == 'var' and target.name in self.globals and not self.globals[target.name][2]:
            base, ct, _ = self.globals[target.name]
            v = self.convert(self.gen(value), ct)
            self.store_global(base, ct, None, v)
            return v
        if target.kind == 'index':
            loc = self.find(target.name)
            if loc is not None and loc[0] == 'array':
                ct = loc[1].ctype
            else:
                ct = self.globals.get(target.name, (0, I64, []))[1]
            v = self.convert(self.gen(value), ct)
            base, ct, idx = self.element(target)
            self.store_global(base, ct, idx, v)
            return v
        name = getattr(target, 'name', None)
        if name is not None and loc is None and name not in self.globals:
            raise CompileError(e.line, '%s is not defined' % name)
        raise CompileError(e.line, 'cannot assign to %s' % (name or 'this'))

    def call(self, e):
        if e.name in INTRINSICS:
            return self.intrinsic(e)
        if e.name not in self.functions:
            raise CompileError(e.line, '%s is not defined' % e.name)
        callee = self.functions[e.name]
        if e.name in self.entries:
            raise CompileError(e.line, 'an entry function (%s) cannot be called' % e.name)
        params = callee.node.params
        if len(e.args) != len(params):
            raise CompileError(e.line, '%s takes %d argument(s)' % (e.name, len(params)))
        values = [self.convert(self.gen(arg), pt) for arg, (pt, pn) in zip(e.args, params)]
        # the arguments move into the callee's parameter registers in one
        # bundle (every move reads the registers as they were before it);
        # which registers those are is known once the callee is allocated
        par = self.emit('', src=[v.reg for v in values], kind='par')
        par.call, par.args = e.name, [v.reg for v in values]
        c = self.emit('$call %s' % e.name, kind='ctl')
        c.call = e.name
        if callee.node.rtype == VOID:
            return Operand(0, VOID, False)
        t = self.temp(callee.node.rtype)
        r = self.emit('', dst=[t.reg])
        r.call, r.retmove = e.name, t.reg
        return t

    def intrinsic(self, e):
        nstr, nval = INTRINSICS[e.name]
        if len(e.args) != nstr + nval:
            raise CompileError(e.line, '%s takes %d argument(s)' % (e.name, nstr + nval))
        strs = e.args[:nstr]
        for s in strs:
            if s.kind != 'str':
                raise CompileError(e.line, '%s: the first argument(s) must be strings' % e.name)
        n = e.name
        if n == '__halt':
            self.emit('$halt', kind='ctl')
            return Operand(0, VOID, False)
        if n == '__slice':
            hi, lo = const_eval(e.args[1]), const_eval(e.args[2])
            if not (isinstance(hi, int) and isinstance(lo, int)):
                raise CompileError(e.line, '__slice needs constant bit positions')
            a = self.gen(e.args[0])
            t = self.temp(I64)
            self.emit('$slice %s %d %d %s' % (R(t.reg), hi, lo, R(a.reg)), dst=[t.reg], src=[a.reg])
            return t
        if n == '__ld64':
            addr, srcs = self.address_of(e.args[0])
            t = self.temp(I64)
            self.emit('$ld ($i64) %s %s' % (R(t.reg), addr), dst=[t.reg], src=srcs, kind='mem')
            return t
        if n == '__st64':
            addr, srcs = self.address_of(e.args[0])
            v = self.gen(e.args[1])
            self.emit('$st ($i64) %s %s' % (addr, R(v.reg)), src=srcs + [v.reg], kind='store')
            return Operand(0, VOID, False)
        if n == '__fsqrt':
            a = self.gen(e.args[0])
            if not a.ctype.is_float:
                raise CompileError(e.line, '__fsqrt needs a float or a double')
            t = self.temp(a.ctype)
            self.emit('$fsqrt %s %s %s' % (R(t.reg), a.ctype.mcode(), R(a.reg)), dst=[t.reg], src=[a.reg], kind='div')
            return t
        if n == '__vreduce':
            op = strs[0].value
            a = self.gen(e.args[2])
            t = self.temp(I64)
            self.emit('$vreduce %s %s %s %s' % (op, R(t.reg), vtype(strs[1]), R(a.reg)), dst=[t.reg], src=[a.reg])
            return t
        vt = vtype(strs[0])
        if n == '__dot':
            a, b = self.gen(e.args[1]), self.gen(e.args[2])
            t = self.temp(F32 if vt.startswith('($vf') else I64)
            self.emit('$dot %s %s %s %s' % (R(t.reg), vt, R(a.reg), R(b.reg)), dst=[t.reg], src=[a.reg, b.reg])
            return t
        if n == '__dot_acc':
            acc = self.gen(e.args[1])
            t = self.copy(acc)
            a, b = self.gen(e.args[2]), self.gen(e.args[3])
            self.emit('$dot $accumulate %s %s %s %s' % (R(t.reg), vt, R(a.reg), R(b.reg)),
                      dst=[t.reg], src=[t.reg, a.reg, b.reg])
            t.ctype = F32 if vt.startswith('($vf') else I64
            return t
        # element-wise
        sym = {'__vadd': '+', '__vsub': '-', '__vmul': '*'}[n.replace('_rep', '')]
        a, b = self.gen(e.args[1]), self.gen(e.args[2])
        t = self.temp(I64)
        self.emit('$v %s %s %s %s %s%s' % (sym, R(t.reg), vt, R(a.reg), R(b.reg), ' $replicate' if n.endswith('_rep') else ''),
                  dst=[t.reg], src=[a.reg, b.reg])
        return t

    # -- statements -------------------------------------------------------

    def stmt(self, s):
        self.cur_line = s.line
        k = s.kind
        if k == 'block':
            scoped = getattr(s, 'scope', True)
            if scoped:
                self.scopes.append({})
            for x in s.stmts:
                self.stmt(x)
            if scoped:
                self.scopes.pop()
        elif k == 'local':
            if s.ctype == VOID:
                raise CompileError(s.line, 'a variable cannot be void')
            if s.dims:
                self.local_array(s)
                return
            v = self.newv()
            self.declare(s.name, ('var', v, s.ctype), s.line)
            if s.init is not None:
                self.assign(Node('assign', s.line, op='=', target=Node('var', s.line, name=s.name), value=s.init))
        elif k == 'expr':
            self.gen(as_statement(s.expr))
        elif k == 'if':
            l_else = self.new_label('else')
            self.branch(s.cond, l_else, False)
            self.stmt(s.then)
            if s.other is not None:
                l_end = self.new_label('endif')
                self.jump(l_end)
                self.place_label(l_else)
                self.stmt(s.other)
                self.place_label(l_end)
            else:
                self.place_label(l_else)
        elif k == 'for':
            self.scopes.append({})
            if s.init is not None:
                self.stmt(s.init)
            l_body, l_cont, l_end = self.new_label('loop'), self.new_label('next'), self.new_label('done')
            if s.test_first and s.cond is not None:
                self.branch(s.cond, l_end, False)
            self.loops.append((l_cont, l_end))
            self.depth += 1
            self.place_label(l_body)
            self.stmt(s.body)
            self.place_label(l_cont)
            if s.step is not None:
                self.gen(as_statement(s.step))
            if s.cond is None:
                self.jump(l_body)
            else:
                self.branch(s.cond, l_body, True)
            self.depth -= 1
            self.loops.pop()
            self.place_label(l_end)
            self.scopes.pop()
        elif k in ('break', 'continue'):
            if not self.loops:
                raise CompileError(s.line, '%s outside a loop' % k)
            self.jump(self.loops[-1][1 if k == 'break' else 0])
        elif k == 'return':
            if s.value is not None:
                if self.f.node.rtype == VOID:
                    raise CompileError(s.line, '%s returns no value' % self.f.name)
                v = self.convert(self.gen(s.value), self.f.node.rtype)
                if self.f.retv is not None:
                    self.move(self.f.retv, v.reg)
                    self.leave(True)
                    return
            self.leave(False)
        elif k == 'asm':
            self.inline_asm(s)
        else:
            raise CompileError(s.line, 'cannot compile %s' % k)

    def local_array(self, s):
        if not self.reserve_sp:
            raise NeedStack()
        if s.init is not None:
            raise CompileError(s.line, 'a local array cannot have an initializer: assign its elements')
        align = 32 if s.ctype.size * max(1, s.dims[-1]) >= 32 else 8
        off = (self.f.array_bytes + align - 1) & ~(align - 1)
        for d in s.dims:
            if d <= 0:
                raise CompileError(s.line, 'an array size must be positive')
        arr = LocalArray(s.name, s.ctype, s.dims, off)
        self.f.arrays.append(arr)
        self.f.array_bytes = off + arr.size
        self.declare(s.name, ('array', arr), s.line)

    def leave(self, with_value):
        if self.f.name in self.entries:
            self.emit('$halt', kind='ctl')
        else:
            self.emit('$return', src=[self.f.retv] if with_value else [], kind='ctl')

    def inline_asm(self, s):
        regs = []

        def sub(m):
            reg = self.lookup(m.group(1), s.line)[0]
            regs.append(reg)
            return R(reg)
        text = re.sub(r'%([A-Za-z_]\w*)', sub, s.text)
        for m in re.finditer(r'\$r(\d+)\b', text):
            r = int(m.group(1))
            if r:
                self.f.reserved.add(r)
        # Inline mcode is a barrier, kept as written. It may read and write
        # each variable it names, and the registers it names literally are
        # kept out of this function's allocation.
        self.emit(text, dst=regs, src=regs, kind='asm')

    # -- driver -----------------------------------------------------------

    def generate(self, f):
        """Instructions on virtual registers for one function."""
        self.f, self.code, self.loops, self.depth = f, f.code, [], 0
        self.cur_line = f.node.line
        self.scopes = [{}]
        self.place_label(f.name)
        params = f.node.params
        fixed = f.name in self.entries or f.recursive
        if fixed:
            # An entry function's parameters come from the host, and a
            # recursive function's from its own calls. Both use $r1, $r2, ...
            f.p_in = list(range(1, len(params) + 1))
            if f.recursive and f.node.rtype != VOID:
                f.retv = 1
        else:
            f.p_in = [self.newv() for _ in params]
            f.nospill |= set(f.p_in)
            if f.node.rtype != VOID:
                f.retv = self.newv()
                f.nospill.add(f.retv)
        self.emit('', dst=f.p_in, kind='entry')
        for (pt, pn), r in zip(params, f.p_in):
            v = self.newv()
            self.declare(pn, ('var', v, pt), f.node.line)
            self.move(v, r)
        self.scopes.append({})
        self.stmt(f.node.body)
        self.scopes.pop()
        if not f.code or f.code[-1].kind != 'ctl' or not f.code[-1].text.startswith(('$halt', '$return')):
            self.leave(False)

    def compile(self):
        for name in self.functions:
            self.generate(self.functions[name])
        if any(f.arrays for f in self.functions.values()) and not self.reserve_sp:
            raise NeedStack()
        self.colors = [r for r in range(1, 32) if not (self.reserve_sp and r == SP)]
        for group in self.groups:   # callees first
            for name in group:
                self.bind_calls(self.functions[name])
                Allocator(self, self.functions[name]).run()
            writes = set()
            for name in group:
                f = self.functions[name]
                self.finish(f)
                writes |= f.writes
            for name in group:
                f = self.functions[name]
                if f.recursive:
                    f.clobber = writes
                else:
                    f.clobber = f.writes
                if f.name not in self.entries and not f.recursive:
                    f.param_regs = [f.color.get(r, r) for r in f.p_in]
                    f.ret_reg = f.color.get(f.retv, f.retv) if f.retv is not None else None
        self.uses_stack = any(f.frame for f in self.functions.values())
        if self.uses_stack:
            self.check_stack_region()
        code = []
        for name in self.entries + [n for n in self.functions if n not in self.entries]:
            f = self.functions[name]
            if self.uses_stack and name in self.entries:
                self.default_stack_pointer(f)
            code += f.code
        return schedule(code, self.optimize)

    def bind_calls(self, f):
        """Fills in each call's registers from its callee's convention."""
        for ins in f.code:
            if ins.call is None:
                continue
            callee = self.functions[ins.call]
            intra = callee.group is f.group and f.recursive
            if intra or callee.recursive:
                params = list(range(1, len(callee.node.params) + 1))
                ret = 1 if callee.node.rtype != VOID else None
            else:
                params, ret = callee.param_regs, callee.ret_reg
            if ins.kind == 'par':
                ins.params = params
                ins.dst = set(params)
            elif ins.kind == 'ctl':
                ins.intra = intra
                ins.clobber = set(self.colors) if intra else set(callee.clobber)
                ins.keep = set(params) | ({ret} if ret else set())
                ins.dst = ins.clobber | ({ret} if ret else set())
                ins.src = set(params)
            else:  # the result's copy
                ins.text = '+ %s ($i64) %s $r0' % (R(ins.retmove), R(ret))
                ins.src = {ret}
                ins.move = (ins.retmove, ret)

    def finish(self, f):
        """Physical registers in the text, trivial moves dropped, the frame."""
        color = f.color

        def col(r):
            return color[r] if r >= VBASE else r
        sub = lambda t: re.sub(r'\{v(\d+)\}', lambda m: '$r%d' % color[int(m.group(1))], t)
        array_base = (8 * f.slots + 31) & ~31
        f.frame = ((array_base + f.array_bytes + 31) & ~31) if (f.slots or f.arrays) else 0
        if f.slots > MAX_SLOTS:
            raise CompileError(f.node.line, '%s needs %d frame slots for spills and saves (at most %d): '
                                            'fewer values live at once' % (f.name, f.slots, MAX_SLOTS))
        out = []
        for ins in f.code:
            if ins.kind == 'entry':
                continue
            if ins.move and col(ins.move[0]) == col(ins.move[1]):
                continue
            if ins.kind == 'par':
                pairs = [(p, col(a)) for p, a in zip(ins.params, ins.args) if p != col(a)]
                if not pairs:
                    continue
                ins.text = '|| ' + '  '.join('+ $r%d ($i64) $r%d $r0' % pq for pq in pairs) + ' ;'
                ins.dst, ins.src = {p for p, a in pairs}, {a for p, a in pairs}
                out.append(ins)
                continue
            if ins.kind == 'frameaddr':
                rb, off = col(next(iter(ins.dst))), array_base + ins.offset
                if off <= 511:
                    ins.text, ins.kind = '+ $r%d ($i64) $r31 %d' % (rb, off), 'alu'
                    ins.dst, ins.src = {rb}, {SP}
                    out.append(ins)
                else:
                    a = Ins('$set $r%d 0 _h%x' % (rb, off), dst=[rb])
                    b = Ins('+ $r%d ($i64) $r%d $r31' % (rb, rb), dst=[rb], src=[rb, SP])
                    for x in (a, b):
                        x.line, x.depth = ins.line, ins.depth
                        out.append(x)
                continue
            if ins.kind == 'ctl' and ins.text == '$return' and f.frame:
                out += [x for x in frame_adjust('+', f.frame, ins)]
            ins.text = sub(ins.text)
            ins.dst = {col(r) for r in ins.dst}
            ins.src = {col(r) for r in ins.src}
            out.append(ins)
        if f.frame:
            out[1:1] = frame_adjust('-', f.frame, out[0])
        f.code = out
        writes = set(f.reserved)
        for ins in out:
            if not ins.intra:
                writes |= ins.dst
        writes.discard(0)
        if self.reserve_sp:
            writes.discard(SP)
        f.writes = writes

    def default_stack_pointer(self, f):
        """An entry function started with $r31 = 0 takes thread 0's stack top."""
        top = self.dmem_base + DMEM_SIZE
        if top & 0xFFFF or top >> 32:
            raise CompileError(f.node.line, 'the DMEM base 0x%x is not 64 KB aligned' % self.dmem_base)
        ok = self.new_label('stack_ok')
        code = [Ins('? ($i64) $r31 != $goto %s' % ok, src=[SP], kind='ctl'),
                Ins('$set $r31 2 _h%x' % (top >> 16), dst=[SP]),
                Ins(ok, kind='label')]
        for x in code:
            x.line = f.node.line
        f.code[1:1] = code

    def check_stack_region(self):
        low = DMEM_SIZE - self.stack_size * self.stack_threads
        if low < 0:
            raise CompileError(0, 'the stacks (%d threads of %d bytes) do not fit in DMEM' % (self.stack_threads, self.stack_size))
        for base, size, name in self.global_extents:
            if base + size > low:
                raise CompileError(0, '%s overlaps the stack region (0x%x to 0x%x): use --stack or '
                                      '--stack-threads, or place it lower' % (name, low, DMEM_SIZE - 1))


def frame_adjust(op, size, at):
    """Instructions that move the stack pointer by `size` bytes."""
    out = []
    while size:
        step = min(size, 480)
        x = Ins('%s $r31 ($i64) $r31 %d' % (op, step), dst=[SP], src=[SP])
        x.line, x.depth = at.line, at.depth
        out.append(x)
        size -= step
    return out


# ----------------------------------------------------------------------
# Register allocation
# ----------------------------------------------------------------------


def successors(code):
    labels = {ins.text: i for i, ins in enumerate(code) if ins.kind == 'label'}
    succ = []
    for i, ins in enumerate(code):
        nxt = [i + 1] if i + 1 < len(code) else []
        if ins.kind == 'ctl':
            t = ins.text
            if t.startswith('$return') or t.startswith('$halt'):
                nxt = []
            elif t.startswith('?'):
                target = labels[t.split('$goto')[1].split()[0]]
                nxt = [target] if t.startswith('? ($i64) $r0 == $goto') else nxt + [target]
        succ.append(nxt)
    return succ


def liveness(code):
    """The registers live after each instruction."""
    succ = successors(code)
    n = len(code)
    live_in = [set() for _ in range(n)]
    live_out = [set() for _ in range(n)]
    changed = True
    while changed:
        changed = False
        for i in range(n - 1, -1, -1):
            out = set()
            for s in succ[i]:
                out |= live_in[s]
            inn = code[i].src | (out - code[i].dst)
            if out != live_out[i] or inn != live_in[i]:
                live_out[i], live_in[i] = out, inn
                changed = True
    return live_out


class Allocator:
    """Graph coloring (Chaitin and Briggs, with moves biased toward one
    color) of one function's virtual registers.

    A value live across a call first tries for a register the callee does
    not touch. If none is left, it may take one the callee overwrites, and
    is then saved to the frame before that call and reloaded after it. Only
    when even that fails is it spilled. It is then stored after each
    definition, and loaded before each use."""

    def __init__(self, compiler, f):
        self.c, self.f = compiler, f

    def run(self):
        f, c = self.f, self.c
        colors = [r for r in c.colors if r not in f.reserved]
        saved = set()
        while True:
            live_out = liveness(f.code)
            nodes, adj, forb, removable, pref = self.graph(live_out, saved)
            color, failed = self.color(nodes, adj, forb, pref, colors)
            if not failed:
                break
            spill = []
            for v in failed:
                if v in removable and v not in saved:
                    saved.add(v)
                else:
                    spill.append(v)
            for v in spill:
                if v in f.nospill:
                    raise CompileError(f.node.line, 'too many values live at once in %s' % f.name)
                if not c.reserve_sp:
                    raise NeedStack()
                self.spill(v)
        f.color = color
        f.saved = saved
        self.insert_saves(live_out, color, saved)

    def graph(self, live_out, saved):
        code = self.f.code
        nodes = set()
        for ins in code:
            nodes |= {r for r in ins.dst | ins.src if r >= VBASE}
        adj = {v: set() for v in nodes}
        forb = {v: set() for v in nodes}
        removable, pref = {}, {v: [] for v in nodes}

        def edge(a, b):
            if a == b:
                return
            if a >= VBASE and b >= VBASE:
                adj[a].add(b)
                adj[b].add(a)
            elif a >= VBASE:
                forb[a].add(b)
            elif b >= VBASE:
                forb[b].add(a)
        for i, ins in enumerate(code):
            out = live_out[i]
            call = ins.kind == 'ctl' and ins.call is not None
            for d in ins.dst:
                for l in out:
                    if ins.move and d == ins.move[0] and l == ins.move[1]:
                        continue
                    if call and l >= VBASE and d in ins.clobber and d not in ins.keep and l not in ins.dst:
                        if l not in saved:
                            removable.setdefault(l, set()).add(d)
                            edge(d, l)
                        continue
                    edge(d, l)
            dv = [d for d in ins.dst if d >= VBASE]
            for a in dv:
                for b in dv:
                    edge(a, b)
            if ins.move:
                a, b = ins.move
                if a >= VBASE:
                    pref[a].append(b)
                if b >= VBASE:
                    pref[b].append(a)
            if ins.kind == 'par' and ins.params:
                for p, a in zip(ins.params, ins.args):
                    if a >= VBASE:
                        pref[a].append(p)
        return nodes, adj, forb, removable, pref

    def costs(self, nodes):
        cost = {v: 0.0 for v in nodes}
        for ins in self.f.code:
            w = 10.0 ** min(ins.depth, 5)
            for r in ins.dst | ins.src:
                if r in cost:
                    cost[r] += w
        for v in self.f.nospill:
            if v in cost:
                cost[v] = float('inf')
        return cost

    def color(self, nodes, adj, forb, pref, colors):
        cset = set(colors)
        K = len(colors)
        cost = self.costs(nodes)
        remaining = set(nodes)
        stack = []
        deg = {v: len(adj[v]) + len(forb[v] & cset) for v in nodes}
        while remaining:
            low = [v for v in remaining if deg[v] < K]
            if low:
                v = min(low)
            else:  # a spill candidate, pushed optimistically, since it may still find a color
                v = min(remaining, key=lambda v: (cost[v] / max(1, deg[v]), v))
            stack.append(v)
            remaining.discard(v)
            for n in adj[v]:
                if n in remaining:
                    deg[n] -= 1
        first, last = {}, {}
        for i, ins in enumerate(self.f.code):
            for r in ins.dst | ins.src:
                if r >= VBASE:
                    first.setdefault(r, i)
                    last[r] = i
        spans = {k: [] for k in colors}   # the (first, last) positions of each color's values
        color, failed = {}, []
        for v in reversed(stack):
            used = {color[n] for n in adj[v] if n in color} | forb[v]
            avail = [k for k in colors if k not in used]
            if not avail:
                failed.append(v)
                continue
            choice = None
            for p in pref[v]:
                k = p if p < VBASE else color.get(p)
                if k in avail:
                    choice = k
                    break
            if choice is None:
                choice = self.pick(avail, spans, first.get(v, 0))
            color[v] = choice
            spans[choice].append((first.get(v, 0), last.get(v, 0)))
        return color, failed

    REUSE_GAP = 8

    def pick(self, avail, spans, at):
        """A register for a value first written at position `at`. The first
        choice is one whose last use came at least REUSE_GAP instructions
        earlier, so that reusing it adds no dependence the scheduler would
        have to respect. The next is an unused one (which grows the set a
        call overwrites), and the last the one free the longest."""
        best, best_gap, unused = None, -1, None
        for k in avail:
            if not spans[k]:
                if unused is None:
                    unused = k
                continue
            gap = min((at - l) if l < at else -1 for f, l in spans[k] if f <= at) if \
                any(f <= at for f, l in spans[k]) else 10 ** 9
            if gap >= self.REUSE_GAP and (best is None or gap < best_gap):
                best, best_gap = k, gap
        if best is not None:
            return best
        if unused is not None:
            return unused
        return max(avail, key=lambda k: min((at - l) if l < at else -1 for f, l in spans[k]))

    def slot(self):
        f = self.f
        f.slots += 1
        return 8 * (f.slots - 1)

    def spill(self, v):
        f = self.f
        f.spills += 1
        off = self.slot()
        out = []
        for ins in f.code:
            uses, defs = v in ins.src, v in ins.dst
            if not uses and not defs:
                out.append(ins)
                continue
            t = self.c.newv()
            f.nospill.add(t)
            if uses:
                out.append(self.mem('$ld ($u64) %s [$r31 + %d]' % (R(t), off), [t], [SP], 'mem', ins))
            rename(ins, v, t)
            out.append(ins)
            if defs:
                out.append(self.mem('$st ($u64) [$r31 + %d] %s' % (off, R(t)), [], [SP, t], 'store', ins))
        f.code = out

    def mem(self, text, dst, src, kind, at):
        x = Ins(text, dst, src, kind)
        x.line, x.depth = at.line, at.depth
        return x

    def insert_saves(self, live_out, color, saved):
        f = self.f
        slots = {}
        out = []
        for i, ins in enumerate(f.code):
            after = []
            if ins.kind == 'ctl' and ins.call is not None and saved:
                for l in sorted(live_out[i]):
                    if l in saved and l not in ins.dst and color[l] in ins.clobber - ins.keep:
                        if not self.c.reserve_sp:
                            raise NeedStack()
                        if l not in slots:
                            slots[l] = self.slot()
                            f.saves += 1
                        out.append(self.mem('$st ($u64) [$r31 + %d] %s' % (slots[l], R(l)), [], [SP, l], 'store', ins))
                        after.append(self.mem('$ld ($u64) %s [$r31 + %d]' % (R(l), slots[l]), [l], [SP], 'mem', ins))
            out.append(ins)
            out += after
        f.code = out


def rename(ins, v, t):
    if v in ins.src:
        ins.src = (ins.src - {v}) | {t}
    if v in ins.dst:
        ins.dst = (ins.dst - {v}) | {t}
    ins.text = ins.text.replace('{v%d}' % v, '{v%d}' % t)
    if ins.move:
        ins.move = tuple(t if r == v else r for r in ins.move)
    if ins.args:
        ins.args = [t if r == v else r for r in ins.args]
    if ins.retmove == v:
        ins.retmove = t


# ----------------------------------------------------------------------
# Scheduling into bundles
# ----------------------------------------------------------------------


def schedule(code, optimize):
    """Groups the instructions into bundles, in order. Returns mcode text.
    An instruction joins the open bundle unless it reads or writes a
    register the bundle writes, or the bundle is full."""
    out = ['// Generated by apcc.py (-O%d). Edit the C source, not this file.' % optimize, '']
    group, label, srcline = [], None, None
    written, mem, div = set(), 0, 0

    def flush():
        nonlocal group, label, written, mem, div
        if not group and label is None:
            return
        if not group:
            group = [Ins('$null')]
        head = (label + ':\n') if label else ''
        out.append(head + '    || ' + '  '.join(i.text for i in group) + ' ;')
        group, label, written, mem, div = [], None, set(), 0, 0

    for ins in code:
        if ins.kind == 'label':
            flush()
            if label is not None:  # two labels in a row: an empty bundle for the first
                flush()
            label = ins.text
            continue
        if ins.kind in ('asm', 'par'):
            flush()
            text = ins.text.strip()
            if label is not None:
                out.append(label + ':')
                label = None
            if '||' not in text:
                text = '|| ' + text.rstrip(';').strip() + ' ;'
            out.append('    ' + text)
            continue
        if optimize == 0 and group:
            flush()
        src, dst = ins.src, ins.dst
        if ins.kind == 'ctl' and (ins.text.startswith('$return') or re.match(r'\$call [A-Za-z_]', ins.text)):
            # a call or return reads and writes no register itself: the
            # callee (or the caller) runs after the whole bundle
            src, dst = set(), set()
        fits = (len(group) < 8 and not (src & written) and not (dst & written)
                and not (ins.kind in ('mem', 'store') and mem >= 4)
                and not (ins.kind == 'div' and div >= 1))
        if not fits:
            flush()
        if srcline != ins.line and ins.line:
            out.append('    // line %d' % ins.line)
            srcline = ins.line
        group.append(ins)
        written |= ins.dst
        mem += ins.kind in ('mem', 'store')
        div += ins.kind == 'div'
        if ins.kind == 'ctl':
            flush()
    flush()
    return '\n'.join(out) + '\n'


def as_statement(e):
    """An expression whose value is unused: x++ is then ++x (no copy)."""
    if e.kind == 'incdec' and not e.prefix:
        return Node('incdec', e.line, op=e.op, target=e.target, prefix=True)
    return e


def vtype(node):
    if node.kind != 'str' or node.value not in VECTOR_TYPES:
        raise CompileError(node.line, 'expected a vector type string such as "vi8" (vi/vu/vf 4..32)')
    return '($%s)' % node.value


def flatten(items):
    out = []
    for x in items:
        out += flatten(x) if isinstance(x, list) else [x]
    return out


def find_calls(node, out):
    if isinstance(node, Node):
        if node.kind == 'call':
            out.add(node.name)
        for v in node.__dict__.values():
            find_calls(v, out)
    elif isinstance(node, list):
        for x in node:
            find_calls(x, out)


# ----------------------------------------------------------------------
# Interface
# ----------------------------------------------------------------------


class Result:
    def __init__(self, mcode, data_lines, symbols):
        self.mcode, self.data_lines, self.symbols = mcode, data_lines, symbols


def compile_source(text, filename='<source>', optimize=1, dmem_base=0, stack_size=2048, stack_threads=4):
    """Compiles C text. Returns a Result: mcode text, data-file lines
    (DMEM offsets), {global name: DMEM byte offset}, the entry functions,
    and the stacks: uses_stack, and stack_tops[t], thread t's initial
    $r31 (an address, including dmem_base). dmem_base: the address the
    engine's program uses for DMEM byte 0 (0 for the standalone engine; the
    DMEM window's address in a system, where only that window is local).
    Raises CompileError (with the file name in its message)."""
    try:
        if stack_size % 32 or stack_size <= 0:
            raise CompileError(0, 'the stack size must be a positive multiple of 32 bytes')
        globals_, functions = Parser(tokenize(text)).program()
        try:
            c = Compiler(globals_, functions, optimize, dmem_base, False, stack_size, stack_threads)
            code = c.compile()
        except NeedStack:
            c = Compiler(globals_, functions, optimize, dmem_base, True, stack_size, stack_threads)
            code = c.compile()
        try:
            bundles, labels, _ = mcode.assemble(code)
        except mcode.AsmError as e:
            raise CompileError(0, 'internal error: the generated mcode does not assemble (line %d: %s)'
                               % (e.line, e.message))
        words = len(mcode.object_words(bundles))
        if words > IMEM_WORDS:
            raise CompileError(0, 'the program needs %d IMEM words, and the engine has %d' % (words, IMEM_WORDS))
    except CompileError as e:
        located = CompileError(e.line, e.message)
        located.args = ('%s:%d: %s' % (filename, e.line, e.message),)
        raise located from None
    header = ['// DMEM layout (byte offsets%s):' % (', DMEM at 0x%x' % dmem_base if dmem_base else '')] + \
        ['//   %-16s 0x%04x  %r%s' % (n, b - dmem_base, t, ''.join('[%d]' % d for d in dims))
         for n, (b, t, dims) in sorted(c.globals.items(), key=lambda x: x[1][0])]
    if c.uses_stack:
        header.append('// Stacks: %d threads of %d bytes, from 0x%04x down. Thread t starts with '
                      '$r31 = 0x%x - t * 0x%x.' % (stack_threads, stack_size, DMEM_SIZE - 1,
                                                  dmem_base + DMEM_SIZE, stack_size))
    data = ['%x: 0x%016x' % (i, v) for i, v in sorted(c.data.items())]
    r = Result('\n'.join(header) + '\n' + code, data, {n: b - dmem_base for n, (b, t, d) in c.globals.items()})
    r.entries = c.entries
    r.globals = {n: (b - dmem_base, t, d) for n, (b, t, d) in c.globals.items()}   # offset, type, dims
    r.uses_stack = c.uses_stack
    r.stack_size, r.stack_threads = stack_size, stack_threads
    r.stack_tops = [dmem_base + DMEM_SIZE - t * stack_size for t in range(stack_threads)] if c.uses_stack else []
    r.functions = {n: f for n, f in c.functions.items()}
    r.imem_words = words
    return r


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('source')
    ap.add_argument('-o', '--output', help='the mcode file (default: the source with .mcode)')
    ap.add_argument('--data', help='the data file (default: the source with .data)')
    ap.add_argument('--symbols', help='also write the globals\' DMEM addresses here')
    ap.add_argument('-O', dest='optimize', type=int, default=1, choices=(0, 1),
                    help='0: one instruction per bundle; 1 (default): pack independent instructions')
    ap.add_argument('--dmem-base', type=lambda v: int(v, 0), default=0,
                    help='the address of DMEM byte 0 for the program (default 0: the standalone engine; '
                         '0x01000000 for engine 0 in sparc_apara, whose DMEM is a window)')
    ap.add_argument('--stack', type=lambda v: int(v, 0), default=2048,
                    help='bytes of stack per thread, if the program needs a stack (default 2048)')
    ap.add_argument('--stack-threads', type=int, default=4,
                    help='threads with a stack region (default 4)')
    a = ap.parse_args()
    with open(a.source) as f:
        text = f.read()
    try:
        r = compile_source(text, a.source, a.optimize, a.dmem_base, a.stack, a.stack_threads)
    except CompileError as e:
        sys.exit('%s: error: %s' % (os.path.basename(sys.argv[0]), e.args[0]))
    stem = os.path.splitext(a.source)[0]
    with open(a.output or stem + '.mcode', 'w') as f:
        f.write(r.mcode)
    with open(a.data or stem + '.data', 'w') as f:
        f.write(''.join(l + '\n' for l in r.data_lines))
    if a.symbols:
        with open(a.symbols, 'w') as f:
            for n, b in sorted(r.symbols.items(), key=lambda x: x[1]):
                f.write('%s 0x%x\n' % (n, b))
            for t, top in enumerate(r.stack_tops):
                f.write('__stack_top%d 0x%x\n' % (t, top - a.dmem_base))


if __name__ == '__main__':
    main()
