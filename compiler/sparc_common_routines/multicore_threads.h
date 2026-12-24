// multicore_threads.h
//
// Threads on each core of the multicore configuration: switching between two contexts, a
// round-robin scheduler on each core, an MMU context for each thread, and preemption by a
// timer tick. Include it from exactly one C file of a program, which also includes
// multicore_common.h or ajit_mt_irc.h for the interrupt dispatch, and start the program
// with compiler/crt0_multicore.s, whose interrupt entry calls the preemption hook.
//
// A thread stays on the core that created it. Each core has its own queue of threads ready
// to run, which only that core touches, so the scheduler takes no lock. It holds its core's
// interrupts off instead, while it changes the queue or switches.
//
// Limits.
// - A thread's stack needs room for the switch, about 1 KB, on top of what its own code uses.
//   THREAD_STACK_MIN_BYTES is a safe least size.
// - A thread must not hold interrupts off across thread_yield(). The switch keeps each
//   thread's interrupt level, so it would run the next thread with interrupts on and come
//   back with them off.
// - Preemption owns the Timer, on the core that starts it. That core takes the Timer's
//   interrupt and sends the other cores a tick by IPI, so a core with threads must not take
//   the Timer's interrupt level itself.
// - The core that owns the Timer starts it again only at the end of its handler, so its own
//   threads always get a whole tick. The other cores get a tick IPI every period, however long
//   they took over the last one. Where taking a tick and switching costs about a tick's length
//   (with the caches off on the sitar_model, for example), their threads hardly run, and a lock
//   one of them holds stays held. Choose a tick well above that cost.
// - With preemption on, a thread can stop at any instruction. Data that two threads on one
//   core share needs a lock, as it does across cores. thread_mutex_lock() yields while it
//   waits, so it also works without preemption.
// - The routines read shared words at their physical addresses, as the rest of this
//   library does, so with the MMU on the program's data must be identity-mapped. Code, this
//   library's data and every thread's stack must be mapped the same in every MMU context the
//   threads use, since a switch runs partly in the old thread's context and partly in the
//   new one's.
// - OpenMP (omp.h) has its own threads, one per core, and is not meant to be used together
//   with this library.

#ifndef MULTICORE_THREADS_H
#define MULTICORE_THREADS_H

#include <stdint.h>
#include "multicore_platform.h"

#define THREAD_STACK_MIN_BYTES 2048u

#define PSR_EF_BIT 0x1000u

//---------------------------------------------------------------------
// Contexts
//---------------------------------------------------------------------
// A context is where a thread stopped: the stack pointer and return address of the function
// that called thread_context_switch(), and its PSR. Everything else a thread needs is in its
// register windows, and the switch writes them all to the thread's stack first. The PSR's
// interrupt level (PIL), FPU enable (EF) and current window (CWP) are restored, so a thread
// always resumes in the window it left. Code that reads the PSR, changes a field and writes it
// back (as interrupts_off() does) may be preempted between the read and the write, and the
// write would otherwise put back another window's CWP. The condition codes and the FPU's
// registers do not survive a call under the SPARC calling convention.

typedef struct
{
	uint32_t sp;   //offset 0, used by the assembly below
	uint32_t pc;   //offset 4, the call's own address, so it returns to pc + 8
	uint32_t psr;  //offset 8
} thread_context_t;

// Saves the calling thread's context in *save, and runs the thread of *load. Returns when
// another switch loads *save again.
void thread_context_switch(thread_context_t* save, const thread_context_t* load);

// The first code of a new context. Calls the entry function with its argument, which are in
// this window's %l0 and %l1, and halts if the entry function returns.
void thread_context_start(void);

