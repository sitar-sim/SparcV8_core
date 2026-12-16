// team_of_any_size.c
//
// Every construct with every team size from one up to all the cores, on any number of cores. No
// thread waits for a particular other thread, and each expected value is worked out from the team
// size, so the same test holds on one core and on four.
//
// For every team size:
//   0. the team has that many threads, numbered from 0
//   1. static, dynamic and guided loops each run every iteration once
//   2. `ordered` keeps its order, with static and dynamic schedules
//   3. each section runs once
//   4. `single` runs once, `single nowait` too, far enough to go round the work-share ring
//   5. `copyprivate` reaches every thread
//   6. `critical`, `atomic` and a lock each protect a counter
//   7. reductions get the right answers
//   8. no thread passes a barrier before all have reached it
//   9. a threadprivate variable keeps each thread's value from one region to the next
#include "../openmp_common.h"

#define ITERATIONS 40
#define ROUNDS     20
#define SINGLES    20

static volatile int hits[ITERATIONS];
static volatile int sequence[ITERATIONS];
static volatile int filled;
static int kept;
#pragma omp threadprivate(kept)

static void clear_hits(void)
{
	int i;
	for (i = 0; i < ITERATIONS; i++)
		hits[i] = 0;
}

static int each_hit_once(void)
{
	int i;
	for (i = 0; i < ITERATIONS; i++)
		if (hits[i] != 1)
			return 0;
	return 1;
}

static void hit(int i)
{
#pragma omp atomic
	hits[i] += 1;
}

static int in_order(void)
{
	int i;
	if (filled != ITERATIONS)
		return 0;
	for (i = 0; i < ITERATIONS; i++)
		if (sequence[i] != i)
			return 0;
	return 1;
}

static void check_team(int k, unsigned* ok)
{
	int i;
	unsigned bits = 0;

	{
		volatile unsigned numbers = 0;
		volatile int size_right = 1;
#pragma omp parallel num_threads(k)
		{
			if (omp_get_num_threads() != k)
				size_right = 0;
#pragma omp critical
			numbers |= 1u << omp_get_thread_num();
		}
		if (size_right && numbers == (1u << k) - 1)
			bits |= 1 << 0;
	}

	{
		int right = 1;
		clear_hits();
#pragma omp parallel for num_threads(k) schedule(static)
		for (i = 0; i < ITERATIONS; i++)
			hit(i);
		right = right && each_hit_once();
		clear_hits();
#pragma omp parallel for num_threads(k) schedule(static, 3)
		for (i = 0; i < ITERATIONS; i++)
			hit(i);
		right = right && each_hit_once();
		clear_hits();
#pragma omp parallel for num_threads(k) schedule(dynamic, 2)
		for (i = 0; i < ITERATIONS; i++)
			hit(i);
		right = right && each_hit_once();
		clear_hits();
#pragma omp parallel for num_threads(k) schedule(guided)
		for (i = 0; i < ITERATIONS; i++)
			hit(i);
		right = right && each_hit_once();
		if (right)
			bits |= 1 << 1;
	}

	{
		int right = 1;
		filled = 0;
#pragma omp parallel for ordered num_threads(k) schedule(static, 2)
		for (i = 0; i < ITERATIONS; i++)
		{
#pragma omp ordered
			sequence[filled++] = i;
		}
		right = right && in_order();
		filled = 0;
#pragma omp parallel for ordered num_threads(k) schedule(dynamic)
		for (i = 0; i < ITERATIONS; i++)
		{
#pragma omp ordered
			sequence[filled++] = i;
		}
		right = right && in_order();
		if (right)
			bits |= 1 << 2;
	}

	{
		volatile int a = 0, b = 0, c = 0;
#pragma omp parallel sections num_threads(k)
		{
#pragma omp section
			{
#pragma omp atomic
				a += 1;
			}
#pragma omp section
			{
#pragma omp atomic
				b += 1;
			}
#pragma omp section
			{
#pragma omp atomic
				c += 1;
			}
		}
		if (a == 1 && b == 1 && c == 1)
			bits |= 1 << 3;
	}

	{
		volatile int once = 0, many = 0;
#pragma omp parallel num_threads(k)
		{
			int s;
#pragma omp single
			{
#pragma omp atomic
				once += 1;
			}
			for (s = 0; s < SINGLES; s++)
			{
#pragma omp single nowait
				{
#pragma omp atomic
					many += 1;
				}
			}
		}
		if (once == 1 && many == SINGLES)
			bits |= 1 << 4;
	}

	{
		volatile int right = 1;
#pragma omp parallel num_threads(k)
		{
			int value;
#pragma omp single copyprivate(value)
			value = 0x1234 + k;
			if (value != 0x1234 + k)
				right = 0;
		}
		if (right)
			bits |= 1 << 5;
	}

	{
		volatile int by_critical = 0, by_atomic = 0, by_lock = 0;
		omp_lock_t lock;
		omp_init_lock(&lock);
#pragma omp parallel num_threads(k)
		{
			int r;
			for (r = 0; r < ROUNDS; r++)
			{
#pragma omp critical
				by_critical = by_critical + 1;
#pragma omp atomic
				by_atomic += 1;
				omp_set_lock(&lock);
				by_lock = by_lock + 1;
				omp_unset_lock(&lock);
			}
		}
		omp_destroy_lock(&lock);
		if (by_critical == k * ROUNDS && by_atomic == k * ROUNDS && by_lock == k * ROUNDS)
			bits |= 1 << 6;
	}

	{
		int plus = 0, product = 1, any = 0;
#pragma omp parallel num_threads(k) reduction(+:plus) reduction(*:product) reduction(|:any)
		{
			plus += omp_get_thread_num() + 1;
			product *= 2;
			any |= 1 << omp_get_thread_num();
		}
		if (plus == k * (k + 1) / 2 && product == 1 << k && any == (1 << k) - 1)
			bits |= 1 << 7;
	}

	{
		volatile int arrived = 0, right = 1;
#pragma omp parallel num_threads(k)
		{
			int r;
			for (r = 1; r <= ROUNDS; r++)
			{
#pragma omp atomic
				arrived += 1;
#pragma omp barrier
#pragma omp flush
				if (arrived < r * k)
					right = 0;
#pragma omp barrier
			}
		}
		if (right && arrived == ROUNDS * k)
			bits |= 1 << 8;
	}

	{
		volatile int right = 1;
#pragma omp parallel num_threads(k)
		kept = 0x100 * k + omp_get_thread_num();
#pragma omp parallel num_threads(k)
		if (kept != 0x100 * k + omp_get_thread_num())
			right = 0;
		if (right)
			bits |= 1 << 9;
	}

	*ok &= bits;
}

int main(void)
{
	unsigned ok = (1u << 10) - 1;
	int k;

	omp_set_dynamic(0);
	for (k = 1; k <= TEAM; k++)
		check_team(k, &ok);
	report(ok, 10);
	return 0;
}
