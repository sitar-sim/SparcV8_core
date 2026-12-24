// mmu_context_per_thread.c
//
// An MMU context for each thread. On each core the main thread runs in context 0, and threads
// A and B in contexts 1 and 2, made with thread_create_in_mmu_context(). The same virtual
// address is mapped to a different page in each context, so each thread sees its own page
// there. Thread C starts in context 0 and moves itself to context 3 with mmu_set_context().
// Code, data and stacks are mapped the same in every context.
//
// Built with -DPREEMPT (mmu_context_preempted/), core 0 starts preemption, and the threads
// never yield. They switch only when a tick preempts them.
//
// Every core:
//   0. each thread reads back what it wrote at the shared virtual address, every round;
//   1. each of the four pages holds what its own thread wrote last;
//   2. each thread runs in its own context, and the main thread is in context 0 after the joins;
//   3. thread C stays in the context it moved itself to, across its switches;
//   4. (PREEMPT) the threads were preempted, more than once each on average.

#include "../threads_common.h"
#include "../../../sparc_core/c/mmu/mmu_common.h"

#define CONTEXTS 4
#ifdef PREEMPT
#define ROUNDS 200
#define TICK   20000
#define CHECKS 5
#else
#define ROUNDS 6
#define CHECKS 4
#endif

static unsigned int context_table[256]       __attribute__((aligned(1024)));
static unsigned int l1_tables[CONTEXTS][256] __attribute__((aligned(1024)));
static unsigned int l2_tables[CONTEXTS][64]  __attribute__((aligned(1024)));
static unsigned int l3_tables[CONTEXTS][64]  __attribute__((aligned(1024)));
// The pages the window maps, one per context and core, at fixed physical addresses outside
// .bss, which core 0 would otherwise clear a byte at a time.
#define FRAME(context, core) ((volatile uint32_t*) (SHARED_BASE + 0x00100000u + ((context) * NUM_CORES + (core)) * 0x1000u))

// One page per core in the mapped window, the same in every context.
#define VA(core) (TEST_VA_BASE | (0x00010000u + (core) * 0x1000u))
#define TABLES_READY 0xFFFF2C30u

static thread_t threads[NUM_CORES][3];
static uint32_t seen_ok[NUM_CORES][3];
static uint32_t context_ok[NUM_CORES][3];

static void build_tables(void)
{
	uint32_t context, core;
	for (context = 0; context < CONTEXTS; context++)
	{
		l2_tables[context][(VA(0) >> 18) & 0x3F] = make_ptd(l3_tables[context]);
		setup_safe_l1_table(l1_tables[context], make_ptd(l2_tables[context]));
		context_table[context] = make_ptd(l1_tables[context]);
		for (core = 0; core < NUM_CORES; core++)
			l3_tables[context][(VA(core) >> 12) & 0x3F] = make_pte((unsigned int) FRAME(context, core), ACC_RWX_RWX, 1);
	}
}

static uint32_t mark(uint32_t context, uint32_t round)
{
	return (context << 24) | (this_core_id() << 16) | round;
}

// Writes its mark, lets others run, and checks it is still there.
static void writer(void* argument)
{
	uint32_t k = (uint32_t) argument, id = this_core_id(), round, context;
	volatile uint32_t* page = (volatile uint32_t*) VA(id);
	uint32_t good = 1, in_context = 1;
	if (k == 2)
		mmu_set_context(3);
	context = mmu_context();
	if (context != k + 1)
		in_context = 0;
	for (round = 0; round < ROUNDS; round++)
	{
		*page = mark(context, round);
#ifndef PREEMPT
		thread_yield();
#else
		{
			volatile int spin;
			for (spin = 0; spin < 20; spin++) ;
		}
#endif
		if (*page != mark(context, round))
			good = 0;
		if (mmu_context() != context)
			in_context = 0;
	}
	seen_ok[id][k] = good;
	context_ok[id][k] = in_context;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k, round, main_good = 1;
	volatile uint32_t* page = (volatile uint32_t*) VA(id);

	if (id == 0)
	{
		build_tables();
		__ajit_store_word_mmu_bypass__(1, TABLES_READY);
	}
	while (__ajit_load_word_mmu_bypass__(TABLES_READY) != 1)
		;
	store_word_mmureg(make_ptd(context_table), MMU_REG_CTX_TBL_PTR);
	store_word_mmureg(0, MMU_REG_CONTEXT);
	store_word_mmureg(MMU_CONTROL_E_BIT, MMU_REG_CONTROL);

	threads_start_on_this_core();
	thread_create_in_mmu_context(&threads[id][0], thread_stack(0), THREAD_STACK_BYTES, writer, (void*) 0, 1);
	thread_create_in_mmu_context(&threads[id][1], thread_stack(1), THREAD_STACK_BYTES, writer, (void*) 1, 2);
	thread_create(&threads[id][2], thread_stack(2), THREAD_STACK_BYTES, writer, (void*) 2);
#ifdef PREEMPT
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);
#endif

	for (round = 0; round < ROUNDS / 2; round++)
	{
		*page = mark(0, round);
		thread_yield();
		if (*page != mark(0, round))
			main_good = 0;
	}
	for (k = 0; k < 3; k++)
		thread_join(&threads[id][k]);

	if (main_good && seen_ok[id][0] && seen_ok[id][1] && seen_ok[id][2]) ok |= 1 << 0;
	if (read_shared(FRAME(0, id)) == mark(0, ROUNDS / 2 - 1) && read_shared(FRAME(1, id)) == mark(1, ROUNDS - 1)
	    && read_shared(FRAME(2, id)) == mark(2, ROUNDS - 1) && read_shared(FRAME(3, id)) == mark(3, ROUNDS - 1))
		ok |= 1 << 1;
	if (context_ok[id][0] && context_ok[id][1] && mmu_context() == 0) ok |= 1 << 2;
	if (context_ok[id][2]) ok |= 1 << 3;
#ifdef PREEMPT
	if (threads_cores[id].preemptions > 3) ok |= 1 << 4;
	sync_cores();
	if (id == 0)
		threads_stop_preemption();
#endif

	report_and_halt(ok, CHECKS);
	return 0;
}
