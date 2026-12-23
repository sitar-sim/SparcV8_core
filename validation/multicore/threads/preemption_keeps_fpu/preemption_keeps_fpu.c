// preemption_keeps_fpu.c
//
// A thread preempted in the middle of floating-point code gets back its FPU registers and
// %fsr. On each core two threads with the FPU on fill %f0-%f31 and the rounding mode of %fsr
// with values of their own, and check them over and over while ticks preempt them. A third
// thread, with the FPU off, runs integer code between them, so a switch also goes from a
// thread with the FPU on to one with it off and back.
//
// Every core:
//   0. neither FPU thread ever saw an FPU register or %fsr change;
//   1. the integer thread finished, with the FPU off throughout;
//   2. the threads were preempted, at least twice each on average.

#include "../threads_common.h"

#define TICK       20000
#define ITERATIONS 100

// fpu_check(seed, iterations, scratch): returns 0 if %f0-%f31 and %fsr's rounding mode held
// their values throughout, else 1. scratch is 34 words of the caller's, 8-byte aligned.
__asm__(
	"	.text\n"
	"	.align 4\n"
	"	.global fpu_check\n"
	"fpu_check:\n"
	"	save	%sp, -96, %sp\n"
	"	mov	0, %l0\n"
	"2:\n"
	"	add	%i0, %l0, %l1\n"
	"	sll	%l0, 2, %l2\n"
	"	st	%l1, [%i2 + %l2]\n"
	"	add	%l0, 1, %l0\n"
	"	cmp	%l0, 32\n"
	"	bne	2b\n"
	"	nop\n"
	"	and	%i0, 3, %l3\n"
	"	sll	%l3, 30, %l1\n"
	"	st	%l1, [%i2 + 128]\n"
	"	ld	[%i2 + 128], %fsr\n"
	"	ldd	[%i2 + 0], %f0\n	ldd	[%i2 + 8], %f2\n	ldd	[%i2 + 16], %f4\n	ldd	[%i2 + 24], %f6\n"
	"	ldd	[%i2 + 32], %f8\n	ldd	[%i2 + 40], %f10\n	ldd	[%i2 + 48], %f12\n	ldd	[%i2 + 56], %f14\n"
	"	ldd	[%i2 + 64], %f16\n	ldd	[%i2 + 72], %f18\n	ldd	[%i2 + 80], %f20\n	ldd	[%i2 + 88], %f22\n"
	"	ldd	[%i2 + 96], %f24\n	ldd	[%i2 + 104], %f26\n	ldd	[%i2 + 112], %f28\n	ldd	[%i2 + 120], %f30\n"
	"1:\n"
#define FCHECK(r, k) "	st	%f" #r ", [%i2 + 132]\n	ld	[%i2 + 132], %o7\n	sub	%o7, " #k ", %o7\n	cmp	%o7, %i0\n	bne	9f\n	nop\n"
	FCHECK(0, 0) FCHECK(1, 1) FCHECK(2, 2) FCHECK(3, 3) FCHECK(4, 4) FCHECK(5, 5) FCHECK(6, 6) FCHECK(7, 7)
	FCHECK(8, 8) FCHECK(9, 9) FCHECK(10, 10) FCHECK(11, 11) FCHECK(12, 12) FCHECK(13, 13) FCHECK(14, 14) FCHECK(15, 15)
	FCHECK(16, 16) FCHECK(17, 17) FCHECK(18, 18) FCHECK(19, 19) FCHECK(20, 20) FCHECK(21, 21) FCHECK(22, 22) FCHECK(23, 23)
	FCHECK(24, 24) FCHECK(25, 25) FCHECK(26, 26) FCHECK(27, 27) FCHECK(28, 28) FCHECK(29, 29) FCHECK(30, 30) FCHECK(31, 31)
	"	st	%fsr, [%i2 + 132]\n"
	"	ld	[%i2 + 132], %o7\n"
	"	srl	%o7, 30, %o7\n"
	"	cmp	%o7, %l3\n"
	"	bne	9f\n"
	"	nop\n"
	"	subcc	%i1, 1, %i1\n"
	"	bne	1b\n"
	"	nop\n"
	"	ret\n"
	"	restore	%g0, 0, %o0\n"
	"9:\n"
	"	ret\n"
	"	restore	%g0, 1, %o0\n");

uint32_t fpu_check(uint32_t seed, uint32_t iterations, uint32_t* scratch);

static thread_t threads[NUM_CORES][3];
static volatile uint32_t failures[NUM_CORES];
static volatile uint32_t integer_ok[NUM_CORES];

static void fpu_thread(void* argument)
{
	uint32_t k = (uint32_t) argument, id = this_core_id();
	uint32_t scratch[34] __attribute__((aligned(8)));
	if (fpu_check(0x40000000u * (k + 1) + 0x100000u * id + k + 1, ITERATIONS, scratch) != 0)
		failures[id]++;
}

static void integer_thread(void* argument)
{
	uint32_t i, sum = 0, fpu_was_off = 1, id = this_core_id();
	(void) argument;
	for (i = 0; i < 4000; i++)
	{
		sum += i;
		if (read_psr() & PSR_EF_BIT)
			fpu_was_off = 0;
	}
	integer_ok[id] = fpu_was_off && sum == 4000u * 3999u / 2;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k;

	threads_start_on_this_core();
	//A thread starts with the FPU enable of the code that creates it.
	fpu_on();
	thread_create(&threads[id][0], thread_stack(0), THREAD_STACK_BYTES, fpu_thread, (void*) 0);
	thread_create(&threads[id][1], thread_stack(1), THREAD_STACK_BYTES, fpu_thread, (void*) 1);
	fpu_off();
	thread_create(&threads[id][2], thread_stack(2), THREAD_STACK_BYTES, integer_thread, 0);
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);

	for (k = 0; k < 3; k++)
		thread_join(&threads[id][k]);

	if (failures[id] == 0 && thread_done(&threads[id][0]) && thread_done(&threads[id][1])) ok |= 1 << 0;
	if (integer_ok[id]) ok |= 1 << 1;
	if (threads_cores[id].preemptions >= 6) ok |= 1 << 2;

	sync_cores();
	if (id == 0)
		threads_stop_preemption();
	report_and_halt(ok, 3);
	return 0;
}
