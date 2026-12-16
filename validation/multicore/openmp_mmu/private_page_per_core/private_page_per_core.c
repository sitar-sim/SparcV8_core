// private_page_per_core.c
//
// Each core runs in a context of its own. One virtual address reaches a different physical page
// in each context, as private memory would in separate processes. Other pages are shared, either
// at one address in every context or at a different address in each.
//
//   0. words a thread writes through the private address reach its own physical page only
//   1. a dynamic loop through the address that is the same in every context reaches shared data
//   2. `critical` protects a counter through an address that differs in each context
//   3. a thread that switches context inside a region reads the next thread's private page, and
//      after switching back it reads its own, while every thread does so at once
#include "../openmp_mmu_common.h"

#define WORDS   256
#define ROUNDS  200
#define PRIVATE_VA    WINDOW_VA(0)
#define SAME_VA       WINDOW_VA(1)
#define DIFFERENT_VA(context) WINDOW_VA(2 + (context))

static unsigned int private_pages[MMU_CONTEXTS][1024] __attribute__((aligned(4096)));
static unsigned int same_va_page[1024]        __attribute__((aligned(4096)));
static unsigned int different_va_page[1024]   __attribute__((aligned(4096)));
static const uint32_t context_of_core[MMU_CONTEXTS] = { 0, 1, 2, 3 };

int main(void)
{
	unsigned ok = 0;
	int c, i, private_right = 1, shared_right = 1, switch_right = 1;
	int team = omp_get_num_procs();
	static volatile int owner[WORDS];

	for (c = 0; c < MMU_CONTEXTS; c++)
	{
		build_context(c);
		map_page(c, PRIVATE_VA, private_pages[c], ACC_RWX_RWX);
		map_page(c, SAME_VA, same_va_page, ACC_RWX_RWX);
		map_page(c, DIFFERENT_VA(c), different_va_page, ACC_RWX_RWX);
	}
	start_mmu_on_every_core(context_of_core, 0);

#pragma omp parallel for schedule(dynamic, 5)
	for (i = 0; i < WORDS; i++)
	{
		((volatile unsigned int*) PRIVATE_VA)[i] = 0x1000 + i;
		owner[i] = omp_get_thread_num();
	}
	for (i = 0; i < WORDS; i++)
		for (c = 0; c < team; c++)
		{
			unsigned expected = (read_shared((volatile uint32_t*) &owner[i]) == (unsigned) c) ? 0x1000u + i : 0;
			if (read_shared(&private_pages[c][i]) != expected)
				private_right = 0;
		}
	if (private_right)
		ok |= 1 << 0;

#pragma omp parallel for schedule(dynamic, 5)
	for (i = 0; i < WORDS; i++)
		((volatile unsigned int*) SAME_VA)[i] = 0x2000 + i;
#pragma omp parallel for schedule(static, 3)
	for (i = 0; i < WORDS; i++)
		if (((volatile unsigned int*) SAME_VA)[i] != 0x2000u + i)
			shared_right = 0;
	if (shared_right)
		ok |= 1 << 1;

#pragma omp parallel
	{
		volatile unsigned int* counter = (volatile unsigned int*) DIFFERENT_VA(omp_get_thread_num());
		int r;
		for (r = 0; r < ROUNDS; r++)
		{
#pragma omp critical
			*counter = *counter + 1;
		}
	}
	if (read_shared(&different_va_page[0]) == (unsigned) team * ROUNDS)
		ok |= 1 << 2;

	// Each thread fills its own page with its number. A store behind the caches would not do
	// here, since a core gets no invalidate for its own write, and could read its old line.
#pragma omp parallel private(i)
	for (i = 0; i < WORDS; i++)
		((volatile unsigned int*) PRIVATE_VA)[i] = 0x3000 + omp_get_thread_num();

#pragma omp parallel
	{
		int me = omp_get_thread_num(), r;
		volatile unsigned int* word = (volatile unsigned int*) PRIVATE_VA;
		for (r = 0; r < ROUNDS; r++)
		{
			unsigned next, mine;
			(void) word[r % WORDS];
			store_word_mmureg((me + 1) % team, MMU_REG_CONTEXT);
			next = word[r % WORDS];
			store_word_mmureg(me, MMU_REG_CONTEXT);
			mine = word[r % WORDS];
			if (next != 0x3000u + (me + 1) % team || mine != 0x3000u + me)
				switch_right = 0;
		}
	}
	if (switch_right)
		ok |= 1 << 3;

	report(ok, 4);
	return 0;
}
