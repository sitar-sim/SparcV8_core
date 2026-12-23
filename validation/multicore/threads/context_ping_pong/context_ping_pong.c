// context_ping_pong.c
//
// Two contexts on each core, switching to each other with thread_context_switch(), without the
// scheduler. The second one switches from the bottom of a call chain deeper than the register
// windows, so the windows of both are spilled and refilled on the way.
//
// Every core:
//   0. the two contexts take turns, in order, for every round;
//   1. a call chain 12 deep, with a switch at the bottom, still adds up right in each context;
//   2. each context keeps its own interrupt level (PIL) and FPU enable (EF) across the switches;
//   3. the new context starts on its own stack, with the argument it was given.

#include "../threads_common.h"

#define ROUNDS 10
#define DEPTH  12

static thread_context_t main_context[NUM_CORES], other_context[NUM_CORES];
static uint32_t turns[NUM_CORES][2 * ROUNDS];
static uint32_t turn_count[NUM_CORES];
static uint32_t other_ok[NUM_CORES];

static void take_turn(uint32_t mark)
{
	uint32_t id = this_core_id();
	turns[id][turn_count[id]++] = mark;
}

// The sum of 1..n, switching away at the bottom.
static uint32_t sum_with_switch(uint32_t n, thread_context_t* save, thread_context_t* load)
{
	if (n == 0)
	{
		thread_context_switch(save, load);
		return 0;
	}
	return n + sum_with_switch(n - 1, save, load);
}

static void other(void* argument)
{
	uint32_t id = this_core_id();
	uint32_t round, sp;
	uint8_t* stack = (uint8_t*) thread_stack(0);
	__asm__ __volatile__("mov %%sp, %0" : "=r"(sp));
	if (argument == (void*) (0x5000 + id) && sp > (uint32_t) stack && sp < (uint32_t) stack + THREAD_STACK_BYTES)
		other_ok[id] |= 1 << 3;
	other_ok[id] |= 1 << 2;
	for (round = 0; round < ROUNDS; round++)
	{
		take_turn(0x200 + round);
		if ((read_psr() & (PSR_PIL_MASK | PSR_EF_BIT)) != 0)
			other_ok[id] &= ~(1u << 2);
		if (round == 3)
		{
			if (sum_with_switch(DEPTH, &other_context[id], &main_context[id]) == DEPTH * (DEPTH + 1) / 2)
				other_ok[id] |= 1 << 1;
		}
		else
			thread_context_switch(&other_context[id], &main_context[id]);
	}
	while (1)
		thread_context_switch(&other_context[id], &main_context[id]);
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id();
	uint32_t round, i, psr_ok = 1, deep_ok = 0;

	//The new context starts with the PIL and EF of the code that makes it: 0 and off.
	thread_context_make(&other_context[id], thread_stack(0), THREAD_STACK_BYTES, other, (void*) (0x5000 + id));
	interrupts_restore(0x300);
	fpu_on();

	for (round = 0; round < ROUNDS; round++)
	{
		take_turn(0x100 + round);
		if (round == 6)
		{
			if (sum_with_switch(DEPTH, &main_context[id], &other_context[id]) == DEPTH * (DEPTH + 1) / 2)
				deep_ok = 1;
		}
		else
			thread_context_switch(&main_context[id], &other_context[id]);
		if ((read_psr() & (PSR_PIL_MASK | PSR_EF_BIT)) != (0x300 | PSR_EF_BIT))
			psr_ok = 0;
	}
	interrupts_restore(0);
	fpu_off();

	{
		int in_order = (turn_count[id] == 2 * ROUNDS);
		for (i = 0; i < ROUNDS && in_order; i++)
			if (turns[id][2 * i] != 0x100 + i || turns[id][2 * i + 1] != 0x200 + i)
				in_order = 0;
		if (in_order) ok |= 1 << 0;
	}
	if (deep_ok && (other_ok[id] & (1 << 1))) ok |= 1 << 1;
	if (psr_ok && (other_ok[id] & (1 << 2))) ok |= 1 << 2;
	if (other_ok[id] & (1 << 3)) ok |= 1 << 3;

	report_and_halt(ok, 4);
	return 0;
}
