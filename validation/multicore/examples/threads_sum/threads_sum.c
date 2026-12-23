// threads_sum.c
//
// The worked example of the "Threads and Preemption" docs page. The numbers 1 to N are summed
// by three threads on each core, each thread taking its own range. The threads never yield.
// Core 0 starts preemption, so the threads of each core take turns at every tick. Each core's
// main thread joins its threads and publishes its core's sum, and core 0 adds them up.
//
// Every core:
//   0. its threads ended, and its sum is the sum of its ranges.
// Core 0 also stores the total at SHARED_BASE.

#include "../../multicore_common.h"
#include "multicore_threads.h"

#define N             4800
#define THREADS       3
#define TICK          20000
#define STACK_BYTES   8192

static thread_t workers[NUM_CORES][THREADS];
static volatile uint32_t thread_sum[NUM_CORES][THREADS];
static volatile uint32_t core_sum[NUM_CORES];
static volatile uint32_t core_done[NUM_CORES];
static barrier_t ready;

// Range g of NUM_CORES * THREADS ranges that together cover 1..N.
static uint32_t range_start(uint32_t g) { return g * N / (NUM_CORES * THREADS) + 1; }

static void add_up(void* argument)
{
	uint32_t g = (uint32_t) argument, i, sum = 0;
	for (i = range_start(g); i < range_start(g + 1); i++)
		sum += i;
	thread_sum[this_core_id()][g % THREADS] = sum;
}

int main(void)
{
	uint32_t id = this_core_id(), k, sum = 0, expected = 0, ok = 0, i;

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
	core_sum[id] = sum;
	core_done[id] = 1;

	for (i = range_start(id * THREADS); i < range_start((id + 1) * THREADS); i++)
		expected += i;
	if (sum == expected)
		ok = 1;

	if (id == 0)
	{
		uint32_t total = 0;
		for (k = 0; k < NUM_CORES; k++)
		{
			while (read_shared(&core_done[k]) == 0)
				;
			total += read_shared(&core_sum[k]);
		}
		threads_stop_preemption();
		*(volatile uint32_t*) SHARED_BASE = total;
	}
	report_and_halt(ok, 1);
	return 0;
}
