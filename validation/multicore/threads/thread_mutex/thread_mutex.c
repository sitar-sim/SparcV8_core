// thread_mutex.c
//
// thread_mutex_lock() among threads on the same core and on other cores, without preemption.
// Three threads on each core add to one shared count under one lock, and yield while they
// hold it, so that the other threads of the same core find it held. A plain spinning lock
// would never let the holder run again.
//
// Every core:
//   0. once every core has finished, the count is the sum of every thread's additions;
//   1. no thread ever found another inside the lock;
//   2. its threads all ended.

#include "../threads_common.h"

#define THREADS 3
#define ADDS    8

static thread_t threads[NUM_CORES][THREADS];
static volatile uint8_t lock;
static volatile uint32_t count;
static volatile uint32_t inside;
static volatile uint32_t overlaps;

static void worker(void* argument)
{
	uint32_t i;
	(void) argument;
	for (i = 0; i < ADDS; i++)
	{
		thread_mutex_lock(&lock);
		if (read_shared(&inside) != 0)
			overlaps++;
		inside = 1;
		thread_yield();
		count = read_shared(&count) + 1;
		inside = 0;
		thread_mutex_unlock(&lock);
		thread_yield();
	}
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k, done = 1;

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, worker, 0);
	for (k = 0; k < THREADS; k++)
		thread_join(&threads[id][k]);
	sync_cores();

	if (read_shared(&count) == NUM_CORES * THREADS * ADDS) ok |= 1 << 0;
	if (read_shared(&overlaps) == 0) ok |= 1 << 1;
	for (k = 0; k < THREADS; k++)
		if (!thread_done(&threads[id][k])) done = 0;
	if (done) ok |= 1 << 2;

	report_and_halt(ok, 3);
	return 0;
}
