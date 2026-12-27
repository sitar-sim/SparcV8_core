#!/usr/bin/env python3
"""
apcc.py: a small C compiler for the APARA engine.

    apcc.py prog.c                 # writes prog.mcode and prog.data
    apcc.py prog.c -o out.mcode --data out.data --symbols out.sym -O0

Compiles a C subset to mcode, the engine's assembly language (Ref
docs/source/apara/compiler.md for the language, include/apara.h for the
intrinsics, and README.md for the compiler's tests). The program and its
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

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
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
    # A2: wide and stepping transfers
    '__ld128': (0, 3), '__ld256': (0, 5), '__st128': (0, 3), '__st256': (0, 5),
    '__ld64_inc': (0, 3), '__st64_inc': (0, 4),
}
WIDE = {'__ld128': 2, '__ld256': 4, '__st128': 2, '__st256': 4}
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
            toks += expand(Tok(kind, s, line), defines, ())
    return toks


def expand(tok, defines, inside):
    """The tokens a token stands for. A macro's text may use other macros,
    also ones defined after it, but never itself."""
    if tok.kind != 'id' or tok.text not in defines or tok.text in inside:
        return [tok]
    out = []
    for t in defines[tok.text]:
        out += expand(Tok(t.kind, t.text, tok.line), defines, inside + (tok.text,))
    return out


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
            at, bank, align = self.placement()
            init = None
            if self.accept('='):
                init = self.initializer()
            decls.append(Node('global', line, ctype=t, name=name, dims=dims, at=at, init=init, bank=bank, align=align))
            if self.accept(';'):
                return decls
            self.expect(',')
            name = self.ident()

    def placement(self):
        """__at(addr), __bank(k) and __align(n), in any order, after a declarator."""
        at = bank = align = None
        while True:
            t = self.peek()
            if t is None or t.text not in ('__at', '__bank', '__align'):
                return at, bank, align
            self.next()
            self.expect('(')
            v = self.const_int()
            self.expect(')')
            if t.text == '__at':
                at = v
            elif t.text == '__bank':
                if v not in (0, 1):
                    raise CompileError(t.line, '__bank(%d): DMEM has banks 0 and 1' % v)
                bank = v
            else:
                if v < 8 or v > 4096 or v & (v - 1):
                    raise CompileError(t.line, '__align(%d): a power of two from 8 to 4096' % v)
                align = v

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
                at, bank, align = self.placement()
                if at is not None or bank is not None:
                    raise CompileError(line, '__at and __bank place globals (a local array is on the stack)')
                if align is not None and not dims:
                    raise CompileError(line, '__align applies to arrays')
                init = (self.initializer() if dims else self.expr()) if self.accept('=') else None
                decls.append(Node('local', line, ctype=ctype, name=name, init=init, dims=dims, align=align))
                if self.accept(';'):
                    break
                self.expect(',')
            return Node('block', line, stmts=decls, scope=False)
        if self.accept('__unroll'):
            self.expect('(')
            n = self.const_int()
            self.expect(')')
            if self.peek() is None or self.peek().text != 'for':
                raise CompileError(line, '__unroll(n) goes just before a for loop')
            loop = self.statement()
            loop.unroll = n
            return loop
        if self.accept('__bundle'):
            body = self.block()
            return Node('bundle', line, stmts=body.stmts)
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
            n = Node('num', t.line, value=parse_number(t.text), text=t.text)
            if const_typed(n) is None:
                raise CompileError(t.line, '%s is too large for a float' % t.text)
            return n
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
        return ('int', int(t, 16), 'u' in text[len(t):].lower() or int(t, 16) >> 63 == 1)
    t = text.rstrip('uUlLfF')
    suffix = text[len(t):].lower()
    if '.' in t or 'e' in t.lower() or 'f' in suffix:
        return ('float', float(t), 'f' in suffix)
    return ('int', int(t, 10), 'u' in suffix)


def arith_type(a, b):
    """The type of an arithmetic result, from its operands' types."""
    if a.is_float or b.is_float:
        return F64 if (a == F64 or b == F64) else F32
    return U64 if (not a.signed and a.bits == 64) or (not b.signed and b.bits == 64) else I64


def convert_constant(v, to):
    """The constant v as a value of type `to` (a Python int or float), or
    None if C does not define the conversion."""
    if to.is_float:
        try:
            return struct.unpack('>f', struct.pack('>f', v))[0] if to.bits == 32 else float(v)
        except OverflowError:
            return None
    if isinstance(v, float):
        if v != v or abs(v) >= 2.0 ** 64:
            return None
        v = int(v)
    v &= (1 << to.bits) - 1
    return v - (1 << to.bits) if to.signed and v >> (to.bits - 1) else v


def const_typed(e):
    """A constant expression as (value, type), computed as the engine would
    compute it: integers in 64 bits, floats rounded to their type. None if
    e is not constant, or its value is not defined (a division by zero, a
    shift by more than 63), which is then left to the running program."""
    if e.kind == 'num':
        kind, v, flag = e.value
        ct = (F32 if flag else F64) if kind == 'float' else (U64 if flag else I64)
        v = convert_constant(v, ct)
        return None if v is None else (v, ct)
    if e.kind == 'cast' and e.ctype != VOID:
        c = const_typed(e.e)
        v = convert_constant(c[0], e.ctype) if c else None
        return None if v is None else (v, e.ctype)
    if e.kind == 'unary':
        c = const_typed(e.e)
        if c is None:
            return None
        v, ct = c
        if e.op == '!':
            return int(not v), I64
        ct = ct if ct.is_float else arith_type(ct, I64)
        if e.op == '-':
            return convert_constant(-v, ct), ct
        return None if ct.is_float else (convert_constant(~v, ct), ct)
    if e.kind == 'binary':
        l, r = const_typed(e.left), const_typed(e.right)
        if l is None or r is None:
            return None
        op, ct = e.op, arith_type(l[1], r[1])
        if op in ('<<', '>>'):
            ct, a, b = arith_type(l[1], I64), l[0], r[0]
            if ct.is_float or r[1].is_float or not 0 <= b < 64:
                return None
            return convert_constant(a << b if op == '<<' else a >> b, ct), ct
        a, b = convert_constant(l[0], ct), convert_constant(r[0], ct)
        if a is None or b is None:
            return None
        if op in ('<', '>', '<=', '>=', '==', '!='):
            return int({'<': a < b, '>': a > b, '<=': a <= b, '>=': a >= b, '==': a == b, '!=': a != b}[op]), I64
        if op in ('/', '%') and b == 0:
            return None
        if ct.is_float:
            v = {'+': lambda: a + b, '-': lambda: a - b, '*': lambda: a * b, '/': lambda: a / b}.get(op, lambda: None)()
        elif op in ('/', '%'):
            q = abs(a) // abs(b) * (1 if (a < 0) == (b < 0) else -1)   # toward zero
            v = q if op == '/' else a - q * b
        else:
            v = {'+': lambda: a + b, '-': lambda: a - b, '*': lambda: a * b, '&': lambda: a & b,
                 '|': lambda: a | b, '^': lambda: a ^ b}.get(op, lambda: None)()
        v = None if v is None else convert_constant(v, ct)
        return None if v is None else (v, ct)
    return None


def const_eval(e):
    """A constant expression's value (int or float), or None."""
    c = const_typed(e)
    return None if c is None else c[0]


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
        self.group = None     # registers that must be consecutive ($u128, $u256 transfers)
        self.members = None   # a __bundle group's instructions
        self.region = None    # a load's or store's memory: ('g', global, byte range or None),
                              # ('l', local array), ('s', frame slot offset), or None (unknown)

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
        self.group_of = {}         # a variable's register group (a wide transfer's), as a tuple
        self.loops = []            # (first label, end label, line) of each loop, for the report
        self.slots = 0             # frame slots (spills and saves)
        self.spills, self.saves = 0, 0
        self.saved = set()
        self.loops = []
        self.frame = 0
        # the calling convention, known once the function is allocated
        self.param_regs, self.ret_reg, self.clobber = [], None, set()
        self.color = {}


