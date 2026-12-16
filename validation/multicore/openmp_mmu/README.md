# validation/multicore/openmp_mmu/

OpenMP programs with the MMU on, so that everything they touch is cached. Each one turns on every
core's MMU inside its first parallel region, since only core 0 runs a program's `main()`. If a core's
MMU did not come on, the run ends with `%o0` = `0xBAD0AA01`.

Most of the tests here are the tests of `../openmp/` and the example `../examples/openmp_matmul`,
run through `run_with_mmu_on.h`. Each has the same source and the same expected results as the
original, so together they show that a program behaves the same with the MMU on.

The others are about what the MMU adds:

| Test | Checks |
|---|---|
| `shared_data_through_aliases` | Each thread reaches the same physical pages through a virtual address of its own. Loops, reductions, `critical`, `atomic`, `ordered` and neighbouring words all still work, and the R and M bits of each page end up as its use requires. |
| `private_page_per_core` | Each core runs in its own context, in which one virtual address reaches a private page. Other pages are shared, at one address or at a different one in each context. Threads also switch context inside a region. |
| `shootdown_in_dynamic_loop` | Whichever thread takes an iteration may move a page, with a TLB shootdown, while others read it. No thread that has seen a page's published version may read an older one. |
| `shootdown_while_others_wait` | A shootdown while the others are idle between regions, or wait at a barrier, for `critical`, for a lock, in `ordered`, or to enter a work-share. Every wait must let the interrupt in. Also a shootdown that takes away write permission. |

```sh
validation/run_tests.py validation/multicore/openmp_mmu --config multicore
validation/run_tests.py validation/multicore/openmp_mmu --config multicore --sitar
```

The runtime's own data and its locks must stay identity-mapped, as `omp.h` says, since its uncached
reads take a physical address. A program's other shared data need not be.
