// shared_data_through_aliases.c
//
// OpenMP's rule for the MMU covers the runtime's own data and its locks, which must be
// identity-mapped. A program's other shared data need not be. Here each thread reaches the same
// physical pages through virtual addresses of its own, and every line is cached under a different
// address on each core.
//
//   0. a dynamic loop's writes through one thread's address are seen through every other's
//   1. a reduction over those words gets the right sum
//   2. `critical` protects a counter reached through different addresses
//   3. `atomic` does too
//   4. `ordered` keeps a log in order
//   5. threads writing neighbouring words of one line lose nothing
//   6. the MMUs set the R and M bits of exactly the pages used, in the way they were used
#include "../openmp_mmu_common.h"

#define DATA_PAGES  2
#define WORDS       (DATA_PAGES * 1024)
#define LOOP_WORDS  600
#define COUNTER     (WORDS - 1)
#define ATOMIC      (WORDS - 2)
#define LOG_LENGTH  (WORDS - 3)
#define LOG         (WORDS - 200)
#define NEIGHBOURS  (WORDS - 240)   //a line-aligned group of four words
#define ROUNDS      200

static unsigned int data_pages[DATA_PAGES][1024]  __attribute__((aligned(4096)));
static unsigned int read_only_page[1024]          __attribute__((aligned(4096)));
static unsigned int unused_page[1024]             __attribute__((aligned(4096)));

// The pages of each thread's own view of the data, then one page read but never written, and
// one page never touched.
#define THREAD_VIEW_PAGE(t) ((t) * DATA_PAGES)
#define READ_ONLY_PAGE      (TEAM * DATA_PAGES)
#define UNUSED_PAGE         (READ_ONLY_PAGE + 1)

static volatile unsigned int* my_view(void)
{
	return (volatile unsigned int*) WINDOW_VA(THREAD_VIEW_PAGE(omp_get_thread_num()));
}

int main(void)
{
	unsigned ok = 0;
	int i, t, p, seen_right = 1, log_right = 1, neighbours_right = 1, rm_right = 1;
	unsigned sum = 0, expected_sum = 0;
	int team = omp_get_num_procs();

	build_context(0);
	for (t = 0; t < TEAM; t++)
		for (p = 0; p < DATA_PAGES; p++)
			map_page(0, WINDOW_VA(THREAD_VIEW_PAGE(t) + p), data_pages[p], ACC_RWX_RWX);
	map_page(0, WINDOW_VA(READ_ONLY_PAGE), read_only_page, ACC_RWX_RWX);
	map_page(0, WINDOW_VA(UNUSED_PAGE), unused_page, ACC_RWX_RWX);
	read_only_page[5] = 0x55;
	start_mmu_on_every_core(0, 0);

#pragma omp parallel for schedule(dynamic, 7)
	for (i = 0; i < LOOP_WORDS; i++)
		my_view()[i] = 3 * i + 1;

#pragma omp parallel for schedule(static, 11)
	for (i = 0; i < LOOP_WORDS; i++)
		if (my_view()[i] != 3 * (unsigned) i + 1)
			seen_right = 0;
	if (seen_right)
		ok |= 1 << 0;

	for (i = 0; i < LOOP_WORDS; i++)
		expected_sum += 3 * i + 1;
#pragma omp parallel for reduction(+:sum) schedule(guided)
	for (i = 0; i < LOOP_WORDS; i++)
		sum += my_view()[i];
	if (sum == expected_sum)
		ok |= 1 << 1;

#pragma omp parallel
	{
		volatile unsigned int* view = my_view();
		int r;
		for (r = 0; r < ROUNDS; r++)
		{
#pragma omp critical
			view[COUNTER] = view[COUNTER] + 1;
#pragma omp atomic
			view[ATOMIC] += 2;
		}
	}
	if (read_shared(&data_pages[COUNTER / 1024][COUNTER % 1024]) == (unsigned) team * ROUNDS)
		ok |= 1 << 2;
	if (read_shared(&data_pages[ATOMIC / 1024][ATOMIC % 1024]) == (unsigned) team * ROUNDS * 2)
		ok |= 1 << 3;

#pragma omp parallel for ordered schedule(dynamic, 3)
	for (i = 0; i < 100; i++)
	{
#pragma omp ordered
		{
			volatile unsigned int* view = my_view();
			view[LOG + view[LOG_LENGTH]] = i;
			view[LOG_LENGTH] = view[LOG_LENGTH] + 1;
		}
	}
	if (read_shared(&data_pages[LOG_LENGTH / 1024][LOG_LENGTH % 1024]) != 100)
		log_right = 0;
	for (i = 0; i < 100; i++)
		if (read_shared(&data_pages[(LOG + i) / 1024][(LOG + i) % 1024]) != (unsigned) i)
			log_right = 0;
	if (log_right)
		ok |= 1 << 4;

#pragma omp parallel
	{
		volatile unsigned int* word = my_view() + NEIGHBOURS + omp_get_thread_num();
		int r;
		for (r = 0; r < ROUNDS; r++)
			*word = *word + 1;
	}
	for (t = 0; t < team; t++)
		if (read_shared(&data_pages[(NEIGHBOURS + t) / 1024][(NEIGHBOURS + t) % 1024]) != ROUNDS)
			neighbours_right = 0;
	if (neighbours_right)
		ok |= 1 << 5;

#pragma omp parallel
	if (*(volatile unsigned int*) (WINDOW_VA(READ_ONLY_PAGE) + 5 * 4) != 0x55)
		rm_right = 0;
	for (t = 0; t < team; t++)
	{
		uint32_t pte = read_pte(0, WINDOW_VA(THREAD_VIEW_PAGE(t) + (DATA_PAGES - 1)));
		if (!PTE_R(pte) || !PTE_M(pte))
			rm_right = 0;
	}
	if (!PTE_R(read_pte(0, WINDOW_VA(READ_ONLY_PAGE))) || PTE_M(read_pte(0, WINDOW_VA(READ_ONLY_PAGE))))
		rm_right = 0;
	if (PTE_R(read_pte(0, WINDOW_VA(UNUSED_PAGE))) || PTE_M(read_pte(0, WINDOW_VA(UNUSED_PAGE))))
		rm_right = 0;
	if (rm_right)
		ok |= 1 << 6;

	report(ok, 7);
	return 0;
}
