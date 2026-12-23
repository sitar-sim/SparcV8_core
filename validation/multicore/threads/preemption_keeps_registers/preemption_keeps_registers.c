// preemption_keeps_registers.c
//
// A preempted thread gets back every register it had. Each thread fills the integer registers
// a function may use, %y and the condition codes with values of its own, then checks them over
// and over, in assembly, while ticks preempt it and the other threads of its core fill the
// same registers with theirs. The main thread runs the same check.
//
// Every core:
//   0. no thread, and not the main thread, ever saw a register change;
//   1. the threads were preempted, at least twice each on average.

#include "../threads_common.h"

#define THREADS    3
#define TICK       20000
#define ITERATIONS 800

// register_check(seed, iterations): returns 0 if every register held its value throughout,
// else 1. The registers are %g1-%g4, %o0-%o5, %l0-%l7, %i2-%i5, %y, and the condition codes.
// %i0 holds the seed, %i1 the count, %o7 is the scratch register, and %g5-%g7 are left to
// the system, as the SPARC ABI says.
__asm__(
	"	.text\n"
	"	.align 4\n"
	"	.global register_check\n"
	"register_check:\n"
	"	save	%sp, -96, %sp\n"
	"	wr	%i0, 0, %y\n"
	"	add	%i0, 1, %g1\n	add	%i0, 2, %g2\n	add	%i0, 3, %g3\n	add	%i0, 4, %g4\n"
	"	add	%i0, 5, %l0\n	add	%i0, 6, %l1\n	add	%i0, 7, %l2\n	add	%i0, 8, %l3\n"
	"	add	%i0, 9, %l4\n	add	%i0, 10, %l5\n	add	%i0, 11, %l6\n	add	%i0, 12, %l7\n"
	"	add	%i0, 13, %o0\n	add	%i0, 14, %o1\n	add	%i0, 15, %o2\n	add	%i0, 16, %o3\n"
	"	add	%i0, 17, %o4\n	add	%i0, 18, %o5\n"
	"	add	%i0, 19, %i2\n	add	%i0, 20, %i3\n	add	%i0, 21, %i4\n	add	%i0, 22, %i5\n"
	"1:\n"
	"	subcc	%g0, 1, %g0\n"
	"	nop\n	nop\n	nop\n	nop\n	nop\n	nop\n	nop\n	nop\n"
	"	bpos	9f\n"
	"	nop\n"
	"	subcc	%i0, %i0, %g0\n"
	"	nop\n	nop\n	nop\n	nop\n	nop\n	nop\n	nop\n	nop\n"
	"	bne	9f\n"
	"	nop\n"
	"	rd	%y, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%g1, 1, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%g2, 2, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%g3, 3, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%g4, 4, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l0, 5, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l1, 6, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l2, 7, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l3, 8, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l4, 9, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l5, 10, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l6, 11, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%l7, 12, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%o0, 13, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%o1, 14, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%o2, 15, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%o3, 16, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%o4, 17, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%o5, 18, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%i2, 19, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%i3, 20, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%i4, 21, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	sub	%i5, 22, %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	"	subcc	%i1, 1, %i1\n"
	"	bne	1b\n"
	"	nop\n"
	"	ret\n"
	"	restore	%g0, 0, %o0\n"
	"9:\n"
	"	ret\n"
	"	restore	%g0, 1, %o0\n");

uint32_t register_check(uint32_t seed, uint32_t iterations);

static thread_t threads[NUM_CORES][THREADS];
static volatile uint32_t failures[NUM_CORES];

static void checker(void* argument)
{
	uint32_t k = (uint32_t) argument, id = this_core_id();
	if (register_check(0x10000000u * (k + 1) + 0x1000u * id, ITERATIONS) != 0)
		failures[id]++;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k;

	threads_start_on_this_core();
	for (k = 0; k < THREADS; k++)
		thread_create(&threads[id][k], thread_stack(k), THREAD_STACK_BYTES, checker, (void*) k);
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);

	if (register_check(0x70000000u + 0x1000u * id, ITERATIONS) != 0)
		failures[id]++;
	for (k = 0; k < THREADS; k++)
		thread_join(&threads[id][k]);

	if (failures[id] == 0) ok |= 1 << 0;
	if (threads_cores[id].preemptions >= 2 * (THREADS + 1)) ok |= 1 << 1;

	sync_cores();
	if (id == 0)
		threads_stop_preemption();
	report_and_halt(ok, 2);
	return 0;
}
