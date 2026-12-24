# validation/multicore/soak/

Long runs of random work, to give rare interleavings a chance to happen. Each program picks its work
from a generator started at `SOAK_SEED`, so a failure can be run again exactly, and each checks its
own results. This folder's `TIER` file marks it long, so a run of the whole of `validation/` or
`validation/multicore` skips it unless given `--long`. Running this folder by name runs each program
once with its default seed. `run_soak.py` runs them for as long as it is asked to, with more rounds and
new seeds, on many schedules.

| Test | What it does |
|---|---|
| `openmp_mix` | Random OpenMP work: loops on random schedules, `ordered` with skipped blocks, chains of `nowait` work-shares longer than the ring, counters under every kind of lock, barriers, `copyprivate`, threadprivate variables, nested regions, tasks and `omp_test_lock`. |
| `openmp_mix_mmu_on` | The same with the MMU on, so everything is cached, and with pages moved by TLB shootdowns while other threads read them. |
| `sync_mix` | Random use of `multicore_sync.h` and IPIs, without OpenMP. |
| `threads_mix` | Random use of the threads library (`multicore_threads.h`) with preemption by the Timer. Each round, each core creates 1 to 4 threads on stacks it used before, each with a random job: deep recursion that yields part way down, floating-point work across switches, counters under a thread mutex of its core and under one shared by all cores, `thread_exit()` from deep in a call chain, or work that never yields. The main thread joins them, and one thread of the next core. |
| `threads_mix_coop` | The same without preemption, so threads change only where they yield, join or wait. |

```sh
validation/run_tests.py validation/multicore/soak --config multicore
source compiler/toolchain_env.sh
python3 validation/multicore/soak/run_soak.py --minutes 30
```

`run_soak.py` prints the program, options and cycle limit of any run that fails.

`threads_mix` starts its threads with the FPU off, and only its floating-point jobs turn it on, and
uses a tick of 40000 Timer counts. A core that takes its ticks by IPI gets one every period, however
long it spent taking the last. On the sitar_model with the caches off, taking a tick and switching
can cost such a core about 20000 cycles, more with every thread's FPU on (32 registers saved and
restored each time). At a tick of 20000 the threads there then hardly ran, a lock one of them held
stayed held, and the program did not finish in 200 million cycles.

