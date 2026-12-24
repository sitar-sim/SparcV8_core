// threads_mix.c
//
// A long run of random use of the threads library (multicore_threads.h), with preemption by the
// Timer. Each round, every core creates a random number of threads, on stacks it used before, each
// with a random job: deep recursion that yields part way down, floating-point work kept in the FPU's
// registers across switches (threads with the FPU on and off mixed on one core), counters under a thread mutex of its own core and under one shared by
// every core (sometimes yielding while it holds them), a thread_exit() from deep in a call chain, or
// work that never yields. The main thread then joins its own threads, and one thread of the next
// core. Each core's work comes from its own random sequence, started from SOAK_SEED, so a failure
// can be run again exactly, and the cores meet at a barrier before and after each round.
//
// threads_mix_coop builds the same program without preemption (THREADS_MIX_NO_PREEMPTION), so that
// threads change only where they yield, join or wait for a mutex.
//
// In the suite this runs for a few rounds. validation/multicore/soak/run_soak.py builds it with
// larger SOAK_ROUNDS and other seeds, and runs it on many schedules.
//
// Every core checks:
//   0. every recursion gave the value the same recursion gives without yields
//   1. every floating-point job gave the value the main thread computes again
//   2. the counters under the core's own mutex and under the shared one lost no update
//   3. every thread that exited from deep in a call chain did so, and ran nothing after it
//   4. every thread ended, and the joins across cores saw the other core's thread end
//   5. no thread wrote below its stack (a guard word at each stack's bottom is intact)
//   6. with preemption, this core took ticks and was preempted, and without it, was not

#include "../../threads/threads_common.h"

#ifndef SOAK_ROUNDS
#define SOAK_ROUNDS 6
#endif
#ifndef SOAK_SEED
#define SOAK_SEED 1
#endif

#define TICK         40000   // Ref the starvation note in ../README.md
#define MAX_THREADS  4
#define STACK_BYTES  0x4000u
#define GUARD        0x5afe5afeu

#define JOB_RECURSE  0
#define JOB_FLOAT    1
#define JOB_COUNT    2
#define JOB_EXIT     3
#define JOB_BUSY     4
#define JOBS         5

typedef struct
{
	uint32_t kind;
	uint32_t depth;       // recursion and exit depth
	uint32_t yield_at;    // the depth at which a recursion yields (none if above depth)
	uint32_t seed;
	uint32_t count;       // increments, or iterations
	uint32_t yield_every; // 0: never
} job_t;

static thread_t          threads[NUM_CORES][MAX_THREADS];
static job_t             jobs[NUM_CORES][MAX_THREADS];
static volatile uint32_t results[NUM_CORES][MAX_THREADS];
static volatile double   float_results[NUM_CORES][MAX_THREADS];
static volatile uint32_t exited[NUM_CORES][MAX_THREADS];
static volatile uint32_t after_exit[NUM_CORES][MAX_THREADS];
static volatile uint32_t thread_count[NUM_CORES];

static volatile uint8_t  core_lock[NUM_CORES];
static volatile uint32_t core_counter[NUM_CORES];
static volatile uint8_t  shared_lock;
static volatile uint32_t shared_counter;
static volatile uint32_t shared_expected;

static uint32_t next_random(uint32_t x)
{
	x ^= x << 13;
	x ^= x >> 17;
	x ^= x << 5;
	return x;
}

// Recursion with a little of its own data in each frame, deeper than the register windows.
static uint32_t recurse(uint32_t depth, uint32_t x, uint32_t yield_at)
{
	volatile uint32_t local[4];
	uint32_t r;
	local[0] = x;
	local[1] = x * 3u;
	local[2] = x ^ 0x55u;
	local[3] = depth;
	if (depth == yield_at)
		thread_yield();
	if (depth == 0)
		return x;
	r = recurse(depth - 1, x * 1664525u + 1013904223u, yield_at);
	return r + local[0] - local[1] + (local[2] ^ local[3]);
}

static double float_work(uint32_t seed, uint32_t n, uint32_t yield_every)
{
	double x = 1.0 + (seed & 0xff) / 256.0, y = 0.5 + ((seed >> 8) & 0xff) / 512.0, z = 0.0;
	uint32_t i;
	for (i = 0; i < n; i++)
	{
		x = x * 0.999 + y;
		z = z + x * 0.25 - y * 0.125;
		y = y * 1.0001;
		if (yield_every && i % yield_every == yield_every - 1)
			thread_yield();
	}
	return x + z;
}

static void exit_from(uint32_t depth, uint32_t* slot_exited, uint32_t* slot_after)
{
	volatile uint32_t pad[2];
	pad[0] = depth;
	pad[1] = ~depth;
	if (depth == 0)
	{
		*slot_exited = 1;
		thread_exit();
		*slot_after = 1;   // never runs
	}
	exit_from(depth - 1, slot_exited, slot_after);
	*slot_after = pad[0] ^ pad[1];   // never runs either
}

