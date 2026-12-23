// gemv_directives.c
//
// A dense layer, y = relu(W x + b), offloaded to the engine's four threads
// as a kernel tuned with the compiler's directives (gemv_kernel.c: __bank,
// __ld256, __unroll, __bundle). The SPARC checks every output against its
// own.
//   0-3. thread t stopped normally, and its four rows are right
//   4. W and x are in different DMEM banks, as the kernel asks

#include "../../apara_common.h"
#include "gemv_kernel.c.h"

static int8_t W[16][64] __attribute__((aligned(8)));
static int8_t x[64] __attribute__((aligned(8)));
static int32_t bias[16] __attribute__((aligned(8)));

int main(void)
{
	uint32_t ok = 0, state = 41;
	int r, k, t;

	for (r = 0; r < 16; r++)
	{
		for (k = 0; k < 64; k++)
			W[r][k] = (int8_t) ((int32_t) (next_random(&state) % 121) - 60);
		bias[r] = (int32_t) (next_random(&state) % 4001) - 2000;
	}
	for (k = 0; k < 64; k++)
		x[k] = (int8_t) ((int32_t) (next_random(&state) % 121) - 60);

	apara_load_program(gemv_kernel_program, GEMV_KERNEL_PROGRAM_WORDS);
	apara_dma_load(0, GEMV_KERNEL_DMEM_W, (uint32_t) W, sizeof(W));
	apara_dma_load(1, GEMV_KERNEL_DMEM_X, (uint32_t) x, sizeof(x));
	apara_dma_load(0, GEMV_KERNEL_DMEM_BIAS, (uint32_t) bias, sizeof(bias));
	for (t = 0; t < 4; t++)
	{
		apara_write_thread_register(t, 1, t);
		if (GEMV_KERNEL_USES_STACK)
			apara_start_c_thread(t, GEMV_KERNEL_ROWS, GEMV_KERNEL_STACK_TOP(t));
		else
			apara_start_thread(t, GEMV_KERNEL_ROWS);
	}
	for (t = 0; t < 4; t++)
	{
		int good = apara_wait_thread(t) == HALTED;
		for (r = 4 * t; r < 4 * t + 4; r++)
		{
			int32_t s = bias[r];
			for (k = 0; k < 64; k++)
				s += W[r][k] * x[k];
			if (s < 0)
				s = 0;
			if (!dword_equals(GEMV_KERNEL_DMEM_Y + 8 * r, s))
				good = 0;
		}
		if (good)
			ok |= 1u << t;
	}
	if ((GEMV_KERNEL_DMEM_W >> 15) == 0 && (GEMV_KERNEL_DMEM_X >> 15) == 1)
		ok |= 1 << 4;

	report_and_halt(ok, 5);
	return 0;
}
