// handler_takes_the_same_lock.c
//
// A handler and the code it interrupts take the same lock. If a core held that lock with
// interrupts on, a handler could interrupt it and wait for ever for a lock its own core holds.
// So platform_lock() holds interrupts off, and an IPI that arrives during a hold is taken after
// the release.
//
// Each core holds the lock for a long stay, so an IPI usually arrives during one, and then sends
// an IPI to the next core. Both the program and the handler add to one count under the lock. The
// run cannot finish if a core ever waits on itself.
//
// Every core checks:
//   0. it took all it was sent, within the wait limit
//   1. the count lost no update, so the lock kept its holders apart
#include "../../multicore_common.h"
#include "multicore_platform.h"

#define ROUNDS 30
#define STAY   60

static volatile uint8_t shared_lock;
static volatile uint32_t count;
static volatile uint32_t taken[NUM_CORES];
static barrier_t barrier;

static void add_one_under_the_lock(uint32_t stay)
{
	uint32_t level = platform_lock(&shared_lock), value = read_shared(&count), i;
	for (i = 0; i < stay; i++)
		__asm__ __volatile__("nop");
	count = value + 1;
	platform_unlock(&shared_lock, level);
}

static void handler(void)
{
	uint32_t id = this_core_id();
	ipi_receive(0);
	add_one_under_the_lock(0);
	__ajit_store_word_mmu_bypass__(read_shared(&taken[id]) + 1, (uint32_t) &taken[id]);
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), round, polls;

	ipi_start_on_this_core(handler);
	barrier_wait(&barrier, NUM_CORES);

	for (round = 0; round < ROUNDS; round++)
	{
		add_one_under_the_lock(STAY);
		ipi_send((id + 1) % NUM_CORES, 0);
	}

	for (polls = 0; read_shared(&taken[id]) < ROUNDS && polls < WAIT_LIMIT; polls++)
		;
	if (read_shared(&taken[id]) == ROUNDS) ok |= 1 << 0;
	barrier_wait(&barrier, NUM_CORES);

	if (read_shared(&count) == 2 * NUM_CORES * ROUNDS) ok |= 1 << 1;
	report_and_halt(ok, 2);
	return 0;
}
