// join_across_cores.c
//
// thread_join() and thread_done() on a thread of another core. Each core c runs a thread that
// works for a while, yielding as it goes, and core (c + 1) mod NUM_CORES joins it. The thread
// is marked done only once its core has left its stack, so the joining core may then reuse
// what it wrote. Each core then joins its own thread too, before the cores meet. Without
// preemption a core's threads run only while it yields, so a core that went on to wait at
// the barrier without yielding would stop its own thread, and the core joining that thread
// would wait for ever.
//
// Every core:
//   0. its join of the other core's thread returns, and the thread is then done;
//   1. the result that thread left is there to read once the join returns;
//   2. its own thread is done once it has joined it.

#include "../threads_common.h"

#define STEPS 40

static thread_t workers[NUM_CORES];
static volatile uint32_t results[NUM_CORES];

static void worker(void* argument)
{
	uint32_t c = (uint32_t) argument, step, sum = 0;
	for (step = 1; step <= STEPS; step++)
	{
		sum += step * (c + 1);
		thread_yield();
	}
	results[c] = sum;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id();
	uint32_t other = (id + NUM_CORES - 1) % NUM_CORES;
	uint32_t expected = (other + 1) * STEPS * (STEPS + 1) / 2;

	threads_start_on_this_core();
	thread_create(&workers[id], thread_stack(0), THREAD_STACK_BYTES, worker, (void*) id);
	sync_cores();

	thread_join(&workers[other]);
	if (thread_done(&workers[other])) ok |= 1 << 0;
	if (read_shared(&results[other]) == expected) ok |= 1 << 1;

	thread_join(&workers[id]);
	if (thread_done(&workers[id])) ok |= 1 << 2;
	sync_cores();

	report_and_halt(ok, 3);
	return 0;
}