// thread_context_switch, step by step. NWINDOWS = 8, as in crt0_multicore.s.
// 1. SAVE into a window of its own, F. The caller's window is F+1.
// 2. Raise PIL to 15, so no interrupt comes during the switch. Traps stay on, since the
//    window overflow and underflow traps do the flushing.
// 3. Six more SAVEs make the core spill every window older than F, the caller's last, each
//    to its own stack. After them, WIM marks F+1 invalid, and six RESTOREs return to F
//    without a trap.
// 4. Every window is now on its stack, so any window may be the current one, with the one
//    above it invalid. Set WIM to mark the window above the next thread's own window F' (its
//    saved CWP) invalid, and move to F', keeping the next context's address in %g1 (a scratch
//    register under the calling convention) across the change. PIL 15 holds every interrupt
//    off meanwhile, since no device in this system uses level 15, the one PIL cannot mask.
// 5. Load the next thread: F''s %fp is its caller's stack pointer, and %i7 its return address.
//    F''s %sp is set below it, where F' was when that thread called the switch.
// 6. Write the next thread's PIL and EF into the PSR.
// 7. RET and RESTORE. F'+1 is invalid, so the RESTORE traps, and the underflow handler loads
//    the next thread's caller window from its stack.
__asm__(
	"	.pushsection \".text\"\n"
	"	.align 4\n"
	"	.global thread_context_switch\n"
	"	.type thread_context_switch, #function\n"
	"thread_context_switch:\n"
	"	save	%sp, -96, %sp\n"
	"	rd	%psr, %l0\n"
	"	or	%l0, 0xf00, %l1\n"
	"	wr	%l1, %psr\n"
	"	nop\n"
	"	nop\n"
	"	nop\n"
	"	st	%fp, [%i0 + 0]\n"
	"	st	%i7, [%i0 + 4]\n"
	"	st	%l0, [%i0 + 8]\n"
	"	save	%sp, -96, %sp\n"
	"	save	%sp, -96, %sp\n"
	"	save	%sp, -96, %sp\n"
	"	save	%sp, -96, %sp\n"
	"	save	%sp, -96, %sp\n"
	"	save	%sp, -96, %sp\n"
	"	restore\n"
	"	restore\n"
	"	restore\n"
	"	restore\n"
	"	restore\n"
	"	restore\n"
	"	mov	%i1, %g1\n"
	"	ld	[%g1 + 8], %l2\n"
	"	and	%l2, 0x1f, %l3\n"
	"	add	%l3, 1, %l4\n"
	"	and	%l4, 7, %l4\n"
	"	mov	1, %l5\n"
	"	sll	%l5, %l4, %l5\n"
	"	wr	%l5, %wim\n"
	"	nop\n"
	"	nop\n"
	"	nop\n"
	"	rd	%psr, %l0\n"
	"	andn	%l0, 0x1f, %l0\n"
	"	or	%l0, %l3, %l0\n"
	"	wr	%l0, %psr\n"
	"	nop\n"
	"	nop\n"
	"	nop\n"
	"	ld	[%g1 + 0], %fp\n"
	"	ld	[%g1 + 4], %i7\n"
	"	ld	[%g1 + 8], %l2\n"
	"	sub	%fp, 96, %sp\n"
	"	set	0x1f00, %l3\n"
	"	and	%l2, %l3, %l2\n"
	"	rd	%psr, %l0\n"
	"	andn	%l0, %l3, %l0\n"
	"	or	%l0, %l2, %l0\n"
	"	wr	%l0, %psr\n"
	"	nop\n"
	"	nop\n"
	"	nop\n"
	"	ret\n"
	"	restore\n"
	"	.size thread_context_switch, .-thread_context_switch\n"
	"\n"
	"	.align 4\n"
	"	.global thread_context_start\n"
	"	.type thread_context_start, #function\n"
	"thread_context_start:\n"
	"	call	%l0\n"
	"	mov	%l1, %o0\n"
	"	ta	0\n"
	"	nop\n"
	"	.size thread_context_start, .-thread_context_start\n"
	"	.popsection\n");

// Makes a context that runs entry(argument) on the given stack, the first time a switch loads
// it. The context starts with the interrupt level and FPU enable of the code that makes it.
// The entry function must not return.
static inline void thread_context_make(thread_context_t* c, void* stack, uint32_t stack_bytes,
                                       void (*entry)(void*), void* argument)
{
	uint32_t top = ((uint32_t) stack + stack_bytes) & ~7u;
	uint32_t* frame = (uint32_t*) (top - 96);
	uint32_t psr, i;
	for (i = 0; i < 24; i++)
		frame[i] = 0;
	//The window the underflow handler loads first: %l0..%l7, then %i0..%i7. %i6 = 0 ends
	//the chain of frames for a debugger.
	frame[0] = (uint32_t) entry;
	frame[1] = (uint32_t) argument;
	__asm__ __volatile__("rd %%psr, %0" : "=r"(psr));
	c->sp  = (uint32_t) frame;
	c->pc  = (uint32_t) thread_context_start - 8;
	c->psr = psr;
}

//---------------------------------------------------------------------
// Threads and the scheduler
//---------------------------------------------------------------------

