// openmp_mix.c
//
// A long run of random OpenMP work, to give rare interleavings a chance to happen. Each round picks
// a kind of work in turn, and a team size, schedule, loop length and delays at random, from a
// generator started at SOAK_SEED. So a failure can be run again exactly. Every round checks its own
// results, and a bit of %o1 says that all rounds of one kind were right.
//
// In the suite this runs for a few rounds. validation/multicore/soak/run_soak.py builds it with
// larger SOAK_ROUNDS and other seeds, and runs it on many schedules.
//
//   0. loops with schedule(runtime), counting up or down, with a reduction
//   1. `ordered` loops in which some iterations skip the block
//   2. a chain of `nowait` work-shares, sometimes longer than the work-share ring
//   3. `critical`, named `critical`, `atomic`, locks and nested locks around counters
//   4. barriers, `copyprivate` and threadprivate variables
//   5. nested regions and tasks
//   6. several loops in a row, each working from the results of the one before
//   7. omp_test_lock, and with SOAK_MMU also pages moved with TLB shootdowns while they are read
#ifdef SOAK_MMU
#include "../../openmp_mmu/openmp_mmu_common.h"
#else
#include "../../openmp/openmp_common.h"
#endif

#ifndef SOAK_ROUNDS
#define SOAK_ROUNDS 16
#endif
#ifndef SOAK_SEED
#define SOAK_SEED 1
#endif

#define KINDS     8
#define MAX_LOOP  200
#define MAX_CHAIN 24
#define STAGES    5

static uint32_t generator = 2166136261u ^ (SOAK_SEED * 16777619u);

// xorshift32, on core 0 only, between regions.
static uint32_t next_random(void)
{
	generator ^= generator << 13;
	generator ^= generator >> 17;
	generator ^= generator << 5;
	return generator;
}

static uint32_t random_below(uint32_t n)
{
	return next_random() % n;
}

// A short wait that differs by thread and by round, so that threads arrive in different orders.
static void delay(uint32_t round, uint32_t where)
{
	uint32_t x = (round * 2654435761u) ^ ((omp_get_thread_num() + 1) * 40503u) ^ (where * 97u);
	volatile uint32_t count = (x ^ (x >> 15)) & 63;
	while (count > 0)
		count = count - 1;
}

static volatile int all_right[KINDS];
static volatile int hits[MAX_LOOP];
static volatile int sequence[MAX_LOOP];
static volatile int filled;
static int stage_values[MAX_LOOP];
static int kept;
#pragma omp threadprivate(kept)

static omp_lock_t lock;
static omp_nest_lock_t nest_lock;

static void set_random_schedule(void)
{
	static const omp_sched_t kinds[3] = { omp_sched_static, omp_sched_dynamic, omp_sched_guided };
	omp_sched_t kind = kinds[random_below(3)];
	omp_set_schedule(kind, (kind == omp_sched_static && random_below(2)) ? 0 : 1 + (int) random_below(9));
}

static void loops(uint32_t round, int team)
{
	int length = 1 + random_below(MAX_LOOP), down = random_below(2), i;
	long sum = 0, expected = 0;

	set_random_schedule();
	for (i = 0; i < length; i++)
	{
		hits[i] = 0;
		expected += i * 3;
	}
	if (down)
	{
#pragma omp parallel for num_threads(team) schedule(runtime) reduction(+:sum)
		for (i = length - 1; i >= 0; i--)
		{
			delay(round, i);
			sum += i * 3;
#pragma omp atomic
			hits[i] += 1;
		}
	}
	else
	{
#pragma omp parallel for num_threads(team) schedule(runtime) reduction(+:sum)
		for (i = 0; i < length; i++)
		{
			delay(round, i);
			sum += i * 3;
#pragma omp atomic
			hits[i] += 1;
		}
	}
	if (sum != expected)
		all_right[0] = 0;
	for (i = 0; i < length; i++)
		if (hits[i] != 1)
			all_right[0] = 0;
}

