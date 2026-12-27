# Writing C for the Engine

This page teaches, step by step, how to write programs for the APARA
engine in C, with the compiler `compiler/apara/c_compiler/apcc.py`.
It starts with the engine on its own, where a program's results can be
read straight from DMEM, and ends with a kernel that a SPARC program
offloads to the engine's four threads. Each lesson adds one idea. [The C
Compiler](compiler.md) is the reference for everything shown here.

Every program on this page is in
`$SPARC_HOME/docs/source/examples/apara_c/`, with a `.vprj` file that
checks its results. The page shows each one in full.

*This page needs the APARA models built (see [Writing and Running
Programs](running.md)). Part 2 also needs the cross-toolchain (step 4 of
[Installation](../installation.md)), and the `sparc_apara` models.*

---

## Part 1. The engine on its own

### Lesson 1. A first kernel

A kernel is a C function that the engine runs. This one adds up 16
`int32_t` values and finds the largest:

```c
--8<-- "docs/source/examples/apara_c/engine/vsum.c"
```

- **Global variables live in DMEM**, the engine's data memory. `v` has
  an initializer, so its values are in DMEM when the program starts.
  `sum` and `largest` are where the program leaves its results, since an
  engine program has nowhere to print to.
- **Local variables live in registers.** `s`, `m` and `i` never touch
  memory.
- **`main` is where the thread starts**, and returning from it stops the
  thread.

The following commands compile the program to mcode, assemble it, and
run it on the C++ model of the engine, in a working folder:

```sh
mkdir -p ~/apara_c && cd ~/apara_c
cp $SPARC_HOME/docs/source/examples/apara_c/engine/* .
python3 $SPARC_HOME/compiler/apara/c_compiler/apcc.py vsum.c          # writes vsum.mcode and vsum.data
python3 $SPARC_HOME/compiler/apara/apara_as.py vsum.mcode  # writes vsum.obj
$SPARC_HOME/model/system_models/apara/cpp_model/executable/apara_sim_cpp \
        -i vsum.obj -d vsum.data --dump-results -
```

```text
ran 151 bundles
! thread 0 halted, ERROR 0x2000000
...
0 mem 0x8 0xfffffffffffffb6e
0 mem 0x9 0x1d6
```

The thread stopped normally (ERROR bit 25, `$halt`). The top of
`vsum.mcode` tells where each global is:

```mcode
// DMEM layout (byte offsets):
//   v                0x0000  int32_t[16]
//   sum              0x0040  int64_t
//   largest          0x0048  int64_t
```

`sum` is at byte 0x40, which is DMEM dword 0x8, and holds -1170.
`largest` is dword 0x9, and holds 470.

Reading dwords by hand gets tedious. A `.vprj` file names the program
and its expected results, and the engine's test runner checks them:

```text
--8<-- "docs/source/examples/apara_c/engine/vsum.vprj"
```

```sh
python3 $SPARC_HOME/validation/apara/run_tests.py vsum.vprj
python3 $SPARC_HOME/validation/apara/run_tests.py vsum.vprj --sitar    # on the timing model
```

```text
PASS  .../vsum.vprj (383 cycles)
```

The runner compiles the C file itself. On the timing model it also
reports the program's cycles. `m[sum]` is the dword at `sum`'s address,
and `error = 0x2000000` says that the thread must have stopped with
`$halt`.

### Lesson 2. Packed vectors

The engine's registers are 64 bits wide, and its vector instructions
work on the small elements packed in them. One `$dot` on `int8_t`
elements multiplies 8 pairs and adds the 8 products. This program
computes the same dot product two ways:

```c
--8<-- "docs/source/examples/apara_c/engine/dot.c"
```

`__ld64(&a[i])` loads 8 elements of `a` as one 64-bit value, and
`__dot_acc("vi8", s, x, y)` adds the dot product of `x` and `y`, taken as
8 `int8_t` elements each, to `s`. Each function is marked `__entry`, so
a thread can start at either. `THREADS` in the `.vprj` picks one:

```sh
python3 $SPARC_HOME/validation/apara/run_tests.py dot_scalar.vprj dot_vector.vprj --sitar
```

```text
PASS  .../dot_scalar.vprj (1058 cycles)
PASS  .../dot_vector.vprj (135 cycles)
```

The vector version is nearly eight times faster. The body of its loop is two
bundles. The first loads 8 elements of each vector, and the second does
the 8 multiplications and additions.