// crt0_multicore.s gives core i the 1 MB below 0x0fffffa0 - i MB for its stack. The main
// thread uses the top of it, and thread_stack_of_this_core() hands out the rest.
#define THREADS_STACK_TOP          0x0fffffa0u
#define THREADS_STACK_REGION_BYTES 0x00100000u
#define THREADS_MAIN_STACK_BYTES   0x00010000u

// Stack k, of the given size, in this core's stack region, below the main thread's 64 KB.
// It is not in .bss, which core 0 clears a byte at a time at startup, so it costs nothing to
// set up. Returns 0 if it would not fit in the region.
static inline void* thread_stack_of_this_core(uint32_t k, uint32_t bytes)
{
	uint32_t top = THREADS_STACK_TOP - this_core_id() * THREADS_STACK_REGION_BYTES - THREADS_MAIN_STACK_BYTES;
	bytes &= ~7u;
	if ((k + 1) * bytes > THREADS_STACK_REGION_BYTES - THREADS_MAIN_STACK_BYTES)
		return 0;
	return (void*) (top - (k + 1) * bytes);
}

#define THREAD_READY   1u
#define THREAD_RUNNING 2u
#define THREAD_DONE    3u

typedef struct thread
{
	thread_context_t   context;      //first, so the assembly's offsets hold
	struct thread*     next;         //in its core's queue
	void             (*function)(void*);
	void*              argument;
	uint32_t           core;
	uint32_t           mmu_context;
	volatile uint32_t  state;
} thread_t;

// Each core's own scheduler state. Only that core writes it, except that `started` is read
// by the core that sends the ticks.
typedef struct
{
	thread_t           main_thread;  //the code that called threads_start_on_this_core()
	thread_t*          current;
	thread_t*          head;         //ready to run, oldest first
	thread_t*          tail;
	thread_t*          exited;       //waits for the next thread to mark it done
	volatile uint32_t  need_switch;  //set by a tick
	volatile uint32_t  started;
	uint32_t           switches;
	uint32_t           preemptions;
	uint32_t           ticks;
} threads_core_t;

static threads_core_t threads_cores[MULTICORE_MAX_CORES];

// Set in crt0_multicore.s's .bss, and called by its interrupt entry when not 0.
extern void (*thread_preempt_hook)(uint32_t interrupted_psr);

static void threads_preempt(uint32_t interrupted_psr);
static void threads_tick_ipi(void);
void thread_exit(void);

static inline threads_core_t* threads_this_core(void)
{
	return &threads_cores[this_core_id()];
}

static inline void threads_enqueue(threads_core_t* core, thread_t* t)
{
	t->next = 0;
	if (core->tail)
		core->tail->next = t;
	else
		core->head = t;
	core->tail = t;
}

static inline thread_t* threads_dequeue(threads_core_t* core)
{
	thread_t* t = core->head;
	if (t)
	{
		core->head = t->next;
		if (!core->head)
			core->tail = 0;
	}
	return t;
}

// Runs in the thread a switch has just resumed or started, with interrupts off. A thread
// that exited is marked done only here, once the core has left its stack, since a thread
// that joins it may then reuse the stack, even on another core.
static inline void threads_finish_switch(threads_core_t* core)
{
	thread_t* t = core->exited;
	if (t)
	{
		core->exited = 0;
		memory_fence();
		t->state = THREAD_DONE;
	}
}

// Runs next instead of the current thread. Called with interrupts off, and returns, with
// them still off, once the current thread is run again.
static void threads_switch_to(threads_core_t* core, thread_t* next)
{
	thread_t* prev = core->current;
	uint32_t context = mmu_context();
	prev->mmu_context = context;
	if (next->mmu_context != context)
		mmu_set_context(next->mmu_context);
	next->state = THREAD_RUNNING;
	core->current = next;
	core->switches++;
	thread_context_switch(&prev->context, &next->context);
	threads_finish_switch(core);
}

// Each thread's own entry function, through thread_context_start.
static void threads_run(void* argument)
{
	thread_t* t = (thread_t*) argument;
	uint32_t level = interrupts_off();
	threads_finish_switch(threads_this_core());
	interrupts_restore(level);
	t->function(t->argument);
	thread_exit();
}

