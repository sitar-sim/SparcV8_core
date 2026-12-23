// spin_lock_needs_preemption.c
//
// Threads that spin on a plain mutex of multicore_sync.h, which never yields. When a thread
// finds the lock held by another thread of its own core, only a tick can let the holder run
// again. Three threads on each core take one lock shared by every core, and hold it for a
// while each time, so that ticks often preempt a holder.
//
// Every core:
//   0. once every core has finished, the count is the sum of every thread's additions;
//   1. no thread ever found another inside the lock;
//   2. its threads all ended;
//   3. it took ticks and switched on them.

#include "../threads_common.h"

#define THREADS 3
#define ADDS    4
#define HOLD    300
#define TICK    20000

static thread_t threads[NUM_CORES][THREADS];
static volatile uint8_t lock;
static volatile uint32_t count;
static volatile uint32_t inside;
static volatile uint32_t overlaps;

static void worker(void* argument)
{
	uint32_t i;
	volatile uint32_t spin;
	(void) argument;
	for (i = 0; i < ADDS; i++)
	{
		acquire_mutex_using_ldstub((int) &lock);
		if (read_shared(&inside) != 0)
			overlaps++;
		inside = 1;
		for (spin = 0; spin < HOLD; spin++)
			;
		count = read_shared(&count) + 1;
		inside = 0;
		release_mutex_using_ldstub((int) &lock);
	}
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k, done = 1;

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, worker, 0);
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);

	for (k = 0; k < THREADS; k++)
		thread_join(&threads[id][k]);
	sync_cores();

	if (read_shared(&count) == NUM_CORES * THREADS * ADDS) ok |= 1 << 0;
	if (read_shared(&overlaps) == 0) ok |= 1 << 1;
	for (k = 0; k < THREADS; k++)
		if (!thread_done(&threads[id][k])) done = 0;
	if (done) ok |= 1 << 2;
	if (threads_cores[id].ticks > 0 && threads_cores[id].preemptions > 0) ok |= 1 << 3;

	sync_cores();
	if (id == 0)
		threads_stop_preemption();
	report_and_halt(ok, 4);
	return 0;
}
