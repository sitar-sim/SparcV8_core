// round_robin.c
//
// The cooperative scheduler on each core: three threads and the main thread take turns at
// thread_yield(), in the order they became ready, and the main thread joins them.
//
// Every core:
//   0. the turns go A B C main, A B C main, and so on, then each thread ends in turn;
//   1. thread_join() returns for each thread, and each is then done;
//   2. each thread runs on this core, sees itself as thread_self(), and gets its argument;
//   3. the number of switches is the one the order implies;
//   4. three new threads on the same stacks run as well.

#include "../threads_common.h"

#define THREADS 3
#define ROUNDS  4

static thread_t threads[NUM_CORES][THREADS];
static uint32_t turns[NUM_CORES][64];
static uint32_t turn_count[NUM_CORES];
static uint32_t thread_ok[NUM_CORES][THREADS];
static uint32_t second_runs[NUM_CORES];

static void take_turn(uint32_t mark)
{
	uint32_t id = this_core_id();
	if (turn_count[id] < 64)
		turns[id][turn_count[id]] = mark;
	turn_count[id]++;
}

static void worker(void* argument)
{
	uint32_t k = (uint32_t) argument, id = this_core_id(), round;
	thread_t* me = &threads[id][k];
	if (thread_self() == me && me->core == id && me->state == THREAD_RUNNING)
		thread_ok[id][k] = 1;
	for (round = 0; round < ROUNDS; round++)
	{
		take_turn(0xA + k);
		thread_yield();
	}
}

static void second_worker(void* argument)
{
	second_runs[this_core_id()] |= 1u << (uint32_t) argument;
	thread_yield();
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id();
	uint32_t k, i, n, all_done = 1, all_ok = 1;
	uint32_t expected[64];

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, worker, (void*) k);

	//Main yields once per round, from inside thread_join(threads[0]).
	for (k = 0; k < THREADS; k++)
		thread_join(&threads[id][k]);

	//Expected: ROUNDS times A B C, each time followed by main's yield (no mark), then the
	//threads end one after another.
	n = 0;
	for (i = 0; i < ROUNDS; i++)
		for (k = 0; k < THREADS; k++)
			expected[n++] = 0xA + k;
	{
		int in_order = (turn_count[id] == n);
		for (i = 0; i < n && in_order; i++)
			if (turns[id][i] != expected[i])
				in_order = 0;
		if (in_order) ok |= 1 << 0;
	}
	for (k = 0; k < THREADS; k++)
	{
		if (!thread_done(&threads[id][k])) all_done = 0;
		if (!thread_ok[id][k]) all_ok = 0;
	}
	if (all_done) ok |= 1 << 1;
	if (all_ok) ok |= 1 << 2;
	//Each round: main -> A -> B -> C -> main, 4 switches. After the last round: main -> A,
	//then each thread ends into the next, C into main, 4 more.
	if (threads_cores[id].switches == ROUNDS * (THREADS + 1) + THREADS + 1) ok |= 1 << 3;

	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, second_worker, (void*) k);
	for (k = 0; k < THREADS; k++)
		thread_join(&threads[id][k]);
	if (second_runs[id] == (1u << THREADS) - 1) ok |= 1 << 4;

	report_and_halt(ok, 5);
	return 0;
}
