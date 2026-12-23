// exit_and_reuse.c
//
// Many short threads on each core, on a few stacks used again and again. Some end by
// returning, some by thread_exit() from deep in a call chain, and some yield first. The main
// thread waits for a batch, then starts the next one on the same stacks.
//
// Every core:
//   0. each of the 40 threads ran exactly once;
//   1. each was done when its batch was joined;
//   2. a thread_exit() from 10 calls deep ends the thread, and nothing after it runs.

#include "../threads_common.h"

#define BATCHES 10
#define STACKS  4

static thread_t threads[NUM_CORES][STACKS];
static uint32_t runs[NUM_CORES][BATCHES * STACKS];
static uint32_t after_exit[NUM_CORES];

static void exit_from_depth(uint32_t n)
{
	if (n == 0)
		thread_exit();
	exit_from_depth(n - 1);
	after_exit[this_core_id()]++;
}

static void worker(void* argument)
{
	uint32_t number = (uint32_t) argument, id = this_core_id();
	runs[id][number]++;
	switch (number % 4)
	{
	case 0: return;
	case 1: thread_yield(); return;
	case 2: exit_from_depth(10); break;
	case 3: thread_yield(); thread_yield(); thread_exit();
	}
	after_exit[id]++;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id();
	uint32_t batch, k, once = 1, done = 1;

	threads_start_on_this_core();
	for (batch = 0; batch < BATCHES; batch++)
	{
		for (k = 0; k < STACKS; k++)
			thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, worker, (void*) (batch * STACKS + k));
		for (k = 0; k < STACKS; k++)
			thread_join(&threads[id][k]);
		for (k = 0; k < STACKS; k++)
			if (!thread_done(&threads[id][k])) done = 0;
	}
	for (k = 0; k < BATCHES * STACKS; k++)
		if (runs[id][k] != 1) once = 0;
	if (once) ok |= 1 << 0;
	if (done) ok |= 1 << 1;
	if (after_exit[id] == 0) ok |= 1 << 2;

	report_and_halt(ok, 3);
	return 0;
}
