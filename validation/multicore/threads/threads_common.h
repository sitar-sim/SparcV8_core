// threads_common.h
//
// Shared by the tests in validation/multicore/threads/, which test the threads library of
// compiler/sparc_common_routines/multicore_threads.h.
//
// The threads' stacks come from thread_stack_of_this_core(), in each core's own stack region.

#ifndef THREADS_COMMON_H
#define THREADS_COMMON_H

#include "../multicore_common.h"
#include "multicore_threads.h"

#define THREAD_STACK_BYTES 0x2000u

static inline void* thread_stack(uint32_t k)
{
	return thread_stack_of_this_core(k, THREAD_STACK_BYTES);
}

static inline uint32_t read_psr(void)
{
	uint32_t psr;
	__asm__ __volatile__("rd %%psr, %0" : "=r"(psr));
	return psr;
}

// Each reads and writes the PSR in one asm statement, so the window pointer it writes back is
// the one it read. At -O0 a separate function to read the PSR runs in a window of its own.
static inline void fpu_on(void)
{
	uint32_t psr;
	__asm__ __volatile__("rd %%psr, %0\n\tor %0, %1, %0\n\twr %0, %%psr\n\tnop\n\tnop\n\tnop"
	                     : "=&r"(psr) : "r"(PSR_EF_BIT) : "memory");
}

static inline void fpu_off(void)
{
	uint32_t psr;
	__asm__ __volatile__("rd %%psr, %0\n\tandn %0, %1, %0\n\twr %0, %%psr\n\tnop\n\tnop\n\tnop"
	                     : "=&r"(psr) : "r"(PSR_EF_BIT) : "memory");
}

static barrier_t threads_test_barrier;

static inline void sync_cores(void)
{
	barrier_wait(&threads_test_barrier, NUM_CORES);
}

#endif
