// shootdown_in_dynamic_loop.c
//
// A dynamic loop in which whichever thread takes an iteration may move a page to another physical
// page, with a TLB shootdown, while the others read it. So every core starts shootdowns and is
// interrupted to answer them, at any point in its work, including in the runtime.
//
// Each page holds a version number, and each move raises it. A thread that has read the published
// version of a page, and then reads through the page, must see that version or a later one. A
// stale translation points at the old physical page, which holds an older version.
//
//   0. no thread ever read an older version than the one published
//   1. every core answered every shootdown
//   2. every iteration ran once
//   3. at the end, every thread reads the last version of every page
#include "../openmp_mmu_common.h"

#define PAGES      4
#define ITERATIONS 600
#define MOVE_EVERY 5

static unsigned int frames[PAGES][2][1024] __attribute__((aligned(4096)));
static omp_lock_t   page_locks[PAGES];
static volatile uint32_t versions[PAGES];
static volatile uint32_t published[PAGES];

static void move_page(int p, volatile int* unanswered)
{
	uint32_t version;
	void* next;

	omp_set_lock(&page_locks[p]);
	version = read_shared(&versions[p]) + 1;
	versions[p] = version;
	next = frames[p][version & 1];
	__ajit_store_word_mmu_bypass__(version, (uint32_t) next);
	write_pte(0, WINDOW_VA(p), next, ACC_RWX_RWX);
	if (tlb_shootdown_page(WINDOW_VA(p), 0, omp_get_num_procs()) != 0)
		*unanswered = 1;
	published[p] = version;
	omp_unset_lock(&page_locks[p]);
}

int main(void)
{
	unsigned ok = 0;
	int i, p, count = 0;
	volatile int stale = 0, unanswered = 0, last_right = 1;

	build_context(0);
	for (p = 0; p < PAGES; p++)
	{
		map_page(0, WINDOW_VA(p), frames[p][0], ACC_RWX_RWX);
		omp_init_lock(&page_locks[p]);
	}
	start_mmu_on_every_core(0, 1);

#pragma omp parallel for schedule(dynamic, 3) reduction(+:count)
	for (i = 0; i < ITERATIONS; i++)
	{
		int page = (i * 7) % PAGES;
		count++;
		if (i % MOVE_EVERY == 0)
			move_page(page, &unanswered);
		else
		{
			uint32_t at_least = read_shared(&published[page]);
			if (*(volatile uint32_t*) WINDOW_VA(page) < at_least)
				stale = 1;
		}
	}

	if (!stale)
		ok |= 1 << 0;
	if (!unanswered)
		ok |= 1 << 1;
	if (count == ITERATIONS)
		ok |= 1 << 2;

#pragma omp parallel private(p)
	for (p = 0; p < PAGES; p++)
		if (*(volatile uint32_t*) WINDOW_VA(p) != read_shared(&versions[p]))
			last_right = 0;
	if (last_right)
		ok |= 1 << 3;

	report(ok, 4);
	return 0;
}