class NeedStack(Exception):
    """Allocation found that the program needs a stack. It is compiled
    again, with $r31 reserved as the stack pointer."""


class Compiler:
    def __init__(self, globals_, functions, optimize=1, dmem_base=0, reserve_sp=False,
                 stack_size=2048, stack_threads=4, trace=None):
        self.optimize = optimize
        self.trace = trace or (lambda stage, f, code: None)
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
        bank1 = DMEM_SIZE // 2   # where __bank(1) globals go, in order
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
            align = getattr(g, 'align', None) or 8
            bank = getattr(g, 'bank', None)
            if g.at is not None:
                base = g.at
                if bank is not None and (base >= DMEM_SIZE // 2) != (bank == 1):
                    raise CompileError(g.line, '%s: __at(0x%x) is not in bank %d' % (g.name, base, bank))
            elif bank == 1:
                base = (bank1 + align - 1) & ~(align - 1)
            else:
                base = (addr + align - 1) & ~(align - 1)
            if base % align:
                raise CompileError(g.line, '%s: __at(0x%x) is not a multiple of %d' % (g.name, base, align))
            if bank == 0 and base + size > DMEM_SIZE // 2:
                raise CompileError(g.line, '%s does not fit in bank 0 (32 KB)' % g.name)
            if base + size > DMEM_SIZE:
                raise CompileError(g.line, '%s does not fit in DMEM (64 KB)' % g.name)
            for (b, s, name) in used:
                if base < b + s and b < base + size:
                    raise CompileError(g.line, '%s overlaps %s in DMEM' % (g.name, name))
            used.append((base, size, g.name))
            if g.at is None and bank == 1:
                bank1 = (base + size + 7) & ~7
            elif g.at is None:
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
        # the scaled-index cache (Ref scaled) holds within a basic block,
        # while the variable keeps its value
        if ins.kind in ('ctl', 'asm'):
            self.cse = {}
        elif ins.dst and self.cse:
            self.cse = {key: v for key, v in self.cse.items() if key[0] not in ins.dst}
        return ins

    def emit(self, text, dst=(), src=(), kind='alu'):
        return self.add(Ins(text, dst, src, kind))

    def new_label(self, what):
        while True:
            self.label_count += 1
            name = 'L%d_%s' % (self.label_count, what)
            if name not in self.functions:   # a function's name is a label too
                return name

    def place_label(self, name):
        self.code.append(Ins(name, kind='label'))
        self.cse = {}

    def temp(self, ctype):
        return Operand(self.newv(), ctype, True)

    def free(self, op):
        """Nothing to do. Liveness decides when a register is free."""

    def jump(self, label):
        self.emit('? ($i64) $r0 == $goto %s' % label, kind='ctl')

    def load_const(self, value, ctype, op=None):
        hoist = op is None and self.depth > 0 and self.preheader is not None
        if hoist:
            # A constant that needs $set, inside a loop, is built once before
            # the outermost loop, and shared (read only) by its uses.
            key = (value if not ctype.is_float else float_bits(float(value), ctype.bits), ctype.is_float, ctype.bits)
            small = not ctype.is_float and -512 <= (int(value) & ((1 << 64) - 1)) - \
                ((1 << 64) if (int(value) >> 63) & 1 else 0) <= 511
            if not small:
                if key not in self.consts:
                    code, self.code = self.code, []
                    depth, self.depth = self.depth, 0
                    t = self.load_const(value, ctype, self.temp(ctype))
                    built, self.code, self.depth = self.code, code, depth
                    self.code[self.preheader:self.preheader] = built
                    self.preheader += len(built)
                    self.hoisted += len(built)
                    self.consts[key] = t.reg
                return Operand(self.consts[key], ctype, False)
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

    def type_of(self, e):
        """The type gen(e) will give, without generating code."""
        k = e.kind
        if k == 'num':
            return const_typed(e)[1]
        if k == 'value':
            return e.operand.ctype
        if k in ('var', 'index'):
            loc = self.find(e.name)
            if loc is not None:
                return loc[2] if loc[0] == 'var' else (I64 if k == 'var' else loc[1].ctype)
            if e.name not in self.globals:
                raise CompileError(e.line, '%s is not defined' % e.name)
            _, ct, dims = self.globals[e.name]
            return I64 if k == 'var' and dims else ct
        if k == 'cast':
            return e.ctype
        if k == 'unary':
            return I64 if e.op == '!' else self.promoted(self.type_of(e.e))
        if k == 'binary':
            if e.op in ('<', '>', '<=', '>=', '==', '!=', '&&', '||'):
                return I64
            if e.op in ('<<', '>>'):
                return self.promoted(self.type_of(e.left))
            return arith_type(self.type_of(e.left), self.type_of(e.right))
        if k in ('assign', 'incdec'):
            return self.type_of(e.target)
        if k == 'ternary':
            return self.common_type(e, self.type_of(e.a), self.type_of(e.b))
        if k == 'call' and e.name in self.functions:
            return self.functions[e.name].node.rtype
        if k == 'call' and e.name in INTRINSICS:
            if e.name.startswith('__st') or e.name in ('__ld128', '__ld256', '__halt'):
                return VOID
            if e.name == '__fsqrt':
                return self.type_of(e.args[0])
            if e.name in ('__dot', '__dot_acc') and vtype(e.args[0]).startswith('($vf'):
                return F32
        return I64

    def promoted(self, ct):
        """The type of a unary or shift result: small integers become int64_t."""
        return ct if ct.is_float else arith_type(ct, I64)

    def common_type(self, e, a, b):
        """The type of c ? a : b."""
        if (a == VOID) != (b == VOID):
            raise CompileError(e.line, 'only one side of ?: has a value')
        return a if a == b else arith_type(a, b)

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

    def gen(self, e):
        """Evaluates e, which must have a value (Ref gen_any)."""
        op = self.gen_any(e)
        if op.ctype == VOID:
            raise CompileError(e.line, 'this has no value (it is void), and one is needed here')
        return op

    def gen_any(self, e):
        """Evaluates e. Returns an Operand (a temp, or a variable's own
        register, which the caller must not modify). Its type is VOID if e
        has no value."""
        self.cur_line = e.line
        k = e.kind
        if k == 'num':
            kind, v, flag = e.value
            if kind == 'float':
                return self.load_const(v, F32 if flag else F64)
            return self.load_const(v, U64 if flag else I64)
        if k == 'value':   # already evaluated (Ref update)
            return e.operand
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
                return self.load_global(base, ct, None, ('g', e.name, (base, base + ct.size)))
            raise CompileError(e.line, '%s is not defined' % e.name)
        if k == 'index':
            base, ct, idx = self.element(e)
            return self.load_global(base, ct, idx, self.last_region)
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
            b = self.load_const(base, I64)   # may be shared by the whole loop, so only read
            t = self.temp(I64)
            self.emit('+ %s ($i64) %s %s' % (R(t.reg), R(b.reg), R(idx.reg)), dst=[t.reg], src=[b.reg, idx.reg])
            return t
        if k == 'cast':
            return self.convert(self.gen(e.e), e.ctype)
        if k == 'unary':
            if e.op == '!':
                return self.bool_value(e)
            a = self.gen(e.e)
            ct = a.ctype if a.ctype.is_float else (I64 if a.ctype.signed or a.ctype.bits < 64 else U64)
            t = self.temp(ct)
            if e.op == '-' and ct.is_float:   # flip the sign bit: 0 - x would turn 0.0 into 0.0, not -0.0
                sign = self.load_const(1 << (ct.bits - 1), U64)
                self.emit('^ %s ($i64) %s %s' % (R(t.reg), R(a.reg), R(sign.reg)), dst=[t.reg], src=[a.reg, sign.reg])
            elif e.op == '-':
                self.emit('- %s ($i64) $r0 %s' % (R(t.reg), R(a.reg)), dst=[t.reg], src=[a.reg])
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
            if e.target.kind == 'index':
                return self.update(e.target, e.op[0], one, e.line)[0]
            old = self.gen(e.target)
            keep = self.temp(old.ctype)
            self.move(keep.reg, old.reg)
            self.assign(Node('assign', e.line, op='+=' if e.op == '++' else '-=', target=e.target, value=one))
            return keep
        if k == 'ternary':
            ct = self.type_of(e)
            out = Operand(0, VOID, False) if ct == VOID else self.temp(ct)
            l_else, l_end = self.new_label('else'), self.new_label('end')
            self.branch(e.cond, l_else, False)
            a = self.gen_any(e.a)
            if ct != VOID:
                self.move(out.reg, self.convert(a, ct).reg)
            self.jump(l_end)
            self.place_label(l_else)
            b = self.gen_any(e.b)
            if ct != VOID:
                self.move(out.reg, self.convert(b, ct).reg)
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
            region = ('l', e.name, None)
        elif loc is None and e.name in self.globals and self.globals[e.name][2]:
            base, ct, dims = self.globals[e.name]
            local = None
            region = ('g', e.name, None)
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
            idx, c = split_constant(idx)   # i + 3: i here, and 3 into the constant
            const_off += c * k
            term = self.scaled(self.convert(self.gen(idx), I64), k)
            if off is None:
                off = term
            else:
                t = off if off.temp else self.temp(I64)
                self.emit('+ %s ($i64) %s %s' % (R(t.reg), R(off.reg), R(term.reg)), dst=[t.reg], src=[off.reg, term.reg])
                off = t
        # The memory this element is in, for the scheduler (Ref may_alias).
        # It is set only here: the indices above may be elements of other
        # arrays, and generating them sets last_region too.
        self.last_region = region
        if local is None:
            if off is None:   # a constant element: its exact bytes
                self.last_region = ('g', e.name, (base + const_off, base + const_off + ct.size))
            return base + const_off, ct, off   # off is only read, so a variable's own register will do
        b = self.frame_address(local, const_off)
        if off is None:
            return 0, ct, b
        self.emit('+ %s ($i64) %s %s' % (R(b.reg), R(b.reg), R(off.reg)), dst=[b.reg], src=[b.reg, off.reg])
        return 0, ct, b

    def scaled(self, v, k):
        """v * k (k > 0, a constant), as a shift when k is a power of two.
        For a variable, the result is kept for the rest of the basic block,
        so that A[i][k] and B[j][k] compute k * 4 once."""
        if k == 1:
            return v
        if not v.temp:
            key = (v.reg, k)
            if key in self.cse:
                return Operand(self.cse[key], I64, False)
        t = v if v.temp else self.temp(I64)
        if k & (k - 1) == 0:
            self.emit('<< %s ($i64) %s %d' % (R(t.reg), R(v.reg), k.bit_length() - 1), dst=[t.reg], src=[v.reg])
        elif k <= 511:
            self.emit('* %s ($i64) %s %d' % (R(t.reg), R(v.reg), k), dst=[t.reg], src=[v.reg])
        else:
            kk = self.load_const(k, I64)
            self.emit('* %s ($i64) %s %s' % (R(t.reg), R(v.reg), R(kk.reg)), dst=[t.reg], src=[v.reg, kk.reg])
        if not v.temp:
            self.cse[(v.reg, k)] = t.reg
            return Operand(t.reg, I64, False)   # shared: only read
        return t

    def wide(self, e, k, load):
        """__ld128/__ld256(addr, a, b, ...) and __st128/__st256(addr, a, b, ...):
        k consecutive dwords in one transfer, to or from k registers that
        the allocator makes consecutive."""
        size = 8 * k
        addr, srcs, region = self.address_of(e.args[0], size)
        if region and region[0] == 'g' and region[2] is not None and region[2][0] % size:
            raise CompileError(e.line, '%s: the address 0x%x is not a multiple of %d' % (e.name, region[2][0], size))
        tc = '($u128)' if k == 2 else '($u256)'
        regs = [self.find(a.name)[1] if a.kind == 'var' and self.find(a.name) is not None
                and self.find(a.name)[0] == 'var' else None for a in e.args[1:]]
        # The variables themselves can be the consecutive registers, when
        # they are distinct and in no other group. Otherwise the transfer
        # goes through fresh registers, and moves.
        direct = None not in regs and len(set(regs)) == k and \
            all(self.f.group_of.get(r, tuple(regs)) == tuple(regs) for r in regs)
        if direct:
            group = regs
            for r in regs:
                self.f.group_of[r] = tuple(regs)
        else:
            group = [self.newv() for _ in range(k)]
        self.f.nospill |= set(group)
        if load:
            if None in regs:
                bad = e.args[1 + regs.index(None)]
                raise CompileError(e.line, '%s: the values go into local variables, and %s is not one'
                                   % (e.name, getattr(bad, 'name', 'this')))
            if len(set(regs)) != k:
                raise CompileError(e.line, '%s: the %d variables must be different' % (e.name, k))
            for a in e.args[1:]:
                if self.find(a.name)[2].bits != 64:
                    raise CompileError(e.line, '%s: %s must be a 64-bit variable, since it receives 64 bits'
                                       % (e.name, a.name))
            ins = self.emit('$ld %s %s %s' % (tc, R(group[0]), addr), dst=group, src=srcs, kind='mem')
            ins.group, ins.region = group, region
            if not direct:
                for v, g in zip(regs, group):
                    self.move(v, g)
        else:
            if not direct:
                values = [self.gen(a) for a in e.args[1:]]
                for g, v in zip(group, values):
                    ins = self.emit('+ %s ($i64) %s $r0' % (R(g), R(v.reg)), dst=[g], src=[v.reg])
                    ins.move = (g, v.reg)
            ins = self.emit('$st %s %s %s' % (tc, addr, R(group[0])), src=srcs + group, kind='store')
            ins.group, ins.region = group, region
        return Operand(0, VOID, False)

    def stepping(self, e, load):
        """x = __ld64_inc(base, off, n), __st64_inc(base, off, n, v): the
        dword at base + off, after which off += 8 * n, in one instruction."""
        off = e.args[1]
        if off.kind != 'var' or self.find(off.name) is None or self.find(off.name)[0] != 'var':
            raise CompileError(e.line, '%s: the offset must be a local variable' % e.name)
        step = const_eval(e.args[2])
        if not isinstance(step, int) or not -16 <= step <= 15:
            raise CompileError(e.line, '%s: the step must be a constant from -16 to 15' % e.name)
        o = self.find(off.name)[1]
        base = self.convert(self.gen(e.args[0]), I64)
        incr = '' if step == 0 else (' ++%d' % step) if step > 0 else (' --%d' % -step)
        written = [o] if step else []   # without a step, the offset is only read
        if load:
            t = self.temp(I64)
            ins = self.emit('$ld ($i64) %s [%s + %s%s]' % (R(t.reg), R(base.reg), R(o), incr),
                            dst=[t.reg] + written, src=[base.reg, o], kind='mem')
            return t
        v = self.gen(e.args[3])
        ins = self.emit('$st ($i64) [%s + %s%s] %s' % (R(base.reg), R(o), incr, R(v.reg)),
                        dst=written, src=[base.reg, o, v.reg], kind='store')
        del ins
        return Operand(0, VOID, False)

    def copy(self, op):
        t = self.temp(op.ctype)
        self.move(t.reg, op.reg)
        return t

    def address_of(self, e, size=8):
        """The '[rs1 + ...]' operand of a load or store of `size` bytes at
        the address e, its source registers, and the memory it touches.
        &A[i] folds A's address into the instruction's offset."""
        if e.kind == 'addr' and e.e.kind == 'index':
            base, ct, idx = self.element(e.e)
            region = self.last_region
            if region[0] == 'g' and region[2] is not None:
                region = ('g', region[1], (region[2][0], region[2][0] + size))
            addr, srcs = self.address_operands(base, idx)
            return addr, srcs, region
        if e.kind == 'var' and self.find(e.name) is None and e.name in self.globals and self.globals[e.name][2]:
            base = self.globals[e.name][0]   # an array's name: its first element
            addr, srcs = self.address_operands(base, None)
            return addr, srcs, ('g', e.name, (base, base + size))
        a = self.convert(self.gen(e), I64)
        return '[%s + 0]' % R(a.reg), [a.reg], None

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

    def load_global(self, base, ct, idx, region=None):
        addr, srcs = self.address_operands(base, idx)
        t = self.temp(ct)
        ins = self.emit('$ld %s %s %s' % (self.mem_type(ct), R(t.reg), addr), dst=[t.reg], src=srcs, kind='mem')
        ins.region = region
        return t

    def store_global(self, base, ct, idx, value, region=None):
        addr, srcs = self.address_operands(base, idx)
        ins = self.emit('$st %s %s %s' % (self.mem_type(ct), addr, R(value.reg)), src=srcs + [value.reg], kind='store')
        ins.region = region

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
            ct = self.promoted(a.ctype) if op in ('<<', '>>') else arith_type(a.ctype, self.type_of(right))
            t = dest if dest is not None else (a if a.temp else self.temp(ct))
            tc = '($u64)' if (ct == U64 and op == '>>') else '($i64)'
            self.emit('%s %s %s %s %d' % (op, R(t.reg), tc, R(a.reg), imm), dst=[t.reg], src=[a.reg])
            return Operand(t.reg, ct, t.temp)
        b = self.gen(right)
        ct = arith_type(a.ctype, b.ctype)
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
        ct = arith_type(a.ctype, b.ctype)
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
        if e.op != '=' and target.kind == 'index':
            return self.update(target, e.op[:-1], e.value, e.line)[1]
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
                    value.args[1].kind == 'var' and value.args[1].name == target.name and
                    (ct == F32 if vtype(value.args[0]).startswith('($vf') else ct.is_int and ct.bits == 64)):
                a, b = self.gen(value.args[2]), self.gen(value.args[3])
                self.emit('$dot $accumulate %s %s %s %s' % (R(reg), vtype(value.args[0]), R(a.reg), R(b.reg)),
                          dst=[reg], src=[reg, a.reg, b.reg])
                return Operand(reg, ct, False)
            dest = Operand(reg, ct, False)
            c = const_eval(value)
            c = None if c is None else convert_constant(c, ct)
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
            self.store_global(base, ct, None, v, ('g', target.name, (base, base + ct.size)))
            return v
        if target.kind == 'index':
            loc = self.find(target.name)
            if loc is not None and loc[0] == 'array':
                ct = loc[1].ctype
            else:
                ct = self.globals.get(target.name, (0, I64, []))[1]
            v = self.convert(self.gen(value), ct)
            base, ct, idx = self.element(target)
            self.store_global(base, ct, idx, v, self.last_region)
            return v
        name = getattr(target, 'name', None)
        if name is not None and loc is None and name not in self.globals:
            raise CompileError(e.line, '%s is not defined' % name)
        raise CompileError(e.line, 'cannot assign to %s' % (name or 'this'))

    def update(self, target, op, value, line):
        """A[i] op= value, with A[i]'s address computed once, since the index
        may have side effects. Returns the old and the new value."""
        base, ct, idx = self.element(target)
        region = self.last_region
        old = self.load_global(base, ct, idx, region)
        left = Node('value', line, operand=Operand(old.reg, ct, False))
        new = self.convert(self.gen(Node('binary', line, op=op, left=left, right=value)), ct)
        self.store_global(base, ct, idx, new, region)
        return left.operand, new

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
            addr, srcs, region = self.address_of(e.args[0])
            t = self.temp(I64)
            ins = self.emit('$ld ($i64) %s %s' % (R(t.reg), addr), dst=[t.reg], src=srcs, kind='mem')
            ins.region = region
            return t
        if n == '__st64':
            addr, srcs, region = self.address_of(e.args[0])
            v = self.gen(e.args[1])
            ins = self.emit('$st ($i64) %s %s' % (addr, R(v.reg)), src=srcs + [v.reg], kind='store')
            ins.region = region
            return Operand(0, VOID, False)
        if n in WIDE:
            return self.wide(e, WIDE[n], n.startswith('__ld'))
        if n in ('__ld64_inc', '__st64_inc'):
            return self.stepping(e, n == '__ld64_inc')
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
            acc = self.convert(self.gen(e.args[1]), F32 if vt.startswith('($vf') else I64)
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
            self.gen_any(as_statement(s.expr))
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
        elif k == 'for' and getattr(s, 'unroll', None):
            self.stmt(unroll_loop(s, lambda name: self.find(name) is not None, self.functions))
        elif k == 'bundle':
            self.bundle(s)
        elif k == 'for':
            self.scopes.append({})
            outermost = self.depth == 0
            if outermost:
                self.preheader, self.consts = len(self.code), {}
            if s.init is not None:
                self.stmt(s.init)
            l_body, l_cont, l_end = self.new_label('loop'), self.new_label('next'), self.new_label('done')
            tag = (' (unrolled by %d)' % s.unrolled) if getattr(s, 'unrolled', None) else \
                (' (the remainder)' if getattr(s, 'remainder', False) else '')
            self.f.loops.append((l_body, l_end, s.line, self.depth + 1, tag))
            if s.test_first and s.cond is not None:
                self.branch(s.cond, l_end, False)
            self.loops.append((l_cont, l_end))
            self.depth += 1
            self.place_label(l_body)
            self.stmt(s.body)
            self.place_label(l_cont)
            if s.step is not None:
                self.gen_any(as_statement(s.step))
            if s.cond is None:
                self.jump(l_body)
            else:
                self.branch(s.cond, l_body, True)
            self.depth -= 1
            self.loops.pop()
            self.place_label(l_end)
            self.scopes.pop()
            if outermost:
                self.preheader = None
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

    STORES = ('__st64', '__st128', '__st256', '__st64_inc')

    def bundle(self, s):
        """__bundle { s1; s2; ... }: the statements keep their C meaning, and
        the last instruction of each (the one that writes its result) goes
        into one bundle. The work that prepares their operands comes first.
        The bundle then gives the same result as the statements one after
        another only if no statement reads a variable, or memory that may
        be the same, that an earlier one writes. The compiler checks that."""
        names = {}
        for sc in self.scopes:
            for n, v in sc.items():
                if v[0] == 'var':
                    names[v[1]] = n
        pieces = []
        for st in s.stmts:
            ok = st.kind == 'expr' and (st.expr.kind in ('assign', 'incdec') or
                                        (st.expr.kind == 'call' and st.expr.name in self.STORES))
            if not ok:
                raise CompileError(st.line, '__bundle holds assignments, ++, -- and store intrinsics only')
            mark, vmark, hoisted = len(self.code), self.vcount, self.hoisted
            self.stmt(st)
            mark += self.hoisted - hoisted   # constants built before the loop moved the statement's code
            piece = self.code[mark:]
            del self.code[mark:]
            real = [x for x in piece if x.kind != 'label']
            if len(real) != len(piece):
                raise CompileError(st.line, '__bundle: this statement needs a branch (a comparison or ?: in a '
                                            'value), so it cannot be part of a bundle')
            if not piece:
                raise CompileError(st.line, '__bundle: this statement does nothing')
            final, prep = piece[-1], piece[:-1]
            for x in prep:
                if any(r <= vmark for r in x.dst):
                    raise CompileError(st.line, '__bundle: this statement takes more than one instruction to '
                                                'write its result (as a narrow type, wrapped after the '
                                                'arithmetic, does). Use a 64-bit variable, or move it out of '
                                                'the bundle')
            if final.kind in ('ctl', 'asm', 'par'):
                raise CompileError(st.line, '__bundle: this statement cannot be part of a bundle')
            pieces.append((st, prep, final, vmark))
        # the C meaning: no statement reads what an earlier one writes
        for j, (sj, pj, fj, vj) in enumerate(pieces):
            reads = set()
            for x in pj + [fj]:
                reads |= {r for r in x.src if r <= vj}
            loads = [x for x in pj + [fj] if x.kind == 'mem' or (x.kind == 'store' and x is not fj)]
            calls = any(x.kind == 'ctl' for x in pj)
            for i in range(j):
                si, pi, fi, vi = pieces[i]
                wrote = {r for r in fi.dst if r <= vi}
                both = reads & wrote
                if both:
                    raise CompileError(sj.line, '__bundle: this statement reads %s, which the statement at line %d '
                                                'writes. In a bundle every instruction reads the values from '
                                                'before it, so the two would not compute what C says. Order the '
                                                'statements so that none reads what an earlier one writes'
                                       % (names.get(min(both), 'a variable'), si.line))
                twice = {r for r in fj.dst if r <= vj} & wrote
                if twice:
                    raise CompileError(sj.line, '__bundle: %s is written twice (also at line %d)'
                                       % (names.get(min(twice), 'a variable'), si.line))
                if fi.kind == 'store':
                    if calls:
                        raise CompileError(sj.line, '__bundle: this statement calls a function, which may read or '
                                                    'write what the store at line %d writes' % si.line)
                    for x in loads:
                        if may_alias(fi.region, x.region):
                            raise CompileError(sj.line, '__bundle: this statement reads or writes memory that the store '
                                                        'at line %d may write' % si.line)
        finals = [f for _, _, f, _ in pieces]
        if not finals:
            return
        if len(finals) > 8 or sum(f.kind in ('mem', 'store') for f in finals) > 4 or \
                sum(f.kind == 'div' for f in finals) > 1:
            raise CompileError(s.line, '__bundle: %d instructions, %d of them loads or stores and %d divides, do '
                                       'not fit in one bundle (at most 8, 4 and 1)'
                               % (len(finals), sum(f.kind in ('mem', 'store') for f in finals),
                                  sum(f.kind == 'div' for f in finals)))
        for _, prep, _, _ in pieces:
            self.code += prep
        g = self.emit('', dst=set().union(*[f.dst for f in finals]), src=set().union(*[f.src for f in finals]),
                      kind='group')
        g.members = finals
        g.line = s.line
        self.cse = {}

    def local_array(self, s):
        if not self.reserve_sp:
            raise NeedStack()
        if s.init is not None:
            raise CompileError(s.line, 'a local array cannot have an initializer: assign its elements')
        align = getattr(s, 'align', None) or (32 if s.ctype.size * max(1, s.dims[-1]) >= 32 else 8)
        if align > 32:
            raise CompileError(s.line, '__align(%d): a local array can be aligned to at most 32 bytes '
                                       '(the stack pointer\'s alignment)' % align)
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
        self.cse = {}
        self.preheader, self.consts = None, {}
        self.hoisted = 0   # instructions moved before a loop so far (Ref load_const)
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
        self.trace('start', None, [])
        for name in self.functions:
            self.generate(self.functions[name])
        if any(f.arrays for f in self.functions.values()) and not self.reserve_sp:
            raise NeedStack()
        self.colors = [r for r in range(1, 32) if not (self.reserve_sp and r == SP)]
        for group in self.groups:   # callees first
            for name in group:
                f = self.functions[name]
                self.bind_calls(f)
                self.trace('generated', f, f.code)
                Allocator(self, f).run()
                self.trace('allocated', f, f.code)
            writes = set()
            for name in group:
                f = self.functions[name]
                self.finish(f)
                self.trace('finished', f, f.code)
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
        self.stats = []
        self.trace('program', None, code)
        return schedule(code, self.optimize, self.stats)

    def report(self):
        """A text report: for each function its registers, frame, spills and
        saves; for each loop how full its bundles are, and why each closed."""
        out = []
        by_label = {}
        for k, (lab, members, reason) in enumerate(self.stats):
            if lab:
                by_label[lab] = k
        for name in self.entries + [n for n in self.functions if n not in self.entries]:
            f = self.functions[name]
            regs = set()
            for ins in f.code:
                for m in (ins.members or [ins]):
                    regs |= {r for r in m.src | (set() if m.call and m.kind == 'ctl' else m.dst) if 0 < r < 32}   # not a callee's
            what = 'entry' if name in self.entries else ('recursive' if f.recursive else 'function')
            out.append('%s (%s, line %d): %d registers, frame %d bytes, %d spilled, %d saved around calls%s'
                       % (name, what, f.node.line, len(regs), f.frame, f.spills, f.saves,
                          (', calls %d deep' % self.static_depth[name]) if name in self.static_depth and
                          self.static_depth[name] else ''))
            for first, end, line, depth, tag in f.loops:
                if first not in by_label or end not in by_label:
                    continue
                part = self.stats[by_label[first]:by_label[end]]
                n_ins = sum(1 for _, ms, _ in part for m in ms if m.text != '$null')
                n_mem = sum(1 for _, ms, _ in part for m in ms if m.kind in ('mem', 'store'))
                reasons = {}
                for _, ms, why in part:
                    if why:
                        reasons[why] = reasons.get(why, 0) + 1
                out.append('  %sloop at line %d%s: %d bundles, %d instructions (%.1f per bundle), %d loads/stores'
                           % ('  ' * (depth - 1), line, tag, len(part), n_ins, n_ins / max(1, len(part)), n_mem))
                if reasons:
                    out.append('  %s  bundles closed by: %s' % ('  ' * (depth - 1), ', '.join(
                        '%s (%d)' % (w, c) for w, c in sorted(reasons.items(), key=lambda x: -x[1]))))
        return '\n'.join(out) + '\n'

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
                ins.pairs = pairs
                out.append(ins)
                continue
            if ins.kind == 'group':
                members = []
                for m in ins.members:
                    if m.move and col(m.move[0]) == col(m.move[1]):
                        continue
                    m.text = sub(m.text)
                    m.dst, m.src = {col(r) for r in m.dst}, {col(r) for r in m.src}
                    members.append(m)
                if members:
                    ins.members = members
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
                    a.line, a.depth = ins.line, ins.depth
                    ins.text, ins.kind = '+ $r%d ($i64) $r%d $r31' % (rb, rb), 'alu'
                    ins.dst, ins.src = {rb}, {rb, SP}
                    out += [a, ins]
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
        self.budget = set(colors)
        saved = set()
        while True:
            live_out = liveness(f.code)
            if f.name not in c.entries:
                peak = max([len([r for r in lo if r >= VBASE]) for lo in live_out] + [0])
                self.budget = set(colors[:peak + 8])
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
        groups = {}
        for ins in self.f.code:
            if ins.group:
                for v in ins.group:
                    groups[v] = tuple(ins.group)
        # the members of register groups go on the stack last, so that they
        # are colored first, while consecutive registers are easy to find
        remaining = set(v for v in nodes if v not in groups)
        stack = []
        deg = {v: len(adj[v]) + len(forb[v] & cset) for v in nodes}
        while True:
            if not remaining:
                remaining = set(v for v in nodes if v in groups and v not in stack)
                if not remaining:
                    break
                stack += sorted(remaining)
                break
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
            if v in color:
                continue
            if v in groups:
                g = groups[v]
                best = None
                for k in colors:
                    ks = [k + i for i in range(len(g))]
                    if not all(c in cset for c in ks):
                        continue
                    if any(c in forb[m] or c in {color[n] for n in adj[m] if n in color} for m, c in zip(g, ks)):
                        continue
                    score = sum(1 for m, c in zip(g, ks)
                                for p in pref[m] if (p if p < VBASE else color.get(p)) == c)
                    if best is None or score > best[0]:
                        best = (score, ks)
                if best is None:
                    raise CompileError(self.f.node.line, 'no %d consecutive free registers for a wide transfer in %s'
                                       % (len(g), self.f.name))
                for m, c in zip(g, best[1]):
                    color[m] = c
                    spans[c].append((first.get(m, 0), last.get(m, 0)))
                continue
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

    def pick(self, avail, spans, at):
        """A register for a value first written at position `at`, spread out
        so that reusing a register adds as few dependences as possible for
        the scheduler: an unused one first, else the one whose last use came
        longest ago. An entry function may use all the registers. A called
        function stays within a budget (its peak pressure plus 8), since every
        register it writes is one its callers cannot keep values in."""
        budget = [k for k in avail if k in self.budget]
        cands = budget or avail
        unused = [k for k in cands if not spans[k]]
        if unused:
            return unused[0]

        def idle(k):
            before = [l for f, l in spans[k] if f <= at]
            return (at - max(before)) if before and max(before) < at else (-1 if before else 10 ** 9)
        return max(cands, key=lambda k: (idle(k), -k))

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
        x.region = ('s', int(re.search(r'\[\$r31 \+ (\d+)\]', text).group(1)), None)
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
    for m in ins.members or []:
        rename(m, v, t)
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


