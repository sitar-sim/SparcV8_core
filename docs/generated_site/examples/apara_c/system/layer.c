// layer.c: the SPARC offloads one dense layer, y = relu(W x + b), to the
// engine's four threads (layer_kernel.c), and checks the result.

#include "apara_access_routines.h"
#include "layer_kernel.c.h"

int8_t W[16][32] __attribute__((aligned(8)));
int8_t x[32] __attribute__((aligned(8)));
int32_t bias[16] __attribute__((aligned(8)));

int main(void)
{
	uint32_t pass = 1, state = 12345;
	int j, k, t;

	// Some test data: small pseudo-random weights and inputs.
	for (j = 0; j < 16; j++)
	{
		for (k = 0; k < 32; k++)
		{
			state = state * 1664525u + 1013904223u;
			W[j][k] = (int8_t) ((state >> 24) % 41) - 20;
		}
		bias[j] = (int32_t) (j * 37) - 300;
	}
	for (k = 0; k < 32; k++)
		x[k] = (int8_t) (k % 9) - 4;

	// The program, and the inputs, into the engine.
	apara_load_program(layer_kernel_program, LAYER_KERNEL_PROGRAM_WORDS);
	apara_dma_load(0, LAYER_KERNEL_DMEM_W, (uint32_t) W, sizeof(W));
	apara_dma_load(1, LAYER_KERNEL_DMEM_X, (uint32_t) x, sizeof(x));
	apara_dma_load(0, LAYER_KERNEL_DMEM_BIAS, (uint32_t) bias, sizeof(bias));

	// Four threads, each with its rows (t, in $r1) and its own stack.
	for (t = 0; t < 4; t++)
	{
		apara_write_thread_register(t, 1, t);
		apara_start_c_thread(t, LAYER_KERNEL_ROWS, LAYER_KERNEL_STACK_TOP(t));
	}
	for (t = 0; t < 4; t++)
		if (apara_wait_thread(t) != (APARA_COMPLETION_VALID | APARA_ERROR_HALT))
			pass = 0;

	// Each y[j] is an int64 in DMEM: its low word holds the value.
	for (j = 0; j < 16; j++)
	{
		int32_t s = bias[j];
		for (k = 0; k < 32; k++)
			s += W[j][k] * x[k];
		if (s < 0)
			s = 0;
		if ((int32_t) apara_dmem_read_word(LAYER_KERNEL_DMEM_Y + 8 * j + 4) != s)
			pass = 0;
	}

	// Report pass (1) or fail (0) in %o0, and halt.
	__asm__ __volatile__("mov %0, %%o0\n\tta 0" : : "r"(pass) : "o0");
	while (1) {}
	return 0;
}
