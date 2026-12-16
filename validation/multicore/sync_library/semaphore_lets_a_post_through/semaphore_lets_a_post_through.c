// semaphore_lets_a_post_through.c
//
// Every core takes and returns the only resource, over and over, with a delay that changes each
// time. So most of the time three cores are waiting while the fourth needs the guard to return the
// resource. Waiters that kept taking the guard could keep it out for ever, on a schedule that runs
// the cores in lock step, so this test matters most on those (SPARC_SCHEDULE=rr:2 and the like).
//
// Every core checks:
//   0. every core finished all its turns
//   1. no two cores ever held the resource at once
#include "../../multicore_common.h"
#include "multicore_sync.h"

#define TURNS 150

static semaphore_t semaphore = SEMAPHORE_INITIALIZER(1);
static volatile uint32_t holders;
static volatile uint32_t finished;
static volatile uint32_t two_at_once;
static volatile uint8_t finished_lock;
static barrier_t barrier;

static void delay(uint32_t n)
{
	volatile uint32_t count = n;
	while (count > 0)
		count = count - 1;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), turn;

	barrier_wait(&barrier, NUM_CORES);
	for (turn = 0; turn < TURNS; turn++)
	{
		semaphore_wait(&semaphore);
		if (read_shared(&holders) != 0)
			two_at_once = 1;
		holders = 1;
		delay((turn * (id + 3)) % 17);
		holders = 0;
		semaphore_post(&semaphore);
		delay((turn * (id + 5)) % 11);
	}
	acquire_mutex_using_ldstub((int) &finished_lock);
	finished = read_shared(&finished) + 1;
	release_mutex_using_ldstub((int) &finished_lock);
	barrier_wait(&barrier, NUM_CORES);

	if (read_shared(&finished) == NUM_CORES) ok |= 1 << 0;
	if (read_shared(&two_at_once) == 0) ok |= 1 << 1;
	report_and_halt(ok, 2);
	return 0;
}
