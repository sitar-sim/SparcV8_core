# validation/sparc_apara/threads/

The same engine program (dot_kernel.mcode, a dot product of int8
vectors with $dot) on 1, 2, 3 and 4 engine threads, each on its own
slice of the data, and threads started and restarted at different
times. Each SPARC program computes the expected results itself.

`c_stacks/` instead runs a C kernel that needs a stack (`topk_part.c`: a
recursive quicksort, and a local array) on four threads. The SPARC
starts each thread on its own stack region with `apara_start_c_thread`.
