// openmp_mix_mmu_on.c
//
// The test ../openmp_mix/openmp_mix.c with the MMU on, and with pages moved by TLB shootdowns.
#define SOAK_MMU 1
#include "../openmp_mix/openmp_mix.c"
