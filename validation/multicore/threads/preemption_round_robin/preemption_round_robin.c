// preemption_round_robin.c
//
// Threads that never yield. Each core runs three threads that only count, and its main thread
// waits for them without yielding, so each runs only when a tick preempts the one before it.
// Core 0 owns the Timer and sends the ticks to the other cores.
//
// Every core:
//   0. every thread counted, so every thread ran;
//   1. every thread ran in several separate slices, so it was preempted and resumed;
//   2. this core took ticks and switched on them;
//   3. the main thread joined every thread.

#include "../threads_common.h"

#define THREADS 3
#define TICK    20000
#define SLICES  3

static thread_t threads[NUM_CORES][THREADS];
static volatile uint32_t counts[NUM_CORES][THREADS];
static volatile uint32_t slices[NUM_CORES][THREADS];
static volatile uint32_t stop[NUM_CORES];

static void counter(void* argument)
{
	uint32_t k = (uint32_t) argument, id = this_core_id();
	uint32_t last_switches = threads_cores[id].switches;
	slices[id][k] = 1;
	while (!stop[id])
	{
		counts[id][k]++;
		if (threads_cores[id].switches != last_switches)
		{
			last_switches = threads_cores[id].switches;
			slices[id][k]++;
		}
	}
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k, polls, enough = 0;
	uint32_t all_counted = 1, all_sliced = 1, done = 1;

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, counter, (void*) k);
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);

	//Waits, without yielding, until every thread has had SLICES slices.
	for (polls = 0; !enough && polls < 20 * WAIT_LIMIT; polls++)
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
		if (counts[id][k] == 0) all_counted = 0;
		if (slices[id][k] < SLICES) all_sliced = 0;
		if (!thread_done(&threads[id][k])) done = 0;
	}
	if (all_counted) ok |= 1 << 0;
	if (all_sliced) ok |= 1 << 1;
	if (threads_cores[id].ticks >= SLICES * THREADS && threads_cores[id].preemptions >= SLICES * THREADS) ok |= 1 << 2;
	if (done) ok |= 1 << 3;

	sync_cores();
	if (id == 0)
		threads_stop_preemption();
	report_and_halt(ok, 4);
	return 0;
}
