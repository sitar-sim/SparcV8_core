// preemption_during_psr_update.c
//
// Threads that keep changing the PSR with a read, a change and a write, as interrupts_off()
// does, while ticks preempt them. A tick can land between the read and the write. The thread
// must then resume in the register window it left, or the write puts back another window's
// CWP. Each core runs three threads, each at its own call depth, deeper than the register
// windows for the last, so that they stop in different windows. Each checks values in its own
// stack frames as it goes.
//
// Every core:
//   0. every thread's values stayed right, in its loop and in every frame above it;
//   1. every thread ran in several separate slices, so it was preempted and resumed;
//   2. this core took ticks and switched on them;
//   3. the main thread joined every thread.

#include "../threads_common.h"

#define THREADS 3
#define TICK    20000
#define SLICES  12

static thread_t threads[NUM_CORES][THREADS];
static volatile uint32_t loops[NUM_CORES][THREADS];
static volatile uint32_t slices[NUM_CORES][THREADS];
static volatile uint32_t bad[NUM_CORES][THREADS];
static volatile uint32_t stop[NUM_CORES];

// Eight times: raise the interrupt level as interrupts_off() does (read the PSR, change it,
// write it), then write the PSR read back. Most of the time is spent between such a read and its
// write, where a tick may preempt the thread.
#define PSR_UPDATE "rd %%psr, %0\n\tor %0, 0xf00, %1\n\twr %1, %%psr\n\tnop\n\tnop\n\tnop\n\t" \
                   "wr %0, %%psr\n\tnop\n\tnop\n\tnop\n\t"

static inline void psr_updates(void)
{
	uint32_t psr, raised;
	__asm__ __volatile__(PSR_UPDATE PSR_UPDATE PSR_UPDATE PSR_UPDATE PSR_UPDATE PSR_UPDATE PSR_UPDATE PSR_UPDATE
	                     : "=&r"(psr), "=&r"(raised) : : "memory");
}

static void spin(uint32_t id, uint32_t k)
{
	uint32_t last_switches = threads_cores[id].switches;
	volatile uint32_t a = 0x1234 + k, n = 0;
	slices[id][k] = 1;
	while (!stop[id])
	{
		uint32_t level;
		psr_updates();
		level = interrupts_off();
		a += 3;
		interrupts_restore(level);
		n++;
		if (a != 0x1234 + k + 3 * n)
			bad[id][k] = 1;
		if (threads_cores[id].switches != last_switches)
		{
			last_switches = threads_cores[id].switches;
			slices[id][k]++;
		}
		loops[id][k] = n;
	}
}

static void descend(uint32_t depth, uint32_t id, uint32_t k)
{
	volatile uint32_t mark = depth * 7 + k;
	if (depth == 0)
		spin(id, k);
	else
		descend(depth - 1, id, k);
	if (mark != depth * 7 + k)
		bad[id][k] = 1;
}

static void worker(void* argument)
{
	uint32_t k = (uint32_t) argument;
	descend(2 + 5 * k, this_core_id(), k);
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k, polls, enough = 0;
	uint32_t all_right = 1, all_sliced = 1, done = 1;

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, worker, (void*) k);
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);

	//Waits, without yielding, until every thread has had SLICES slices.
	for (polls = 0; !enough && polls < 40 * WAIT_LIMIT; polls++)
	{
		enough = 1;
		for (k = 0; k < THREADS; k++)
			if (slices[id][k] < SLICES)
				enough = 0;
	}
	stop[id] = 1;
	for (k = 0; k < THREADS; k++)
		thread_join(&threads[id][k]);

	for (k = 0; k < THREADS; k++)
	{
		if (bad[id][k] || loops[id][k] == 0) all_right = 0;
		if (slices[id][k] < SLICES) all_sliced = 0;
		if (!thread_done(&threads[id][k])) done = 0;
	}
	if (all_right) ok |= 1 << 0;
	if (all_sliced) ok |= 1 << 1;
	if (threads_cores[id].ticks >= SLICES && threads_cores[id].preemptions >= SLICES) ok |= 1 << 2;
	if (done) ok |= 1 << 3;

	sync_cores();
	if (id == 0)
		threads_stop_preemption();
	report_and_halt(ok, 4);
	return 0;
}