def latency(ins):
    """An instruction's latency in the timing model's default table
    (Ref docs/source/apara/timing_model.md), as the scheduler's estimate."""
    t = ins.text
    if ins.kind in ('mem', 'store'):
        return 3
    if ins.kind == 'div':
        return 10
    if t.startswith(('$set', '$slice', '$pack', '$cmov', '?', '$call', '$return', '$halt')):
        return 1
    if t.startswith('$dot'):
        return 2 if re.search(r'\(\$v[iuf](4|8|16)\)', t) else 3
    if t.startswith('$cast'):
        return 2
    if t.startswith('$vreduce'):
        return 2
    if '($f' in t:
        return 3
    if t.startswith(('|', '&', '^', '~')):
        return 1
    if '($i64)' in t or '($u64)' in t:
        return 2
    return 1


def may_alias(a, b):
    """Whether two memory accesses, with these regions, may touch the same bytes."""
    if (a and a[0] == 's') or (b and b[0] == 's'):
        return bool(a and b and a[0] == b[0] == 's' and a[1] == b[1])
    if a is None or b is None:
        return True
    if a[0] != b[0]:
        return False   # a global and a local array, since the stacks lie outside the globals
    if a[1] != b[1]:
        return False   # two different arrays
    if a[2] is not None and b[2] is not None:
        return a[2][0] < b[2][1] and b[2][0] < a[2][1]
    return True