// Each core that runs threads calls this once, first. The code that calls it becomes the
// core's main thread. It also starts this core's IPIs, through ipi_start_on_this_core(0),
// since ticks come by IPI.
static inline void threads_start_on_this_core(void)
{
	threads_core_t* core = threads_this_core();
	core->main_thread.core = this_core_id();
	core->main_thread.mmu_context = mmu_context();
	core->main_thread.state = THREAD_RUNNING;
	core->current = &core->main_thread;
	thread_preempt_hook = threads_preempt;
	ipi_tick_handler = threads_tick_ipi;
	ipi_start_on_this_core(0);
	memory_fence();
	core->started = 1;
}

// Creates a thread on this core that runs function(argument) and then ends, in the MMU
// context given. It starts at the next switch to it.
static inline void thread_create_in_mmu_context(thread_t* t, void* stack, uint32_t stack_bytes,
                                                void (*function)(void*), void* argument,
                                                uint32_t context)
{
	threads_core_t* core = threads_this_core();
	uint32_t level;
	t->function = function;
	t->argument = argument;
	t->core = this_core_id();
	t->mmu_context = context;
	t->state = THREAD_READY;
	thread_context_make(&t->context, stack, stack_bytes, threads_run, t);
	level = interrupts_off();
	threads_enqueue(core, t);
	interrupts_restore(level);
}

// As above, in the MMU context this core is in now.
static inline void thread_create(thread_t* t, void* stack, uint32_t stack_bytes,
                                 void (*function)(void*), void* argument)
{
	thread_create_in_mmu_context(t, stack, stack_bytes, function, argument, mmu_context());
}

static inline thread_t* thread_self(void)
{
	return threads_this_core()->current;
}

// Lets the next ready thread on this core run, if there is one.
void thread_yield(void)
{
	threads_core_t* core = threads_this_core();
	uint32_t level = interrupts_off();
	thread_t* next = core->started ? threads_dequeue(core) : 0;
	if (next)
	{
		core->current->state = THREAD_READY;
		threads_enqueue(core, core->current);
		threads_switch_to(core, next);
	}
	interrupts_restore(level);
}

// Ends the calling thread. A thread's function returning does the same. The main thread must
// not call it. It halts the core, since it would leave nothing to run.
void thread_exit(void)
{
	threads_core_t* core = threads_this_core();
	thread_t* next;
	interrupts_off();
	next = threads_dequeue(core);
	if (!next || core->current == &core->main_thread)
		__asm__ __volatile__("ta 0");
	core->exited = core->current;
	threads_switch_to(core, next);
}

// True once t has ended. t may be on any core.
static inline int thread_done(thread_t* t)
{
	return read_shared(&t->state) == THREAD_DONE;
}

// Waits until t has ended, letting this core's other threads run meanwhile. t may be on any
// core, and its stack may be used again once this returns.
static inline void thread_join(thread_t* t)
{
	while (!thread_done(t))
		thread_yield();
}

//---------------------------------------------------------------------
// A lock for threads
//---------------------------------------------------------------------
// The byte at lock, 0 when free, as with acquire_mutex_using_ldstub(). A thread that finds
// it held yields, so the holder can run even if it is on the same core and nothing preempts.

static inline void thread_mutex_lock(volatile uint8_t* lock)
{
	while (!try_acquire_mutex_using_ldstub((int) lock))
		thread_yield();
}

static inline void thread_mutex_unlock(volatile uint8_t* lock)
{
	release_mutex_using_ldstub((int) lock);
}

//---------------------------------------------------------------------
// Preemption
//---------------------------------------------------------------------
// One core owns the Timer. Each tick it starts the Timer again, asks for a switch on its own
// core, and sends a tick to every other core that has started threads. It never waits to
// send: a core that has not yet taken an earlier IPI misses this tick. A core switches at
// the end of the interrupt, in the hook crt0_multicore.s calls, if it has another thread
// ready. The tick is in Timer counts, one per core cycle by default. It must be well above
// what a tick and a switch cost, which at -O0 is a few thousand cycles, and many more with
// the caches off on the sitar_model, where every instruction fetch crosses the shared bus.
// Otherwise a core spends its time switching, and its threads hardly run.

static volatile uint32_t threads_tick_counts;

// The Timer starts again only at the end, so a tick leaves the threads at least tick_counts
// cycles to run, however long the handler and the switch take.
static void threads_timer_handler(void)
{
	uint32_t c, id = this_core_id();
	__ajit_write_timer_control_register_via_bypass__(0);
	threads_cores[id].ticks++;
	threads_cores[id].need_switch = 1;
	for (c = 0; c < MULTICORE_MAX_CORES; c++)
		if (c != id && read_shared(&threads_cores[c].started) && !ipi_pending(c))
			ipi_try_send(c, (void*) IPI_MESSAGE_TICK);
	if (threads_tick_counts)
		__ajit_write_timer_control_register_via_bypass__((threads_tick_counts << 1) | 1u);
}

