// shootdown_while_others_wait.c
//
// One thread moves a page with a TLB shootdown while every other thread is waiting inside the
// OpenMP runtime. Each wait must still let the interrupt in, or the shootdown would report a core
// that did not answer, and the waiting thread could go on using the old translation.
//
// After each shootdown, every thread must read the new value through the page.
//   0. the others are idle, between regions
//   1. the others wait at a barrier
//   2. the others wait for `critical`, held by the thread doing the shootdown
//   3. the others wait for an OpenMP lock, held the same way
//   4. the others wait in `ordered` for the thread doing the shootdown
//   5. the others wait to enter a work-share, a whole ring ahead of the thread doing the shootdown
//   6. the shootdown takes away write permission, and every thread's next store faults
#include "../openmp_mmu_common.h"

#define RING_AHEAD (OMP_RING_SLOTS + 1)

static unsigned int frames[2][1024] __attribute__((aligned(4096)));
static volatile uint32_t arrived;
static volatile uint32_t lock_is_held;
static omp_lock_t lock;
static uint32_t version;
static omp_lock_t arrived_lock;

static void say_arrived(void)
{
	omp_set_lock(&arrived_lock);
	arrived = read_shared(&arrived) + 1;
	omp_unset_lock(&arrived_lock);
}

// Waits until the others have arrived, and gives them time to get into what they are waiting in.
static void wait_for_the_others(void)
{
	int i;
	while (read_shared(&arrived) != (uint32_t) omp_get_num_threads() - 1)
		;
	for (i = 0; i < 2000; i++)
		(void) read_shared(&arrived);
}

// Moves the page to the other physical page, with a new value. Returns 1 if every core answered.
static int move_page(void)
{
	void* next;
	version++;
	next = frames[version & 1];
	__ajit_store_word_mmu_bypass__(version, (uint32_t) next);
	write_pte(0, WINDOW_VA(0), next, ACC_RWX_RWX);
	return tlb_shootdown_page(WINDOW_VA(0), 0, omp_get_num_procs()) == 0;
}

// Returns 1 if every thread reads the value the page now has.
static int every_thread_sees_the_page(void)
{
	volatile int right = 1;
	uint32_t expected = version;
#pragma omp parallel
	if (*(volatile uint32_t*) WINDOW_VA(0) != expected)
		right = 0;
	return right;
}

static void read_page_on_every_thread(void)
{
#pragma omp parallel
	(void) *(volatile uint32_t*) WINDOW_VA(0);
}

int main(void)
{
	unsigned ok = 0;
	volatile int answered;
	int i;

	build_context(0);
	map_page(0, WINDOW_VA(0), frames[0], ACC_RWX_RWX);
	omp_init_lock(&lock);
	omp_init_lock(&arrived_lock);
	start_mmu_on_every_core(0, 1);

	// 0. Between regions
	read_page_on_every_thread();
	answered = move_page();
	if (answered && every_thread_sees_the_page())
		ok |= 1 << 0;

	// 1. At a barrier
	read_page_on_every_thread();
	arrived = 0;
#pragma omp parallel
	{
		if (omp_get_thread_num() == 0)
		{
			wait_for_the_others();
			answered = move_page();
		}
		else
			say_arrived();
#pragma omp barrier
	}
	if (answered && every_thread_sees_the_page())
		ok |= 1 << 1;

	// 2. For `critical`
	read_page_on_every_thread();
	arrived = 0;
	lock_is_held = 0;
#pragma omp parallel
	{
		if (omp_get_thread_num() == 0)
		{
#pragma omp critical
			{
				lock_is_held = 1;
				wait_for_the_others();
				answered = move_page();
			}
		}
		else
		{
			while (read_shared(&lock_is_held) == 0)
				;
			say_arrived();
#pragma omp critical
			(void) 0;
		}
	}
	if (answered && every_thread_sees_the_page())
		ok |= 1 << 2;

	// 3. For a lock
	read_page_on_every_thread();
	arrived = 0;
	lock_is_held = 0;
#pragma omp parallel
	{
		if (omp_get_thread_num() == 0)
		{
			omp_set_lock(&lock);
			lock_is_held = 1;
			wait_for_the_others();
			answered = move_page();
			omp_unset_lock(&lock);
		}
		else
		{
			while (read_shared(&lock_is_held) == 0)
				;
			say_arrived();
			omp_set_lock(&lock);
			omp_unset_lock(&lock);
		}
	}
	if (answered && every_thread_sees_the_page())
		ok |= 1 << 3;

	// 4. In `ordered`. With one iteration each, thread 0 has the first turn.
	read_page_on_every_thread();
	arrived = 0;
#pragma omp parallel for ordered schedule(static, 1)
	for (i = 0; i < omp_get_num_threads(); i++)
	{
		if (i != 0)
			say_arrived();
#pragma omp ordered
		if (i == 0)
		{
			wait_for_the_others();
			answered = move_page();
		}
	}
	if (answered && every_thread_sees_the_page())
		ok |= 1 << 4;

	// 5. To enter a work-share. The others go through `single nowait`s until they are a whole ring
	// of work-shares ahead of thread 0, which has entered none.
	read_page_on_every_thread();
	arrived = 0;
#pragma omp parallel private(i)
	{
		if (omp_get_thread_num() == 0)
		{
			wait_for_the_others();
			answered = move_page();
		}
		else
			say_arrived();
		for (i = 0; i < RING_AHEAD; i++)
		{
#pragma omp single nowait
			(void) 0;
		}
	}
	if (answered && every_thread_sees_the_page())
		ok |= 1 << 5;

	// 6. Write permission taken away. The NF bit lets a thread read the fault status register
	// instead of taking a trap.
	{
		volatile int faulted = 1, unchanged = 1;
		volatile uint32_t* page = (volatile uint32_t*) WINDOW_VA(0);

#pragma omp parallel
		{
			store_word_mmureg(MMU_CONTROL_E_BIT | MMU_CONTROL_NF_BIT, MMU_REG_CONTROL);
			*(page + 1) = 0x10 + omp_get_thread_num();
		}
		write_pte(0, WINDOW_VA(0), frames[version & 1], ACC_RO_RO);
		answered = tlb_shootdown_page(WINDOW_VA(0), 0, omp_get_num_procs()) == 0;
#pragma omp parallel
		{
			uint32_t fsr;
			(void) load_word_mmureg(MMU_REG_FAULT_STATUS);
			*(page + 2) = 0x77;
			fsr = load_word_mmureg(MMU_REG_FAULT_STATUS);
			if (FSR_FT(fsr) != FT_PROTECTION_ERROR)
				faulted = 0;
		}
		if (read_shared(&frames[version & 1][2]) == 0x77)
			unchanged = 0;
		if (answered && faulted && unchanged)
			ok |= 1 << 6;
	}

	report(ok, 7);
	return 0;
}