```mcode
L4_loop:
    || $ld ($i64) $r3 [$r5 + 0]  $ld ($i64) $r2 [$r5 + 64] ;
    || $dot $accumulate $r6 ($vi8) $r3 $r2 ;
```

The two loads share a bundle because neither depends on the other. Both
use `i` (in `$r5`) directly, with each array's address in the
instruction's offset (`b` is at DMEM byte 64).

### Lesson 3. Functions

A layer of a neural network computes y = relu(W x + b). Here each row's
dot product is a function, and so is the ReLU:

```c
--8<-- "docs/source/examples/apara_c/engine/dense.c"
```

The compiler gives each function its registers before its callers', so
that a caller can keep its own values in registers the callee never
writes. A call then costs only the moves of its arguments, the `$call`
and the `$return`. Here are the two small functions, from `dense.mcode`:

```mcode
dot_row:
    || << $r7 ($i64) $r8 4  $ld ($i64) $r5 [$r0 + 64]  $ld ($i64) $r1 [$r0 + 72] ;
    || $ld ($i64) $r6 [$r7 + 0]  $ld ($i64) $r2 [$r7 + 8] ;
    || $dot $r4 ($vi8) $r6 $r5 ;
    || + $r3 ($i64) $r4 $r0 ;
    || $dot $accumulate $r3 ($vi8) $r2 $r1  $return ;
relu:
    || - $r2 ($i64) $r1 0  $null  $null  $null  $null  $null  $null  $null ;
    || ? ($i64) $r2 <= $goto L1_else ;
    || ? ($i64) $r0 == $goto L2_end ;
L1_else:
    || + $r1 ($i64) $r0 0  $null  $null  $null  $null  $null  $null  $null ;
L2_end:
    || $return ;
```

`dot_row` takes `j` in `$r8` and leaves its result in `$r3`. `relu`
takes its argument and leaves its result in `$r1`, so for a positive
argument it has nothing to move. Each function's allocation chose these
registers, and its callers move their arguments there. `W[j][0]` and
`W[j][8]` are `j` shifted left by 4 (a row is 16 bytes), with the column
folded into each load's offset, and `x`'s loads need no register at all.
The `$null` slots widen a bundle, so that the next one starts where IMEM
alignment wants it, with no empty bundles in between.

```sh
python3 $SPARC_HOME/validation/apara/run_tests.py dense.vprj --sitar
```

### Lesson 4. Recursion, local arrays, and the stack

A function may call itself, and a function may have local arrays:

```c
--8<-- "docs/source/examples/apara_c/engine/tree.c"
```

`sum` adds its range by halving it, and `top4` keeps the four largest
values in the local array `keep`. Both need memory beyond the registers.
Each call of `sum` must keep `lo` and `h` while its first recursive call
runs, and `keep` is an array. So the compiler gives this program a
**stack**: `$r31` points into a region at the top of DMEM, and each call
that needs one gets a *frame* there, which it frees when it returns. The
top of `tree.mcode` says where the stacks are:

```mcode
// Stacks: 4 threads of 2048 bytes, from 0xffff down. Thread t starts with $r31 = 0x10000 - t * 0x800.
```

The test runner sets each thread's `$r31` itself. A thread started by
hand, without a registers file, starts with `$r31 = 0`, and then takes
thread 0's stack.

A program that needs no stack gets none. The programs of lessons 1 to 3
have no frames, and use all 31 registers.

**The limit of 64 nested calls.** Every `$call` pushes its return
address onto the thread's return-address stack, which has 64 entries,
and `$return` pops it. The engine has no way to move return addresses to
memory, so a thread can nest at most 64 calls. `sum(0, 32)` nests 6
deep, far within that. `too_deep` calls `depth(100)`, which would nest
101 calls:

```sh
python3 $SPARC_HOME/compiler/apara/c_compiler/apcc.py tree.c && python3 $SPARC_HOME/compiler/apara/apara_as.py tree.mcode
$SPARC_HOME/model/system_models/apara/cpp_model/executable/apara_sim_cpp -p 0x28 \
        -i tree.obj -d tree.data --dump-results -
```

```text
! thread 0 halted, ERROR 0x4000000
...
0 mem 0x15 0x25
```