static void ordered_loop(uint32_t round, int team)
{
	int length = 1 + random_below(MAX_LOOP), skip_every = 1 + random_below(6), i, count = 0;

	set_random_schedule();
	filled = 0;
#pragma omp parallel for ordered num_threads(team) schedule(runtime)
	for (i = 0; i < length; i++)
	{
		delay(round, i);
		if (i % skip_every != 0)
		{
#pragma omp ordered
			sequence[filled++] = i;
		}
		delay(round, i + 1);
	}
	for (i = 0; i < length; i++)
		if (i % skip_every != 0)
			if (sequence[count++] != i)
				all_right[1] = 0;
	if (filled != count)
		all_right[1] = 0;
}

static void chain_of_work_shares(uint32_t round, int team)
{
	int chain = 1 + random_below(MAX_CHAIN), length = 1 + random_below(40), link;
	volatile int singles = 0, loop_runs = 0, sections_run = 0;

	set_random_schedule();
#pragma omp parallel num_threads(team) private(link)
	{
		for (link = 0; link < chain; link++)
		{
			int i;
			delay(round, link);
			if (link % 3 == 0)
			{
#pragma omp single nowait
				{
#pragma omp atomic
					singles += 1;
				}
			}
			else if (link % 3 == 1)
			{
#pragma omp for schedule(runtime) nowait
				for (i = 0; i < length; i++)
				{
#pragma omp atomic
					loop_runs += 1;
				}
			}
			else
			{
#pragma omp sections nowait
				{
#pragma omp section
					{
#pragma omp atomic
						sections_run += 1;
					}
#pragma omp section
					{
#pragma omp atomic
						sections_run += 1;
					}
				}
			}
		}
	}
	if (singles != (chain + 2) / 3 || loop_runs != ((chain + 1) / 3) * length || sections_run != (chain / 3) * 2)
		all_right[2] = 0;
}

static void counters(uint32_t round, int team)
{
	int rounds = 1 + random_below(30);
	volatile int plain = 0, named = 0, atomic = 0, locked = 0, nested = 0;

#pragma omp parallel num_threads(team)
	{
		int r;
		for (r = 0; r < rounds; r++)
		{
			delay(round, r);
#pragma omp critical
			plain = plain + 1;
#pragma omp critical (soak_named)
			named = named + 1;
#pragma omp atomic
			atomic += 1;
			omp_set_lock(&lock);
			locked = locked + 1;
			omp_unset_lock(&lock);
			omp_set_nest_lock(&nest_lock);
			omp_set_nest_lock(&nest_lock);
			nested = nested + 1;
			omp_unset_nest_lock(&nest_lock);
			omp_unset_nest_lock(&nest_lock);
		}
	}
	if (plain != team * rounds || named != team * rounds || atomic != team * rounds
	    || locked != team * rounds || nested != team * rounds)
		all_right[3] = 0;
}

static void barriers(uint32_t round, int team)
{
	int phases = 1 + random_below(8);
	volatile int arrived = 0;

#pragma omp parallel num_threads(team)
	{
		int p, value;
		kept = 0x1000 * (int) (round & 0xff) + omp_get_thread_num();
		for (p = 1; p <= phases; p++)
		{
			delay(round, p);
#pragma omp atomic
			arrived += 1;
#pragma omp barrier
#pragma omp flush
			if (arrived < p * team)
				all_right[4] = 0;
#pragma omp barrier
#pragma omp single copyprivate(value)
			value = 0x55 + p;
			if (value != 0x55 + p)
				all_right[4] = 0;
		}
	}
#pragma omp parallel num_threads(team)
	if (kept != 0x1000 * (int) (round & 0xff) + omp_get_thread_num())
		all_right[4] = 0;
}

static int fibonacci(int n)
{
	int a, b;
	if (n < 2)
		return n;
#pragma omp task shared(a) firstprivate(n)
	a = fibonacci(n - 1);
#pragma omp task shared(b) firstprivate(n)
	b = fibonacci(n - 2);
#pragma omp taskwait
	return a + b;
}

static void nesting_and_tasks(uint32_t round, int team)
{
	static const int answers[8] = { 0, 1, 1, 2, 3, 5, 8, 13 };
	int n = random_below(8);

	(void) round;
#pragma omp parallel num_threads(team)
	{
		int outer_number = omp_get_thread_num();
#pragma omp parallel
		{
			if (omp_get_level() != 2 || omp_get_num_threads() != 1 || omp_get_thread_num() != 0)
				all_right[5] = 0;
		}
		if (omp_get_thread_num() != outer_number || omp_get_level() != 1)
			all_right[5] = 0;
		if (fibonacci(n) != answers[n])
			all_right[5] = 0;
	}
}

