// mmu_context_preempted.c
//
// mmu_context_per_thread.c with preemption: the threads never yield, and switch only when a
// tick preempts them. Read that file for what is checked.

#define PREEMPT
#include "../mmu_context_per_thread/mmu_context_per_thread.c"