(`-p 0x28` starts the thread at `too_deep`, whose IMEM address
`apara_as.py --listing` shows.) The thread stopped with ERROR bit 26,
the return-address stack error. `reached` (dword 0x15) shows that
`depth(37)` was the last call to run. The 65th call, `depth(36)`, found
the stack full. The failure is never silent. In a system, the SPARC sees
the same ERROR bits when the thread stops. Without recursion, the
compiler knows the deepest chain of calls, and refuses a program whose
chain is deeper than 64.

```sh
python3 $SPARC_HOME/validation/apara/run_tests.py tree.vprj tree_too_deep.vprj
```

### Lesson 5. Threads

The engine has four threads, which share IMEM and DMEM but each have
their own registers and return-address stack. Several threads may run
the same entry function, each with its own arguments. Here the layer of
lesson 3 has 8 rows, and each of four threads computes two:

```c
--8<-- "docs/source/examples/apara_c/engine/rows.c"
```

An entry function's parameters arrive in `$r1`, `$r2`, ..., set before
the thread starts. The `.vprj` starts four threads at `rows`, and gives
each its `t`:

```text
--8<-- "docs/source/examples/apara_c/engine/rows.vprj"
```

The local array `out` needs a stack, and each thread has its own stack
region, so the four threads' copies of `out` never meet. The threads
share `y`, but each writes only its own two rows. The engine has no
atomic operations, so two threads must never update the same data (see
[Threads sharing data](system_programming.md#threads-sharing-data)).

```sh
python3 $SPARC_HOME/validation/apara/run_tests.py rows.vprj --sitar
```

### Lesson 6. Telling the compiler what runs in parallel

Lessons 1 to 5 left the bundles to the compiler. It fills them well
within a stretch of straight-line code, but some things it cannot know.
It cannot tell whether the iterations of a loop are independent, whether
splitting a sum into several is acceptable, or which arrays a kernel reads
together. For tuned kernels, such as the inner loops of a neural network,
the compiler's directives say these things.

This program computes the layer y = W x three ways:

```c
--8<-- "docs/source/examples/apara_c/engine/layer_tuned.c"
```

`tuned` uses four directives:

- **`__bank`** puts `W` in DMEM bank 0 and `x` in bank 1. Each bank has
  its own port, so a load from each can proceed together.
- **`__ld256`** loads 32 bytes, 32 `int8_t` elements, into four
  registers in one instruction.
- **`__bundle`** puts the four `__dot_acc` in one bundle: 32
  multiplications and additions in one step. They are independent,
  because each has its own accumulator. The compiler checks that, and
  refuses a bundle whose statements depend on each other.
- **`__unroll(2)`** copies the body of the `k` loop twice. With exactly 2
  iterations, the loop disappears.

```sh
python3 $SPARC_HOME/validation/apara/run_tests.py layer_simple.vprj layer_vector.vprj layer_tuned.vprj --sitar
```

```text
PASS  .../layer_simple.vprj (23197 cycles)
PASS  .../layer_vector.vprj (3085 cycles)
PASS  .../layer_tuned.vprj (577 cycles)
```

All three give the same results. `--report` shows where each version's
time goes:

```sh
python3 $SPARC_HOME/compiler/apara/c_compiler/apcc.py --report layer_tuned.c
```

```text
simple (entry, line 9): 14 registers, frame 0 bytes, 0 spilled, 0 saved around calls
  loop at line 11: 16 bundles, 18 instructions (1.1 per bundle), 3 loads/stores
    bundles closed by: the end of the block (5), an operand from line 13 (4), an operand from line 14 (4), an operand from line 11 (2), an operand from line 15 (1)
    loop at line 13: 8 bundles, 9 instructions (1.1 per bundle), 2 loads/stores
      bundles closed by: an operand from line 14 (4), the end of the block (2), an operand from line 13 (2)
vector (entry, line 19): 14 registers, frame 0 bytes, 0 spilled, 0 saved around calls
  loop at line 21: 15 bundles, 17 instructions (1.1 per bundle), 3 loads/stores
    bundles closed by: the end of the block (5), an operand from line 23 (4), an operand from line 24 (3), an operand from line 21 (2), an operand from line 25 (1)
    loop at line 23: 7 bundles, 8 instructions (1.1 per bundle), 2 loads/stores
      bundles closed by: an operand from line 24 (3), the end of the block (2), an operand from line 23 (2)
tuned (entry, line 29): 26 registers, frame 0 bytes, 0 spilled, 0 saved around calls
  loop at line 31: 11 bundles, 30 instructions (2.7 per bundle), 5 loads/stores
    bundles closed by: an operand from line 36 (2), an operand from line 39 (2), an operand from line 45 (2), the end of the block (2), an operand from line 31 (2), an operand from line 34 (1)
```

`simple` and `vector` hold about one instruction per bundle, and their
bundles mostly close because the next instruction waits for an operand.
Their single accumulator makes each step wait for the one before. `tuned`
holds 2.7 instructions per bundle, and is 40 times faster than
`simple` and more than 5 times faster than `vector`.

One rule needs care. In C, the statements of a `__bundle` run one after
another, but in the hardware every instruction of a bundle reads the
registers as they were before it. The compiler accepts a bundle only
where the two agree, so a program computes the same on the engine as on
the host. [Controlling what runs in parallel](compiler.md#controlling-what-runs-in-parallel)
explains this with examples, and lists every directive and its rules.

---

## Part 2. The engine in a system

In the `sparc_apara` configuration, a SPARC core runs the program, and
offloads kernels to the engine. The SPARC loads the engine's program
into IMEM, puts the input data into DMEM, starts the threads, waits for
them, and reads the results back. [Programming the
System](system_programming.md) explains each step. This part shows the
C kernel's side of it.

### Lesson 7. Offloading a layer to four threads

The engine's program, `layer_kernel.c`, is lesson 5's kernel at a
larger size, with a bias. Its inputs no longer have initializers,
because the SPARC sends them.

```c
--8<-- "docs/source/examples/apara_c/system/layer_kernel.c"
```

`apara_obj_to_c.py` compiles it for the system, where DMEM is a window
at address `0x01000000`, and writes a C header for the SPARC program.
The header holds the program's IMEM words, each function's address,
each global's DMEM offset, and, since this kernel uses a stack, where
each thread's stack starts:

```c
#define LAYER_KERNEL_PROGRAM_WORDS 272
#define LAYER_KERNEL_ROWS 0x0
...
#define LAYER_KERNEL_DMEM_Y 0x260
...
#define LAYER_KERNEL_USES_STACK 1
#define LAYER_KERNEL_STACK_THREADS 4
#define LAYER_KERNEL_STACK_TOP(t) (0x01010000u - (uint32_t) (t) * 0x800u)
```

The SPARC program, `layer.c`, uses these names:

```c
--8<-- "docs/source/examples/apara_c/system/layer.c"
```

`apara_start_c_thread(t, pc, stack_top)` writes the thread's `$r31`,
then starts it. A kernel without a stack can be started with
`apara_start_thread(t, pc)` alone. The SPARC checks the results with
32-bit arithmetic, since the SPARC has no 64-bit multiply. Each result
is an `int64_t` in DMEM, and its low word, at offset 4, holds the value.

The following commands write the header, compile the SPARC program, and
run it on the C++ model of `sparc_apara`:

```sh
mkdir -p ~/apara_c/system && cd ~/apara_c/system
cp $SPARC_HOME/docs/source/examples/apara_c/system/* .
python3 $SPARC_HOME/compiler/apara/apara_obj_to_c.py layer_kernel.c    # writes layer_kernel.c.h
$SPARC_HOME/compiler/compile_c.sh layer.c                               # writes layer.hex
$SPARC_HOME/model/system_models/sparc_apara/cpp_model/executable/sparc_sim_cpp_sparc_apara layer.hex
```

```text
...
o0 0x1
...
Simulation halted after 90130 cycles.
```

`%o0` is 1: all 16 outputs were right. `layer.vprj` makes it a test,
which `validation/build_hex.py` builds (writing the header first) and
`validation/run_tests.py --config sparc_apara` runs, as in [Make it a
test](system_programming.md#8-make-it-a-test).

---

## What next

- [The C Compiler](compiler.md) lists the whole language, the
  intrinsics, how registers, calls and the stack work, and the options.
- `validation/apara/c_programs/` and `validation/apara/c_stack/` hold
  more programs, with expected results: matrix products, a convolution,
  sorting, tiles of accumulators, and recursion.
- `validation/sparc_apara/` holds SPARC programs that offload kernels,
  among them a four-thread dot product (`linalg/dot_threads`) and a
  recursive kernel on four stacks (`threads/c_stacks`).
