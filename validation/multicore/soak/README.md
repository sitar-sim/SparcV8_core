# validation/multicore/soak/

Long runs of random work, to give rare interleavings a chance to happen. Each program picks its work
from a generator started at `SOAK_SEED`, so a failure can be run again exactly, and each checks its
own results. The suite runs each one briefly. `run_soak.py` runs them for as long as it is asked to,
with more rounds and new seeds, on many schedules.

| Test | What it does |
|---|---|
| `openmp_mix` | Random OpenMP work: loops on random schedules, `ordered` with skipped blocks, chains of `nowait` work-shares longer than the ring, counters under every kind of lock, barriers, `copyprivate`, threadprivate variables, nested regions, tasks and `omp_test_lock`. |
| `openmp_mix_mmu_on` | The same with the MMU on, so everything is cached, and with pages moved by TLB shootdowns while other threads read them. |
| `sync_mix` | Random use of `multicore_sync.h` and IPIs, without OpenMP. |

```sh
validation/run_tests.py validation/multicore/soak --config multicore
source compiler/toolchain_env.sh
python3 validation/multicore/soak/run_soak.py --minutes 30
```

`run_soak.py` prints the program, options and cycle limit of any run that fails.