static void threads_tick_ipi(void)
{
	threads_core_t* core = threads_this_core();
	core->ticks++;
	core->need_switch = 1;
}

// Saves and restores the FPU's registers and %fsr, for a thread stopped in the middle of
// floating-point code. A switch made by a call needs neither, since no FPU register survives
// a call.
static inline void threads_save_fpu(uint32_t* area)
{
	__asm__ __volatile__("std %%f0, [%0 + 0]\n\tstd %%f2, [%0 + 8]\n\tstd %%f4, [%0 + 16]\n\t"
	                     "std %%f6, [%0 + 24]\n\tstd %%f8, [%0 + 32]\n\tstd %%f10, [%0 + 40]\n\t"
	                     "std %%f12, [%0 + 48]\n\tstd %%f14, [%0 + 56]\n\tstd %%f16, [%0 + 64]\n\t"
	                     "std %%f18, [%0 + 72]\n\tstd %%f20, [%0 + 80]\n\tstd %%f22, [%0 + 88]\n\t"
	                     "std %%f24, [%0 + 96]\n\tstd %%f26, [%0 + 104]\n\tstd %%f28, [%0 + 112]\n\t"
	                     "std %%f30, [%0 + 120]\n\tst %%fsr, [%0 + 128]"
	                     : : "r"(area) : "memory");
}

static inline void threads_restore_fpu(uint32_t* area)
{
	__asm__ __volatile__("ldd [%0 + 0], %%f0\n\tldd [%0 + 8], %%f2\n\tldd [%0 + 16], %%f4\n\t"
	                     "ldd [%0 + 24], %%f6\n\tldd [%0 + 32], %%f8\n\tldd [%0 + 40], %%f10\n\t"
	                     "ldd [%0 + 48], %%f12\n\tldd [%0 + 56], %%f14\n\tldd [%0 + 64], %%f16\n\t"
	                     "ldd [%0 + 72], %%f18\n\tldd [%0 + 80], %%f20\n\tldd [%0 + 88], %%f22\n\t"
	                     "ldd [%0 + 96], %%f24\n\tldd [%0 + 104], %%f26\n\tldd [%0 + 112], %%f28\n\t"
	                     "ldd [%0 + 120], %%f30\n\tld [%0 + 128], %%fsr"
	                     : : "r"(area) : "memory");
}

// The hook. crt0_multicore.s calls it at the end of every interrupt, with traps on and
// interrupts off. The interrupted thread's registers are in its trap window and on its
// stack, except the FPU's, which are saved here if the thread had the FPU on.
static void threads_preempt(uint32_t interrupted_psr)
{
	threads_core_t* core = threads_this_core();
	thread_t* next;
	uint32_t fpu[34] __attribute__((aligned(8)));
	if (!core->need_switch)
		return;
	core->need_switch = 0;
	if (!core->started)
		return;
	next = threads_dequeue(core);
	if (!next)
		return;
	core->preemptions++;
	core->current->state = THREAD_READY;
	threads_enqueue(core, core->current);
	if (interrupted_psr & PSR_EF_BIT)
	{
		threads_save_fpu(fpu);
		threads_switch_to(core, next);
		threads_restore_fpu(fpu);
	}
	else
		threads_switch_to(core, next);
}

// Starts preemption, with this core owning the Timer. Call it once, on one core, after that
// core's threads_start_on_this_core(). Other cores get ticks once they have started threads.
static inline void threads_start_preemption(uint32_t tick_counts)
{
	uint32_t id = this_core_id();
	threads_tick_counts = tick_counts;
	ajit_set_interrupt_handler(TIMER_IRL, threads_timer_handler);
	writeInterruptControlRegister(id, 0, ajitInterruptControlWritableBits(readInterruptControlRegister(id, 0))
	                                     | (1u << TIMER_IRL) | 1u);
	__ajit_write_timer_control_register_via_bypass__((tick_counts << 1) | 1u);
}

// Stops the ticks. Call it on the core that started them.
static inline void threads_stop_preemption(void)
{
	uint32_t level = interrupts_off();
	threads_tick_counts = 0;
	__ajit_write_timer_control_register_via_bypass__(0);
	interrupts_restore(level);
}

#endif