static void job_thread(void* argument)
{
	uint32_t k = (uint32_t) argument, id = this_core_id(), i;
	job_t* j = &jobs[id][k];
	switch (j->kind)
	{
	case JOB_RECURSE:
		results[id][k] = recurse(j->depth, j->seed, j->yield_at);
		break;
	case JOB_FLOAT:
		fpu_on();
		float_results[id][k] = float_work(j->seed, j->count, j->yield_every);
		break;
	case JOB_COUNT:
		for (i = 0; i < j->count; i++)
		{
			uint32_t v;
			thread_mutex_lock(&core_lock[id]);
			v = core_counter[id];
			if (j->yield_every && i % j->yield_every == 0)
				thread_yield();
			core_counter[id] = v + 1;
			thread_mutex_unlock(&core_lock[id]);
			thread_mutex_lock(&shared_lock);
			v = read_shared(&shared_counter);
			if (j->yield_every && i % j->yield_every == 1)
				thread_yield();
			shared_counter = v + 1;
			thread_mutex_unlock(&shared_lock);
		}
		break;
	case JOB_EXIT:
		exit_from(j->depth, (uint32_t*) &exited[id][k], (uint32_t*) &after_exit[id][k]);
		break;
	default:
		for (i = 0; i < j->count; i++)
			results[id][k] += i ^ j->seed;
		break;
	}
}

int main(void)
{
	uint32_t id = this_core_id(), round, k, n, polls;
	uint32_t rng = SOAK_SEED * 2654435761u + id * 40503u + 1;
	uint32_t ok_recurse = 1, ok_float = 1, ok_count = 1, ok_exit = 1, ok_join = 1, ok_guard = 1, ok = 0;
	uint32_t counted = 0;

	threads_start_on_this_core();
	fpu_on();
	sync_cores();
#ifndef THREADS_MIX_NO_PREEMPTION
	if (id == 0)
		threads_start_preemption(TICK);
#endif
	for (round = 0; round < SOAK_ROUNDS; round++)
	{
		sync_cores();
		rng = next_random(rng);
		n = 1 + rng % MAX_THREADS;
		thread_count[id] = n;
		for (k = 0; k < n; k++)
		{
			job_t* j = &jobs[id][k];
			uint32_t* stack = (uint32_t*) thread_stack_of_this_core(k, STACK_BYTES);
			rng = next_random(rng);
			j->kind = rng % JOBS;
			rng = next_random(rng);
			j->seed = rng;
			j->depth = 4 + (rng >> 8) % 24;
			j->yield_at = (rng >> 16) % 2 ? (rng >> 20) % (j->depth + 1) : 0xffffffffu;
			j->count = 20 + (rng >> 4) % 60;
			j->yield_every = (rng >> 12) % 3 ? 1 + (rng >> 24) % 7 : 0;
			results[id][k] = 0;
			float_results[id][k] = 0.0;
			exited[id][k] = after_exit[id][k] = 0;
			if (j->kind == JOB_COUNT)
			{
				counted += j->count;
				thread_mutex_lock(&shared_lock);
				shared_expected = read_shared(&shared_expected) + j->count;
				thread_mutex_unlock(&shared_lock);
			}
			stack[0] = GUARD;
			// A thread starts with the PSR of the code that creates it: with the FPU off, so
			// that threads with the FPU on and off mix (a floating-point job turns it on).
			fpu_off();
			thread_create(&threads[id][k], stack, STACK_BYTES, job_thread, (void*) k);
			fpu_on();
		}
		memory_fence();
		sync_cores();
		for (k = 0; k < n; k++)
			thread_join(&threads[id][k]);
		// One thread of the next core, which that core joins too.
		for (polls = 0; !thread_done(&threads[(id + 1) % NUM_CORES][0]) && polls < WAIT_LIMIT; polls++)
			thread_yield();
		if (!thread_done(&threads[(id + 1) % NUM_CORES][0]))
			ok_join = 0;
		for (k = 0; k < n; k++)
		{
			job_t* j = &jobs[id][k];
			if (!thread_done(&threads[id][k]))
				ok_join = 0;
			if (*(uint32_t*) thread_stack_of_this_core(k, STACK_BYTES) != GUARD)
				ok_guard = 0;
			if (j->kind == JOB_RECURSE && results[id][k] != recurse(j->depth, j->seed, 0xffffffffu))
				ok_recurse = 0;
			if (j->kind == JOB_FLOAT && float_results[id][k] != float_work(j->seed, j->count, 0))
				ok_float = 0;
			if (j->kind == JOB_EXIT && (!exited[id][k] || after_exit[id][k]))
				ok_exit = 0;
		}
		sync_cores();
	}
	if (core_counter[id] != counted)
		ok_count = 0;
	sync_cores();
	if (read_shared(&shared_counter) != read_shared(&shared_expected))
		ok_count = 0;

	if (ok_recurse) ok |= 1 << 0;
	if (ok_float)   ok |= 1 << 1;
	if (ok_count)   ok |= 1 << 2;
	if (ok_exit)    ok |= 1 << 3;
	if (ok_join)    ok |= 1 << 4;
	if (ok_guard)   ok |= 1 << 5;
#ifndef THREADS_MIX_NO_PREEMPTION
	if (threads_cores[id].ticks > 0 && threads_cores[id].preemptions > 0) ok |= 1 << 6;
#else
	if (threads_cores[id].ticks == 0 && threads_cores[id].preemptions == 0) ok |= 1 << 6;
#endif
	sync_cores();
#ifndef THREADS_MIX_NO_PREEMPTION
	if (id == 0)
		threads_stop_preemption();
#endif
	report_and_halt(ok, 7);
	return 0;
}
