# Threads and Preemption

A core of the multicore system can run several threads of its own, and switch between them. The
header
[`multicore_threads.h`](https://github.com/sitar-sim/SparcV8_core/blob/main/compiler/sparc_common_routines/multicore_threads.h)
provides the switch itself, a round-robin scheduler on each core, an MMU context for each thread,
and preemption by the Timer. A thread stays on the core that created it. Each core schedules its own
threads, and the cores run side by side as before.

The library is for bare-metal programs that start from `crt0_multicore.s`, as on the [Programming
the Multicore System](programming.md#the-startup-file) page. It is not meant to be used together
with [OpenMP](openmp.md), whose runtime has a thread of its own on each core.

---

## A first program

[`threads_sum.c`](https://github.com/sitar-sim/SparcV8_core/blob/main/validation/multicore/examples/threads_sum/threads_sum.c)
sums the numbers 1 to 4800 with three threads on each core. Each thread sums a range of its own,
and none of them ever yields. Core 0 starts preemption, so the threads of each core take turns at
every tick of the Timer.

```c
#include "multicore_common.h"
#include "multicore_threads.h"

#define THREADS       3
#define TICK          20000
#define STACK_BYTES   8192

static thread_t workers[NUM_CORES][THREADS];
static volatile uint32_t thread_sum[NUM_CORES][THREADS];

static void add_up(void* argument)
{
	uint32_t g = (uint32_t) argument, i, sum = 0;
	for (i = range_start(g); i < range_start(g + 1); i++)
		sum += i;
	thread_sum[this_core_id()][g % THREADS] = sum;
}

int main(void)
{
	uint32_t id = this_core_id(), k, sum = 0;

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&workers[id][k], thread_stack_of_this_core(k, STACK_BYTES), STACK_BYTES, add_up,
		              (void*) (id * THREADS + k));
	barrier_wait(&ready, NUM_CORES);
	if (id == 0)
		threads_start_preemption(TICK);

	for (k = 0; k < THREADS; k++)
	{
		thread_join(&workers[id][k]);
		sum += thread_sum[id][k];
	}
	...
}
```

The program shows the parts of the library a program uses most.

- **The main thread.** `threads_start_on_this_core()` makes the code that calls it the core's main
  thread. Every core that runs threads calls it once, first.
- **Creating a thread.** `thread_create()` takes a `thread_t` for the thread's state, a stack, the
  function the thread runs, and its argument. The thread starts at the core's next switch, and ends
  when its function returns.
- **Stacks.** `thread_stack_of_this_core(k, bytes)` hands out stack `k` from the core's own 1 MB
  stack region, below the 64 KB the main thread keeps for itself. An array in `.bss` works as well,
  but core 0 clears `.bss` a byte at a time at startup, which takes a long time for large stacks.
- **Joining.** `thread_join()` waits until a thread has ended, and lets the core's other threads
  run meanwhile. The thread may be on any core.
- **Preemption.** `threads_start_preemption(TICK)` starts the ticks, on one core, which then owns
  the Timer. Without it, threads switch only when they call `thread_yield()`, `thread_join()`, or
  `thread_mutex_lock()` on a lock that is held.

---

## The routines

| Routine | What it does |
|---|---|
| `threads_start_on_this_core()` | Makes the caller the core's main thread, and starts this core's IPIs, which bring the ticks. |
| `thread_create(t, stack, bytes, function, argument)` | Creates a thread on this core, in the MMU context the core is in now. |
| `thread_create_in_mmu_context(..., context)` | The same, in the given MMU context. |
| `thread_yield()` | Lets the next ready thread on this core run, if there is one. |
| `thread_exit()` | Ends the calling thread. Returning from its function does the same. |
| `thread_join(t)`, `thread_done(t)` | Waits until `t` has ended, or tells whether it has. `t` may be on any core. |
| `thread_self()` | The calling thread's `thread_t`. |
| `thread_mutex_lock(lock)`, `thread_mutex_unlock(lock)` | A lock byte, as with `acquire_mutex_using_ldstub()`, that yields while it waits. |
| `threads_start_preemption(tick)`, `threads_stop_preemption()` | Starts and stops the ticks. The tick is in Timer counts. |
| `thread_stack_of_this_core(k, bytes)` | Stack `k` of the given size, in this core's stack region. |
| `thread_context_make()`, `thread_context_switch()` | The context switch alone, without the scheduler. |

The scheduler keeps a queue of ready threads for each core, and runs them in the order they became
ready. Only the core itself touches its queue, so the scheduler needs no lock. It holds the core's
interrupts off instead, while it changes the queue or switches.

---

## How a switch works

A SPARC core keeps a thread's state mostly in its register windows. `thread_context_switch()`
writes all of them to the thread's stack, then loads the next thread's stack pointer, and returns
into that thread.

1. It saves into a window of its own, and raises the processor interrupt level (PIL) to 15, so that
   no interrupt comes during the switch. Traps stay on, since the window traps do the next step.
2. Six more `SAVE` instructions make the core spill every older window to its own stack, the
   caller's last, through the usual window overflow handler of `crt0_multicore.s`. After them, the
   window above its own is the invalid one.
3. It stores the caller's stack pointer, return address and PSR in the thread's context.
4. Every window is now on its stack, so any window can be the current one. It moves to the window
   the next thread left, its saved window pointer (CWP), and marks the window above it invalid.
5. It loads the next thread's stack pointer and return address, and writes its PIL and FPU enable
   into the PSR.
6. It returns. The `RESTORE` finds the window above invalid, and the window underflow handler loads
   the next thread's window from its stack.

Only three words of a context are stored: the stack pointer, the return address and the PSR. A
switch is a call, so under the SPARC calling convention the registers that do not survive a call,
the FPU's among them, need no saving. A new thread's context points at a small start routine, with
the thread's function and argument in the window its stack holds, so its first switch starts it.

---

## Preemption

One core owns the Timer, the one that called `threads_start_preemption()`. At every tick, that
core's Timer handler asks for a switch on its own core and sends a tick IPI to every other core that
has started threads. It starts the Timer again only at the end of the handler, so the threads always
get at least the tick's length to run, however long the handler takes. It never waits to send. A
core that has not yet taken its last IPI misses that tick.

The switch itself happens at the end of the interrupt. After the C handler returns, the interrupt
entry of `crt0_multicore.s` calls a hook, the word `thread_preempt_hook`, which the library sets.
The hook switches to the next ready thread, as `thread_yield()` would. The interrupted thread then
waits inside its own interrupt, with every register in its trap window or on its stack. When it is
resumed, the hook returns, and the interrupt entry returns to the instruction where the tick
stopped it.

- **The FPU.** A tick can stop a thread in the middle of floating-point code, so the hook saves
  `%f0-%f31` and `%fsr`, on the thread's stack, when the thread had the FPU on.
- **The window pointer.** A thread resumes in the register window it left (step 4 above), so it
  returns from its interrupt in the window it trapped in. This matters to any code that reads the
  PSR, changes a field and writes it back, as `interrupts_off()` does. A tick can stop it between
  the read and the write, and if the thread then resumed in another window, the write would put
  back a stale window pointer. An earlier version of the switch kept the core's current window
  instead, and the soak program `threads_mix` found the race after a few hundred rounds (see
  [Multicore Validation Suite](validation.md#threads)).
- **Programs without threads.** The hook is in `.bss`, so it stays 0 unless the library sets it,
  and the interrupt entry then runs as it did before.

The tick has to be well above what a tick and a switch cost, which at `-O0` is a few thousand
cycles, and many more with the caches off on the sitar_model, where every instruction fetch crosses
the shared bus. The tests use 20000 Timer counts. A much shorter tick leaves a core switching most
of the time, and its threads hardly run.

The cores that take their ticks by IPI are the first to suffer. The core that owns the Timer starts
it again only at the end of its handler, so its own threads always get a whole tick. The others get
a tick IPI every period, however long they spent taking the last one. When taking a tick and
switching costs a core about a tick's length, its threads stop making progress. A thread there that
holds a lock others wait for then holds it almost for ever, and the program looks hung. The soak
program `threads_mix`, with four busy cores and the caches off on the sitar_model, did this at 20000
counts, and finishes at 40000, which it now uses.

---

## MMU contexts

A thread created with `thread_create_in_mmu_context()` runs in its own MMU context. At each switch
the scheduler writes the next thread's context into the core's context register, if it differs.
A thread may also change its own context with `mmu_set_context()`, and keeps it across its switches.
The caches and TLBs tag their entries with the context, so a switch needs no flush.

The switch runs partly in the old thread's context and partly in the new one's. Code, the library's
data and every thread's stack must therefore be mapped the same in every context the threads use.
The test `threads/mmu_context_per_thread` maps one page differently in each context and everything
else the same.

---

## Limits

- **Threads stay on their core.** A thread runs only on the core that created it.
- **Without preemption.** A core's threads run only while the code on it yields. A main thread
  that waits without yielding, at a barrier for example, stops its own core's threads, and a core
  that joins one of them waits for ever. A main thread therefore joins its own threads before it
  waits for anything else.
- **Stacks.** A thread's stack needs about 2 KB for switches and interrupts, on top of what its own
  code uses. `THREAD_STACK_MIN_BYTES` is a safe least size.
- **Interrupts across a yield.** A thread must not hold interrupts off across `thread_yield()`.
  Each thread keeps its own interrupt level, so the next thread would run with interrupts on, and
  this one would come back with them off.
- **The Timer.** Preemption owns the Timer, on the core that starts it. Other cores with threads
  must not take the Timer's interrupt level themselves.
- **Shared data.** With preemption on, a thread can stop at any instruction, so data that two
  threads of one core share needs a lock, as it does across cores. A plain mutex works, since a tick
  lets its holder run again, but `thread_mutex_lock()` yields while it waits, and also works without
  preemption.
- **Addresses.** As with the rest of the library, shared words are read at their physical addresses,
  so with the MMU on the program's data must be identity-mapped.
- **The main thread.** It must not call `thread_exit()`, and it ends the core's threads when it
  halts.

The tests in `validation/multicore/threads/` check the switch, the scheduler, MMU contexts and
preemption on every core, in every mode the suite runs in. The soak programs `threads_mix` and
`threads_mix_coop` run random mixes of threads for longer, and `check_mutants.py` checks that the
tests catch deliberate mistakes in the library. See [Multicore Validation
Suite](validation.md#threads).
