// sync_mix.c
//
// A long run of random use of multicore_sync.h and IPIs, without OpenMP. All cores work out the same
// random sequence from SOAK_SEED, and meet at a barrier before and after each round. So a failure can
// be run again exactly. Each core also waits for a time of its own, so the cores arrive in different
// orders.
//
// In the suite this runs for a few rounds. validation/multicore/soak/run_soak.py builds it with larger
// SOAK_ROUNDS and other seeds, and runs it on many schedules.
//
// Every core checks:
//   0. a counter under a mutex using LDSTUB
//   1. a counter under a mutex using SWAP
//   2. a counter under a ticket lock
//   3. atomic_fetch_and_add gives every core different values
//   4. a semaphore never lets more than its limit in at once
//   5. a barrier holds every core until all have arrived
//   6. IPIs to the next core all arrive, each with its sender's number
#include "../../multicore_common.h"
#include "multicore_platform.h"

#ifndef SOAK_ROUNDS
#define SOAK_ROUNDS 28
#endif
#ifndef SOAK_SEED
#define SOAK_SEED 1
#endif

#define KINDS      7
#define MAX_COUNT  20

static volatile uint8_t  ldstub_lock;
static volatile uint32_t swap_lock;
static ticket_lock_t     ticket;
static atomic_counter_t  fetch_counter;
static semaphore_t       semaphore;
static barrier_t         barrier;
static volatile uint32_t counter;
static volatile uint32_t inside;
static volatile uint32_t most_inside;
static volatile uint8_t  inside_lock;
static volatile uint32_t arrivals;
static volatile uint32_t values_seen[NUM_CORES * MAX_COUNT];
static volatile uint32_t ipis_taken[NUM_CORES];
static volatile uint32_t ipis_wrong[NUM_CORES];

static inline void sync_cores(void)
{
	barrier_wait(&barrier, NUM_CORES);
}

static uint32_t next_random(uint32_t x)
{
	x ^= x << 13;
	x ^= x >> 17;
	x ^= x << 5;
	return x;
}

static void delay(uint32_t x)
{
	volatile uint32_t count = ((x ^ (x >> 11)) * (this_core_id() + 1)) & 63;
	while (count > 0)
		count = count - 1;
}

static void ipi_handler(void)
{
	uint32_t id = this_core_id(), source;
	uint32_t named = (uint32_t) ipi_receive(&source);
	if (named != source)
		ipis_wrong[id] = read_shared(&ipis_wrong[id]) + 1;
	ipis_taken[id] = read_shared(&ipis_taken[id]) + 1;
}

// One round, of `count` turns on each core. Returns 0 if a check failed.
static int run_round(uint32_t kind, uint32_t count, uint32_t x)
{
	uint32_t id = this_core_id(), i;
	int right = 1;

	switch (kind)
	{
		case 0:
			if (id == 0) { counter = 0; }
			sync_cores();
			for (i = 0; i < count; i++)
			{
				delay(x + i);
				acquire_mutex_using_ldstub((int) &ldstub_lock);
				counter = read_shared(&counter) + 1;
				release_mutex_using_ldstub((int) &ldstub_lock);
			}
			sync_cores();
			return read_shared(&counter) == NUM_CORES * count;
		case 1:
			if (id == 0) { counter = 0; }
			sync_cores();
			for (i = 0; i < count; i++)
			{
				delay(x + i);
				acquire_mutex_using_swap((int) &swap_lock);
				counter = read_shared(&counter) + 1;
				release_mutex_using_swap((int) &swap_lock);
			}
			sync_cores();
			return read_shared(&counter) == NUM_CORES * count;
		case 2:
			if (id == 0) { counter = 0; }
			sync_cores();
			for (i = 0; i < count; i++)
			{
				delay(x + i);
				ticket_lock_acquire(&ticket);
				counter = read_shared(&counter) + 1;
				ticket_lock_release(&ticket);
			}
			sync_cores();
			return read_shared(&counter) == NUM_CORES * count;
		case 3:
		{
			uint32_t base;
			if (id == 0)
				for (i = 0; i < NUM_CORES * MAX_COUNT; i++)
					values_seen[i] = 0;
			sync_cores();
			base = atomic_counter_read(&fetch_counter);
			sync_cores();
			for (i = 0; i < count; i++)
			{
				uint32_t value;
				delay(x + i);
				value = atomic_fetch_and_add(&fetch_counter, 1) - base;
				if (value >= NUM_CORES * MAX_COUNT)
					right = 0;
				else
				{
					__ajit_store_word_mmu_bypass__(id + 1, (uint32_t) &values_seen[value]);
				}
			}
			sync_cores();
			for (i = 0; i < NUM_CORES * count; i++)
				if (read_shared(&values_seen[i]) == 0)
					right = 0;
			return right;
		}
		case 4:
		{
			uint32_t limit = 1 + (x % NUM_CORES);
			if (id == 0)
			{
				semaphore.count = limit;
				inside = 0;
				most_inside = 0;
			}
			sync_cores();
			for (i = 0; i < count; i++)
			{
				uint32_t now;
				delay(x + i);
				semaphore_wait(&semaphore);
				acquire_mutex_using_ldstub((int) &inside_lock);
				now = read_shared(&inside) + 1;
				inside = now;
				if (now > read_shared(&most_inside))
					most_inside = now;
				release_mutex_using_ldstub((int) &inside_lock);
				delay(x + i + 1);
				acquire_mutex_using_ldstub((int) &inside_lock);
				inside = read_shared(&inside) - 1;
				release_mutex_using_ldstub((int) &inside_lock);
				semaphore_post(&semaphore);
			}
			sync_cores();
			return read_shared(&most_inside) <= limit && read_shared(&inside) == 0;
		}
		case 5:
			if (id == 0) { arrivals = 0; }
			sync_cores();
			for (i = 1; i <= count; i++)
			{
				delay(x + i);
				acquire_mutex_using_ldstub((int) &inside_lock);
				arrivals = read_shared(&arrivals) + 1;
				release_mutex_using_ldstub((int) &inside_lock);
				sync_cores();
				if (read_shared(&arrivals) != NUM_CORES * i)
					right = 0;
				sync_cores();
			}
			return right;
		default:
			if (NUM_CORES == 1)
				return 1;
			if (id == 0)
				for (i = 0; i < NUM_CORES; i++)
				{
					ipis_taken[i] = 0;
					ipis_wrong[i] = 0;
				}
			sync_cores();
			for (i = 0; i < count; i++)
			{
				delay(x + i);
				ipi_send((id + 1) % NUM_CORES, (void*) id);
			}
			for (i = 0; read_shared(&ipis_taken[id]) != count && i < WAIT_LIMIT; i++)
				;
			sync_cores();
			return read_shared(&ipis_taken[id]) == count && read_shared(&ipis_wrong[id]) == 0;
	}
}

int main(void)
{
	uint32_t ok = (1u << KINDS) - 1, round;
	uint32_t x = 2166136261u ^ (SOAK_SEED * 16777619u);

	ipi_start_on_this_core(ipi_handler);
	sync_cores();
	for (round = 0; round < SOAK_ROUNDS; round++)
	{
		uint32_t kind = round % KINDS;
		x = next_random(x);
		if (!run_round(kind, 1 + x % MAX_COUNT, x))
			ok &= ~(1u << kind);
		sync_cores();
	}
	report_and_halt(ok, KINDS);
	return 0;
}
