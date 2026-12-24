// threads_mix_coop.c
//
// threads_mix.c without preemption: threads change only where they yield, join or wait for a
// mutex. The work and the checks are those of ../threads_mix/threads_mix.c, except that check 6
// asks for no ticks and no preemptions.

#define THREADS_MIX_NO_PREEMPTION
#include "../threads_mix/threads_mix.c"
