// c_stacks.c
//
// Four engine threads run a C kernel that needs a stack (topk_part.c: a
// recursive quicksort, and a local array): the SPARC starts each thread
// on its own stack region with apara_start_c_thread, at the top the
// kernel's header gives (TOPK_PART_STACK_TOP(t)), and checks the results
// against its own.
//   0-3. thread t stopped normally, its quarter sorted (descending), and
//        the sum of its 3 best scores right
//   4. the kernel uses a stack (the compiler found it needs one)

#include "../../apara_common.h"
#include "topk_part.c.h"

static int32_t scores[64];

int main(void)
{
	uint32_t ok = 0, i, j, t, state = 29;

	for (i = 0; i < 64; i++)
		scores[i] = (int32_t) (next_random(&state) % 20001) - 10000;
	apara_load_program(topk_part_program, TOPK_PART_PROGRAM_WORDS);
	apara_dma_load(0, TOPK_PART_DMEM_SCORES, (uint32_t) scores, sizeof(scores));
	for (t = 0; t < 4; t++)
	{
		apara_write_thread_register(t, 1, t);
		apara_start_c_thread(t, TOPK_PART_SORT_QUARTER, TOPK_PART_STACK_TOP(t));
	}
	for (t = 0; t < 4; t++)
	{
		uint32_t done = apara_wait_thread(t);
		int32_t sorted[16], best[3] = {-20000, -20000, -20000};
		int good = done == HALTED;
		// the SPARC's own top 3 of the quarter
		for (i = 16 * t; i < 16 * (t + 1); i++)
		{
			int32_t v = scores[i];
			if (v > best[0]) { best[2] = best[1]; best[1] = best[0]; best[0] = v; }
			else if (v > best[1]) { best[2] = best[1]; best[1] = v; }
			else if (v > best[2]) best[2] = v;
		}
		for (i = 0; i < 16; i++)
			sorted[i] = (int32_t) apara_dmem_read_word(TOPK_PART_DMEM_SCORES + 4 * (16 * t + i));
		for (i = 1; i < 16; i++)
			if (sorted[i] > sorted[i - 1])
				good = 0;
		// the same 16 values as before, in some order
		for (i = 16 * t; i < 16 * (t + 1); i++)
		{
			int found = 0;
			for (j = 0; j < 16; j++)
				if (sorted[j] == scores[i])
					found = 1;
			if (!found)
				good = 0;
		}
		if (good && sorted[0] == best[0] && dword_equals(TOPK_PART_DMEM_TOP3 + 8 * t, best[0] + best[1] + best[2]))
			ok |= 1u << t;
	}
	if (TOPK_PART_USES_STACK)
		ok |= 1 << 4;

	report_and_halt(ok, 5);
	return 0;
}
