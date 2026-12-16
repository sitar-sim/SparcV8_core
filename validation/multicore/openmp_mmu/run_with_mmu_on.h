// run_with_mmu_on.h
//
// Runs a test written for the MMU off with the MMU on. A test sets OPENMP_TEST to the path of the
// other test's source, relative to this folder, and includes this file. The other test keeps its
// source and its expected results, so both show that a program behaves the same either way.

#include "openmp_mmu_common.h"

// omp.h has defined main to omp_program_main, for the program's own main().
#undef main
#define main openmp_test_main
#include OPENMP_TEST
#undef main

int omp_program_main(void)
{
	start_mmu_on_every_core(0, 0);
	return openmp_test_main();
}