class Node_:
    """A unit of scheduling: one instruction, or several that must share a
    bundle (a bundle of argument moves, or a __bundle group)."""

    def __init__(self, members, index):
        self.members, self.index = members, index
        self.src = set().union(*[m.src for m in members])
        self.dst = set().union(*[m.dst for m in members])
        self.mem = sum(m.kind in ('mem', 'store') for m in members)
        self.div = sum(m.kind == 'div' for m in members)
        self.n = len(members)
        self.lat = max(latency(m) for m in members)
        self.ctl = any(m.kind == 'ctl' for m in members)
        self.loads = [m for m in members if m.kind == 'mem']
        self.stores = [m for m in members if m.kind == 'store']
        if self.ctl and len(members) == 1 and \
                (members[0].text.startswith('$return') or re.match(r'\$call [A-Za-z_]', members[0].text)):
            # a call or return reads and writes no register itself: the
            # callee (or the caller) runs after the whole bundle
            self.src, self.dst = set(), set()


def waits_for(remaining, preds, where, b):
    """For the report: the node of bundle b whose result the next node needs."""
    for j in remaining:
        for i, strict in preds[j]:
            if i not in where:
                break
            if strict and where[i] >= b:
                return i
    return None


def schedule_block(nodes):
    """Places a basic block's nodes into bundles. Returns a list of bundles,
    each a list of nodes, and for each bundle why it closed."""
    n = len(nodes)
    preds = [[] for _ in range(n)]   # (i, strict): strict means a later bundle, else the same one or later
    for j in range(n):
        b = nodes[j]
        for i in range(j):
            a = nodes[i]
            strict = bool(b.src & a.dst) or bool(b.dst & a.dst)
            loose = bool(b.dst & a.src)
            if not strict and not loose:
                for x in a.stores:
                    for y in b.loads + b.stores:
                        if may_alias(x.region, y.region):
                            loose = True
                for x in a.loads:
                    for y in b.stores:
                        if may_alias(x.region, y.region):
                            loose = True
            if b.ctl and not strict:
                loose = True   # nothing moves past the block's last instruction, which so goes last
            if strict or loose:
                preds[j].append((i, strict))
    succs = [[] for _ in range(n)]
    for j in range(n):
        for i, strict in preds[j]:
            succs[i].append((j, strict))
    prio = [0] * n
    for i in range(n - 1, -1, -1):
        prio[i] = nodes[i].lat + max([prio[j] for j, _ in succs[i]] + [0])
    where = {}
    bundles, reasons = [], []
    remaining = list(range(n))
    # for each node: its predecessors not placed yet, the first bundle it may
    # go in, and the first in which every operand is ready without waiting
    missing = [len(p) for p in preds]
    earliest, no_wait = [0] * n, [0] * n
    free = {j for j in range(n) if not missing[j]}   # not placed, and no predecessor missing
    while remaining:
        b = len(bundles)
        cur, slots, mem, div, ctl = [], 0, 0, 0, 0
        reason = 'the end of the block'
        while True:
            ready = [(no_wait[j] > b, -prio[j], j) for j in free if earliest[j] <= b]
            placed = False
            for _, _, j in sorted(ready):
                x = nodes[j]
                if slots + x.n > 8:
                    reason = 'all 8 slots used'
                    continue
                if mem + x.mem > 4:
                    reason = 'the 4 memory slots used'
                    continue
                if div + x.div > 1:
                    reason = 'the divider used'
                    continue
                if ctl and x.ctl:
                    continue
                cur.append(j)
                where[j] = b
                slots, mem, div, ctl = slots + x.n, mem + x.mem, div + x.div, ctl + x.ctl
                remaining.remove(j)
                free.discard(j)
                for k, strict in succs[j]:
                    missing[k] -= 1
                    earliest[k] = max(earliest[k], b + strict)
                    if strict:
                        no_wait[k] = max(no_wait[k], b + x.lat)
                    if not missing[k]:
                        free.add(k)
                placed = True
                break
            if not placed:
                waiting = None if ready else waits_for(remaining, preds, where, b)
                if waiting is not None:
                    line = nodes[waiting].members[0].line
                    reason = 'an operand from line %d' % line if line else 'an operand'
                elif not ready and remaining:
                    reason = 'an operand'
                break
        if not cur:   # cannot happen: some node always has every predecessor placed
            raise CompileError(0, 'internal error: the scheduler made no progress')
        bundles.append(cur)
        reasons.append(reason if remaining else 'the end of the block')
    return [[nodes[j] for j in sorted(bdl)] for bdl in bundles], reasons


