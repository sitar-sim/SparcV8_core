// openmp_mmu_common.h
//
// Shared by the tests in validation/multicore/openmp_mmu/, which run OpenMP programs with the
// MMU on, so that everything a program touches is cached.
//
// The startup files leave the MMU off, and only core 0 runs a program's main(). So core 0 builds
// the page tables, and then every core turns on its own MMU inside a parallel region. The code,
// the data and the stacks are identity-mapped and cacheable, as omp.h requires. A test can map
// further pages in a window at TEST_VA_BASE.

#ifndef OPENMP_MMU_COMMON_H
#define OPENMP_MMU_COMMON_H

#include <omp.h>
#include "multicore_platform.h"
#include "../../sparc_core/c/mmu/mmu_common.h"
#include "../openmp/openmp_common.h"

#define MMU_CONTEXTS 4

// What core 0 reports in %o0 if a core's MMU did not come on, so that a test cannot pass without
// having run the way it claims to.
#define OPENMP_MMU_NOT_ON 0xBAD0AA01u

static unsigned int context_table[256]         __attribute__((aligned(1024)));
static unsigned int l1_tables[MMU_CONTEXTS][256] __attribute__((aligned(1024)));
static unsigned int l2_tables[MMU_CONTEXTS][64]  __attribute__((aligned(1024)));
static unsigned int l3_tables[MMU_CONTEXTS][64]  __attribute__((aligned(1024)));

// A virtual address in the window, one page each.
#define WINDOW_VA(page) (TEST_VA_BASE | (0x00010000u + (page) * 0x1000u))

// Call on core 0 before starting the MMUs, once per context a test uses.
static void build_context(uint32_t context)
{
	l2_tables[context][(WINDOW_VA(0) >> 18) & 0x3F] = make_ptd(l3_tables[context]);
	setup_safe_l1_table(l1_tables[context], make_ptd(l2_tables[context]));
	context_table[context] = make_ptd(l1_tables[context]);
}

static void map_page(uint32_t context, uint32_t va, void* physical, uint32_t acc)
{
	l3_tables[context][(va >> 12) & 0x3F] = make_pte((unsigned int) physical, acc, 1);
}

// Changes a page table entry while the MMUs are on, straight in memory.
static void write_pte(uint32_t context, uint32_t va, void* physical, uint32_t acc)
{
	__ajit_store_word_mmu_bypass__(make_pte((unsigned int) physical, acc, 1),
	                               (uint32_t) &l3_tables[context][(va >> 12) & 0x3F]);
}

// A page table entry as the MMUs have left it, with their R and M bits.
static uint32_t read_pte(uint32_t context, uint32_t va)
{
	return read_shared((volatile uint32_t*) &l3_tables[context][(va >> 12) & 0x3F]);
}

// Turns on every running core's MMU, each in the context that context_of_core gives, or context 0
// if it is null. With shootdown set, every core also gets ready to answer TLB shootdowns.
static void start_mmu_on_every_core(const uint32_t* context_of_core, int shootdown)
{
	volatile int all_on = 1;
	if (!context_of_core)
		build_context(0);

#pragma omp parallel num_threads(omp_get_num_procs())
	{
		store_word_mmureg(make_ptd(context_table), MMU_REG_CTX_TBL_PTR);
		store_word_mmureg(context_of_core ? context_of_core[omp_get_thread_num()] : 0, MMU_REG_CONTEXT);
		store_word_mmureg(MMU_CONTROL_E_BIT, MMU_REG_CONTROL);
		if (!(load_word_mmureg(MMU_REG_CONTROL) & MMU_CONTROL_E_BIT))
			all_on = 0;
		if (shootdown)
			tlb_shootdown_start_on_this_core();
	}
	if (!all_on)
		omp_end_program(OPENMP_MMU_NOT_ON, 0);
}

#endif