static void loops_in_a_row(uint32_t round, int team)
{
	int length = 1 + random_below(MAX_LOOP), stage, i;
	static int expected[MAX_LOOP];

	set_random_schedule();
	for (i = 0; i < length; i++)
	{
		stage_values[i] = i;
		expected[i] = i;
	}
	for (stage = 0; stage < STAGES; stage++)
	{
#pragma omp parallel for num_threads(team) schedule(runtime)
		for (i = 0; i < length; i++)
		{
			delay(round, i);
			stage_values[i] = stage_values[i] * 3 + stage;
		}
		for (i = 0; i < length; i++)
			expected[i] = expected[i] * 3 + stage;
	}
	for (i = 0; i < length; i++)
		if (read_shared((volatile uint32_t*) &stage_values[i]) != (uint32_t) expected[i])
			all_right[6] = 0;
}

static void test_locks(uint32_t round, int team)
{
	int attempts = 1 + random_below(40);
	volatile int succeeded = 0, counted = 0;

#pragma omp parallel num_threads(team)
	{
		int a;
		for (a = 0; a < attempts; a++)
		{
			delay(round, a);
			if (omp_test_lock(&lock))
			{
				counted = counted + 1;
				omp_unset_lock(&lock);
#pragma omp atomic
				succeeded += 1;
			}
		}
	}
	if (counted != succeeded)
		all_right[7] = 0;
}

#ifdef SOAK_MMU

#define MOVING_PAGES 3

static unsigned int frames[MOVING_PAGES][2][1024] __attribute__((aligned(4096)));
static omp_lock_t page_locks[MOVING_PAGES];
static volatile uint32_t versions[MOVING_PAGES];
static volatile uint32_t published[MOVING_PAGES];

static void move_page(int p)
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
		all_right[7] = 0;
	published[p] = version;
	omp_unset_lock(&page_locks[p]);
}

// A thread that has read a page's published version must then read that version or a later one
// through the page. A stale translation leads to the old physical page, with an older version.
static void moving_pages(uint32_t round, int team)
{
	int length = 20 + random_below(60), move_every = 3 + random_below(8), i;

	set_random_schedule();
#pragma omp parallel for num_threads(team) schedule(runtime)
	for (i = 0; i < length; i++)
	{
		int page = (i * 5) % MOVING_PAGES;
		delay(round, i);
		if (i % move_every == 0)
			move_page(page);
		else
		{
			uint32_t at_least = read_shared(&published[page]);
			if (*(volatile uint32_t*) WINDOW_VA(page) < at_least)
				all_right[7] = 0;
		}
	}
}

#endif

int main(void)
{
	unsigned ok = 0;
	uint32_t round;
	int kind, procs = omp_get_num_procs();

	for (kind = 0; kind < KINDS; kind++)
		all_right[kind] = 1;
	omp_init_lock(&lock);
	omp_init_nest_lock(&nest_lock);

#ifdef SOAK_MMU
	{
		int p;
		build_context(0);
		for (p = 0; p < MOVING_PAGES; p++)
		{
			map_page(0, WINDOW_VA(p), frames[p][0], ACC_RWX_RWX);
			omp_init_lock(&page_locks[p]);
		}
		start_mmu_on_every_core(0, 1);
	}
#endif

	for (round = 0; round < SOAK_ROUNDS; round++)
	{
		int team = 1 + random_below(procs);
		switch (round % KINDS)
		{
			case 0: loops(round, team); break;
			case 1: ordered_loop(round, team); break;
			case 2: chain_of_work_shares(round, team); break;
			case 3: counters(round, team); break;
			case 4: barriers(round, team); break;
			case 5: nesting_and_tasks(round, team); break;
			case 6: loops_in_a_row(round, team); break;
			default:
				test_locks(round, team);
#ifdef SOAK_MMU
				moving_pages(round, team);
#endif
				break;
		}
	}

	for (kind = 0; kind < KINDS; kind++)
		if (all_right[kind])
			ok |= 1u << kind;
	report(ok, KINDS);
	return 0;
}