def schedule(code, optimize, stats=None):
    """Groups the instructions into bundles. Returns mcode text.

    -O0 gives one instruction per bundle. -O1 schedules each basic block
    (the instructions between labels, up to and including a control
    transfer) as a list scheduler. An instruction goes into the earliest
    bundle its dependences allow, the longest chains of latencies first.
    A read of a register written earlier, or a second write, must be in a
    later bundle. A write of a register read earlier may share its bundle,
    since every instruction in a bundle reads the registers as they were
    before it. Memory accesses that may touch the same bytes keep their
    order, sharing a bundle only in that order. stats, if given, collects
    for each bundle its instructions and why it closed.

    A bundle starts at a multiple of its size in IMEM, and the assembler
    fills a gap with $null bundles, which the pipeline fetches and runs
    like any other (Ref fill_gaps). So a bundle that would leave a gap
    before the next one is widened with $null slots instead."""
    records = []     # [label, members, reason, raw text or None]
    label = [None]

    def emit_bundle(members, reason=None):
        records.append([label[0], members, reason, None])
        if stats is not None:
            stats.append((label[0], members, reason))
        label[0] = None

    block = []

    def flush_block():
        if not block:
            return
        if optimize == 0:
            for node in block:
                if len(node.members) > 1:   # argument moves, a __bundle: one bundle
                    emit_bundle(node.members)
                else:
                    emit_bundle(node.members)
        else:
            bundles, reasons = schedule_block(block)
            for bdl, why in zip(bundles, reasons):
                emit_bundle([m for node in bdl for m in node.members], why)
        block.clear()

    for ins in code:
        if ins.kind == 'label':
            flush_block()
            if label[0] is not None:  # two labels in a row: an empty bundle for the first
                emit_bundle([Ins('$null')])
            label[0] = ins.text
            continue
        if ins.kind == 'asm':
            flush_block()
            text = ins.text.strip()
            if '||' not in text:
                text = '|| ' + text.rstrip(';').strip() + ' ;'
            records.append([label[0], [], None, text])
            label[0] = None
            continue
        if ins.kind == 'par':
            members = [Ins('+ $r%d ($i64) $r%d $r0' % pq, dst=[pq[0]], src=[pq[1]]) for pq in ins.pairs]
            for m in members:
                m.line = ins.line
            block.append(Node_(members, len(block)))
        elif ins.kind == 'group':
            block.append(Node_(ins.members, len(block)))
        else:
            block.append(Node_([ins], len(block)))
        if ins.kind == 'ctl':
            flush_block()
    flush_block()
    if label[0] is not None:
        emit_bundle([Ins('$null')])
    fill_gaps(records)
    out = ['// Generated by apcc.py (-O%d). Edit the C source, not this file.' % optimize, '']
    shown = None
    for lab, members, reason, raw in records:
        if raw is not None:
            if lab:
                out.append(lab + ':')
            out.append('    ' + raw)
            continue
        lines = sorted({m.line for m in members if m.line})
        if lines and lines != shown:
            out.append('    // line%s %s' % ('s' if len(lines) > 1 else '', ', '.join(str(l) for l in lines)))
            shown = lines
        head = (lab + ':\n') if lab else ''
        out.append(head + '    || ' + '  '.join(m.text for m in members) + ' ;')
    return '\n'.join(out) + '\n'


