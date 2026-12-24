// exit_then_stack_reused.c
//
// A thread is done only once its core has left its stack. Cores work in pairs. Core 2i's thread
// calls down a chain deeper than the register windows and exits from the bottom of it. Core 2i+1
// waits for that thread to be done, then at once writes a pattern over the 128 bytes around the
// thread's last frame, in one burst of stores, as a core that took the stack for a new thread
// would. After a while it checks the pattern. A thread marked done before its core's switch had
// written the windows of its exit to its stack would overwrite part of the pattern: the window of
// the last frame is written there a few hundred instructions after the exit. Eight rounds, each on
// the same stack. A core without a partner (with an odd number of cores) only takes part in the
// barriers.
//
// Every core:
//   0. as the exiting core, each round's thread ran to its exit
//   1. as the watching core, the pattern stayed whole in every round
//   2. as the watching core, it saw every round's thread end

#include "../threads_common.h"

#define ROUNDS      8
#define STACK_BYTES 0x2000u
#define PATTERN     0x5a5a5a5au

// 32 words from base, written in one burst, so that they are all in place well before the exiting
// core could write the last frame's window.
#define ST(o) "st %1, [%0 + " #o "]\n\t"
static inline void fill(uint32_t base)
{
	__asm__ __volatile__(ST(0) ST(4) ST(8) ST(12) ST(16) ST(20) ST(24) ST(28) ST(32) ST(36) ST(40) ST(44)
	                     ST(48) ST(52) ST(56) ST(60) ST(64) ST(68) ST(72) ST(76) ST(80) ST(84) ST(88) ST(92)
	                     ST(96) ST(100) ST(104) ST(108) ST(112) ST(116) ST(120) ST(124)
	                     : : "r"(base), "r"(PATTERN) : "memory");
}

static uint8_t           pool[NUM_CORES][STACK_BYTES] __attribute__((aligned(8)));
static thread_t          threads[NUM_CORES];
static volatile uint32_t last_sp[NUM_CORES];
static volatile uint32_t reached[NUM_CORES];

static void down(uint32_t depth)
{
	volatile uint32_t keep = depth;
	if (depth == 0)
	{
		uint32_t sp;
		__asm__ __volatile__("mov %%sp, %0" : "=r"(sp));
		last_sp[this_core_id()] = sp;
		reached[this_core_id()]++;
		memory_fence();
		thread_exit();
	}
	down(depth - 1);
	(void) keep;
}

static void exiting(void* argument)
{
	(void) argument;
	down(12);
}

int main(void)
{
	uint32_t id = this_core_id(), round, ok = 0, ran = 1, whole = 1, seen = 1;
	uint32_t partner = id ^ 1;
	int exits = (id % 2 == 0) && partner < NUM_CORES;
	int watches = (id % 2 == 1);

	threads_start_on_this_core();
	for (round = 0; round < ROUNDS; round++)
	{
		sync_cores();
		if (exits)
			thread_create(&threads[id], pool[id], STACK_BYTES, exiting, 0);
		sync_cores();
		if (exits)
		{
			thread_join(&threads[id]);
			if (reached[id] != round + 1)
				ran = 0;
		}
		if (watches)
		{
			uint32_t polls, a, base;
			for (polls = 0; !thread_done(&threads[partner]) && polls < 20 * WAIT_LIMIT; polls++)
				;
			if (!thread_done(&threads[partner]))
				seen = 0;
			base = read_shared(&last_sp[partner]) - 64;
			fill(base);
			for (polls = 0; polls < 2000; polls++)
				;
			for (a = base; a < base + 128; a += 4)
				if (read_shared((volatile uint32_t*) a) != PATTERN)
					whole = 0;
		}
		sync_cores();
	}
	if (!exits || ran) ok |= 1 << 0;
	if (!watches || whole) ok |= 1 << 1;
	if (!watches || seen) ok |= 1 << 2;
	report_and_halt(ok, 3);
	return 0;
}