def bundle_size(members):
    """A bundle's size in IMEM words, as the assembler makes it: 8 if it
    holds a control transfer, a load or store, or a divide, else the
    smallest power of two that holds it."""
    if any(m.kind in ('ctl', 'mem', 'store', 'div') for m in members):
        return 8
    n = len(members)
    return 1 if n <= 1 else 2 if n <= 2 else 4 if n <= 4 else 8


def fill_gaps(records):
    """Widens bundles with $null slots, so that the next bundle needs no
    $null pad bundles before it (Ref mcode.place)."""
    sizes = []
    for lab, members, reason, raw in records:
        if raw is not None:
            try:
                bs = mcode.Parser(mcode.tokenize(raw)).program()
                sizes.append([b.capacity() for b in bs])
            except mcode.AsmError:
                sizes.append(None)
        else:
            sizes.append([bundle_size(members)])
    address = 0
    for i, rec in enumerate(records):
        if sizes[i] is None:
            address = None
        if address is None:
            continue
        if rec[3] is not None:   # inline mcode: placed as written
            for sz in sizes[i]:
                address += (sz - address % sz) % sz + sz
            continue
        s = sizes[i][0]
        address += (s - address % s) % s
        nxt = next((sz[0] for sz in sizes[i + 1:] if sz), None) if i + 1 < len(records) else None
        if nxt is not None and sizes[i + 1] is not None:
            nxt = sizes[i + 1][0]
            while (nxt - (address + s) % nxt) % nxt and s < 8 and address % (2 * s) == 0 and \
                    2 * s - s <= (nxt - (address + s) % nxt) % nxt:
                s *= 2
        rec[1] = rec[1] + [Ins('$null') for _ in range(s - max(len(rec[1]), 1) if s > 1 else 0)] \
            if s > bundle_size(rec[1]) else rec[1]
        address += s


def split_constant(e):
    """(x, c) for an index of the form x + c, x - c or c + x (c an integer
    constant), else (e, 0)."""
    if e.kind == 'binary' and e.op in ('+', '-'):
        c = const_eval(e.right)
        if isinstance(c, int):
            x, c2 = split_constant(e.left)
            return x, c2 + (c if e.op == '+' else -c)
        c = const_eval(e.left)
        if isinstance(c, int) and e.op == '+':
            x, c2 = split_constant(e.right)
            return x, c2 + c
    return e, 0


def clone(node, subst=None):
    """A deep copy of a syntax tree, with each use of a variable named in
    subst replaced by a copy of its expression."""
    if isinstance(node, list):
        return [clone(x, subst) for x in node]
    if not isinstance(node, Node):
        return node
    if subst and node.kind == 'var' and node.name in subst:
        return clone(subst[node.name])
    n = Node(node.kind, node.line)
    for k, v in node.__dict__.items():
        if k not in ('kind', 'line'):
            setattr(n, k, clone(v, subst))
    return n


def walk(node):
    if isinstance(node, list):
        for x in node:
            yield from walk(x)
    elif isinstance(node, Node):
        yield node
        for k, v in node.__dict__.items():
            yield from walk(v)


def unroll_loop(s, is_local, functions):
    """__unroll(n) for (init; i op b; i += c) body, as a block: the loop
    with n copies of the body, copy k seeing i + k*c, stepping by n*c, and
    a loop for the remaining iterations (left out when the trip count is
    known to be a multiple of n)."""
    n, line = s.unroll, s.line
    if not 2 <= n <= 64:
        raise CompileError(line, '__unroll(%d): unroll by 2 to 64' % n)

    def refuse(why):
        raise CompileError(line, '__unroll: %s' % why)
    # the loop variable and its step
    st = s.step
    if st is None:
        refuse('the loop needs a step (i++, i--, i += c, i -= c)')
    if st.kind == 'incdec' and st.target.kind == 'var':
        var, step = st.target.name, 1 if st.op == '++' else -1
    elif st.kind == 'assign' and st.op in ('+=', '-=') and st.target.kind == 'var' and \
            isinstance(const_eval(st.value), int) and const_eval(st.value) != 0:
        var, step = st.target.name, const_eval(st.value) * (1 if st.op == '+=' else -1)
    else:
        refuse('the step must be i++, i--, i += c or i -= c, with c a constant')
    c = s.cond
    if c is None or c.kind != 'binary' or c.op not in ('<', '<=', '>', '>=') or \
            c.left.kind != 'var' or c.left.name != var:
        refuse('the condition must compare the loop variable %s with <, <=, > or >=, as %s < limit' % (var, var))
    if any(x.kind == 'var' and x.name == var for x in walk(c.right)):
        refuse('the limit must not depend on %s' % var)
    if (c.op in ('<', '<=')) != (step > 0):
        refuse('the step goes the wrong way for the condition')
    body = s.body
    for x in walk(body):
        if x.kind in ('assign', 'incdec') and x.target.kind == 'var' and x.target.name == var:
            refuse('the body must not change %s' % var)
        if x.kind == 'return':
            refuse('the body must not return')
        if x.kind == 'local' and x.name == var:
            refuse('the body must not declare another %s' % var)
    for x in walk_shallow_loops(body):
        if x.kind in ('break', 'continue'):
            refuse('the body must not break or continue this loop')
    # The copies share one test of the condition, so nothing they do may
    # change it, and each must see its own value of the loop variable.
    if not (is_local(var) or (s.init is not None and s.init.kind != 'expr' and
                              any(x.kind == 'local' and x.name == var for x in walk(s.init)))):
        refuse('the loop variable %s must be a local variable' % var)
    body_nodes = list(walk(body))
    limit_names = {x.name for x in walk(c.right) if x.kind in ('var', 'index')}
    if any(x.kind in ('assign', 'incdec', 'call') for x in walk(c.right)):
        refuse('the limit must have no side effects or calls')
    memory = any(x.kind in ('var', 'index') and not is_local(x.name) or x.kind == 'index' for x in walk(c.right))
    for x in body_nodes:
        if x.kind in ('assign', 'incdec') and getattr(x.target, 'name', None) in limit_names:
            refuse('the body must not change %s, which the limit reads' % x.target.name)
        if x.kind == 'asm' and re.search(r'%%(%s)\b' % '|'.join(map(re.escape, limit_names | {var})), x.text):
            refuse('inline mcode in the body cannot name %s or a variable of the limit' % var)
        if x.kind == 'call' and x.name in ('__ld128', '__ld256', '__ld64_inc', '__st64_inc') and \
                any(a.kind == 'var' and a.name in limit_names for a in x.args):
            refuse('the body must not change a variable that the limit reads')
        if memory and x.kind == 'call' and (x.name in functions or x.name.startswith('__st')):
            refuse('the limit is in memory, which the body may change (copy it to a local variable first)')
    # the main loop
    num = lambda v: Node('num', line, value=('int', abs(v), False)) if v >= 0 else \
        Node('unary', line, op='-', e=Node('num', line, value=('int', -v, False)))
    shifted = lambda k: Node('binary', line, op='+', left=Node('var', line, name=var), right=num(k * step))
    copies = [Node('block', line, stmts=[clone(body, {var: shifted(k)} if k else None)]) for k in range(n)]
    main_cond = Node('binary', line, op=c.op, left=shifted(n - 1), right=clone(c.right))
    main_step = Node('assign', line, op='+=', target=Node('var', line, name=var), value=num(n * step))
    main = Node('for', line, init=None, cond=main_cond, step=main_step,
                body=Node('block', line, stmts=copies), test_first=True, unrolled=n)
    out = [s.init] if s.init is not None else []
    out.append(main)
    # the remainder, unless the trip count is a known multiple of n
    trip = None
    first = None
    if s.init is not None:
        inits = [x for x in walk(s.init) if (x.kind == 'local' and x.name == var) or
                 (x.kind == 'assign' and x.target.kind == 'var' and x.target.name == var)]
        if len(inits) == 1:
            first = const_eval(inits[0].init if inits[0].kind == 'local' else inits[0].value)
            if isinstance(first, int) and not 0 <= first <= 127:   # may change when stored in the variable's type
                first = convert_constant(first, inits[0].ctype) if inits[0].kind == 'local' else None
    limit = const_eval(c.right)
    if isinstance(first, int) and isinstance(limit, int):
        span = {'<': limit - first, '<=': limit - first + 1, '>': first - limit, '>=': first - limit + 1}[c.op]
        trip = max(0, -(-span // abs(step)))
    if trip == n:
        # exactly n iterations: the copies alone, no loop
        out = ([s.init] if s.init is not None else []) + copies + \
            [Node('expr', line, expr=Node('assign', line, op='+=', target=Node('var', line, name=var),
                                          value=num(n * step)))]
        return Node('block', line, stmts=out)
    if trip is None or trip % n:
        out.append(Node('for', line, init=None, cond=clone(c), step=clone(st), body=clone(body), test_first=True,
                        remainder=True))
    return Node('block', line, stmts=out)


def walk_shallow_loops(node):
    """The nodes of a loop body, not looking into loops nested in it."""
    if isinstance(node, list):
        for x in node:
            yield from walk_shallow_loops(x)
    elif isinstance(node, Node):
        yield node
        if node.kind == 'for':
            return
        for k, v in node.__dict__.items():
            yield from walk_shallow_loops(v)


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


def compile_source(text, filename='<source>', optimize=1, dmem_base=0, stack_size=2048, stack_threads=4,
                   trace=None):
    """Compiles C text. Returns a Result: mcode text, data-file lines
    (DMEM offsets), {global name: DMEM byte offset}, the entry functions,
    and the stacks: uses_stack, and stack_tops[t], thread t's initial
    $r31 (an address, including dmem_base). dmem_base: the address the
    engine's program uses for DMEM byte 0 (0 for the standalone engine; the
    DMEM window's address in a system, where only that window is local).
    trace, if given, is called as trace(stage, function, code) with the
    instructions after each stage, for the compiler's own tests (Ref
    tests/checkers/): 'generated', 'allocated' and 'finished' for each
    function, and 'program' for the whole program just before scheduling.
    'start' comes first, and again if the program is compiled a second
    time, with a stack.
    Raises CompileError (with the file name in its message)."""
    try:
        if stack_size % 32 or stack_size <= 0:
            raise CompileError(0, 'the stack size must be a positive multiple of 32 bytes')
        globals_, functions = Parser(tokenize(text)).program()
        try:
            c = Compiler(globals_, functions, optimize, dmem_base, False, stack_size, stack_threads, trace)
            code = c.compile()
        except NeedStack:
            c = Compiler(globals_, functions, optimize, dmem_base, True, stack_size, stack_threads, trace)
            code = c.compile()
        try:
            bundles, labels, _ = mcode.assemble(code)
        except mcode.AsmError as e:
            if 'too far' in e.message:
                raise CompileError(0, 'the program is too large: a loop or an if spans more IMEM than a branch '
                                      'can cross (%s)' % e.message)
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
    r.report = c.report()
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
    ap.add_argument('--report', action='store_true',
                    help='print, for each function and loop, how its registers and bundles were used')
    a = ap.parse_args()
    with open(a.source) as f:
        text = f.read()
    try:
        r = compile_source(text, a.source, a.optimize, a.dmem_base, a.stack, a.stack_threads)
    except CompileError as e:
        sys.exit('%s: error: %s' % (os.path.basename(sys.argv[0]), e.args[0]))
    if a.report:
        sys.stdout.write(r.report)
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
