# Multicore Validation Suite

`validation/multicore/` holds the programs that run on several cores at
once. Their expected results are written for the default build, with four
cores, and a [script](#other-numbers-of-cores) runs them on builds with fewer.
This page lists them, shows how each core's results are checked, and how to run
the suite on both models. See [Validation Suite](../validation_suite.md) for
the test pipeline that every suite shares.

---

## Checking each core's results

Every core reports for itself, as the device tests do on one core.
`%o0` is 1 if every one of the core's checks passed, and `%o1` has one
bit per check. A test's `.vprj` names a core by prefixing a register
with `core<i>.`. A register line without a prefix checks core 0, so
every single-core test keeps working.

```
RESULTS =
o0=0x00000001
core1.o0=0x00000001
core2.o0=0x00000001
core3.o0=0x00000001
m[0x100000]=0x000000a0
```

Memory checks (`m[...]`) read main memory directly, which every core
shares. The run ends once every core has halted, and a core that never
halts makes the test fail when the cycle limit is reached.

The C tests start from `crt0_multicore.s` (their `.vprj`'s `STARTUP`
line) and include `multicore_common.h` (see [Routines
provided](programming.md#routines-provided)). The tests of the
synchronization library also include `multicore_sync.h`.

---

## The tests

| Test | Checks |
|---|---|
| `boot/release_flag_asm` | In assembly, without the startup file. Cores 1 to 3 wait on a release flag in the scratch-pad, set by core 0, then each core writes its own word of memory. Each core's ASR29 is checked too. |
| `boot/crt0_multicore` | What the startup file promises every core: its ASR29 value, its own stack region, `.bss` cleared, and the release flag set. Each core records its arrival in shared memory. |
| `boot/staggered_halt` | Core `i` counts to `(i + 1) * 3000` before halting, so the cores halt far apart, and the run still waits for all of them. |
| `boot/deep_calls_mmu_on` | A call chain deeper than the register windows, with the MMU on. A window overflow writes above the stack pointer, so the startup file must leave room above its first one. |
| `interrupts/ipi_from_core0` | Core 0 sends an inter-processor interrupt to each of cores 1 to 3 in turn. Each takes exactly one, with the right message, and core 0 takes none. |
| `interrupts/timer_to_selected_cores` | Cores 0 to 2 enable the timer's level and core 3 does not. Cores 0 to 2 each take exactly one timer interrupt, and core 3 takes none. |
| `interrupts/ipi_ping_pong` | Two pairs of cores pass an IPI back and forth at the same time. Every IPI arrives, from the right core, with the right pointer. |
| `interrupts/ipi_all_to_all` | Every core sends to every other core at once. All arrive, with message headers and pointers that agree, and each sender's in order. |
| `interrupts/handler_takes_the_same_lock` | A handler takes the lock that the code it interrupts holds for a long time. A core must hold its interrupts off under that lock, or it waits for itself for ever. |
| `devices/console_under_lock` | Every core prints lines at once. They come out whole, in any order. |
| `devices/scratch_pad_across_cores` | A write by one core is seen by the others, also through the alias, and byte stores by different cores to one word all take effect. |
| `examples/parallel_sum` | The [parallel array sum](examples.md#parallel-array-sum) example. Checks each core's partial sum and the total. |
| `examples/parallel_matmul` | The [parallel matrix multiply](examples.md#parallel-matrix-multiply) example. Checks every element of the product. |
| `examples/threads_sum` | The [threads example](threads.md#a-first-program), three preempted threads on each core. Checks each core's sum and the total. |

### Atomic instructions

The tests in `atomics/` check `LDSTUB` and `SWAP` themselves across
cores, with bare instruction loops rather than the library routines.
Each is built so that a broken instruction shows up as a wrong final
result, however the cores interleave.

| Test | Checks |
|---|---|
| `atomics/ldstub_counter` | Every core adds to one counter 100 times under a lock taken with `LDSTUB`. The total must be exact, or two cores were inside at once. |
| `atomics/ldstub_counter_asm` | The same test in assembly, without the startup file or the library. |
| `atomics/swap_counter` | The same with a lock taken with `SWAP`. |
| `atomics/ldstub_one_winner` | Every core does `LDSTUB` on each byte of a row. Exactly one core can read 0 from each byte, so the wins must add up to the number of bytes. |
| `atomics/swap_keeps_every_value` | Five different values are held by the cores and one shared word, and the cores keep swapping them. Each value must still exist exactly once at the end. |
| `atomics/ldstub_neighbour_bytes` | Each core uses `LDSTUB` on its own byte of one shared word, so a model that wrote back more than that byte would disturb a neighbour. |
| `atomics/mixed_instructions` | One lock, taken with `LDSTUB`, `SWAP`, `LDSTUBA` and `SWAPA` by different cores. All four must exclude each other. |
| `atomics/lock_in_scratchpad` | Locks in a device, the scratch-pad, rather than in main memory. |
| `atomics/unmapped_address` | Atomic instructions to an address that maps to nothing must not leave the bus locked, while other cores carry on. |
| `atomics/counter_without_lock` | The program `ldstub_counter` with no lock, showing additions being lost. The total depends on the interleaving, so only its limits are checked. |

### The synchronization library

The tests in `sync_library/` check the routines of
[`multicore_sync.h`](programming.md#locks-and-synchronization).

| Test | Checks |
|---|---|
| `sync_library/mutex_routines` | The AJIT-named mutexes on two counters, and that trying a mutex this core already holds fails. |
| `sync_library/fetch_and_add` | Every value of an atomic counter is handed out exactly once. |
| `sync_library/ticket_lock_order` | A log kept under a ticket lock must read 0, 1, 2 and so on, so cores were served in ticket order. A core stays in the lock for a while, or the cores would keep their order even without waiting. |
| `sync_library/barrier_phases` | Cores doing different amounts of work meet at one reused barrier. After each pass, every core must have reached that phase. |
| `sync_library/semaphore_limit` | A semaphore with a count of 2 never lets more than 2 cores in. |
| `sync_library/semaphore_lets_a_post_through` | Cores wait on an empty semaphore while another posts to it. A waiter that kept taking the semaphore's guard could keep the poster out for ever. |
| `sync_library/flush_inside_lock` | A counter under a mutex, read with a plain load after a flush inside the lock. This matters when run with the caches on. |

### Coherence

The tests in `coherence/` run with coherence on, through a `RUN_OPTIONS`
line in each `.vprj`, and each core turns caching on for itself. They read
shared data with plain cached loads. Each reader first brings the data into its
cache, because a line that was never cached proves nothing, since a miss reads
memory anyway.

| Test | Checks |
|---|---|
| `coherence/write_seen_by_plain_load` | After a core writes a word the others hold in their caches, a plain load sees the new value. |
| `coherence/stale_without_coherence` | The same program with coherence off. The others go on reading the old value until they flush, which shows the first test really tests something. |
| `coherence/lock_and_counter_with_plain_loads` | A spinlock and a counter using only plain loads, with an exact total. |
| `coherence/every_kind_of_write` | A byte store, a doubleword store, `LDSTUB`, `SWAP` and a bypass store all remove other cores' copies. |
| `coherence/instruction_cache` | Other cores run code a core has changed, with no flush, and the writer runs it after `FLUSH`. |
| `coherence/false_sharing` | Cores writing different words of one line never see a wrong value. |
| `coherence/fill_race` | A write during another core's line fill must not leave a stale line. See [Coherence](structure.md#coherence). |
| `coherence/snoop_filter` | With the snoop filter on, invalidates are still delivered to a core that has fetched the line again. |

The litmus tests have the cores do a few reads and writes at the same moment, 100
times over with varying delays, and check that an outcome memory ordering forbids
never happens.

| Test | The cores do | Forbidden |
|---|---|---|
| `coherence/litmus_mp` | Core 0 writes data and then a flag, and others read the flag and then the data. | Seeing the flag but not the data. |
| `coherence/litmus_sb` | Two cores each write one word and read the other. | Both reading 0. TSO allows this, but this model has no store buffer. |
| `coherence/litmus_lb` | Two cores each read one word and write the other. | Both reading 1. |
| `coherence/litmus_iriw` | Two cores write different words, and two others read them in opposite orders. | The readers disagreeing about the order of the writes. |
| `coherence/litmus_corr` | Core 0 writes a word twice, and others read it twice. | Seeing the writes go backwards. |
| `coherence/litmus_2plus2w` | Two cores each write both words, in opposite orders. | A final state that needs a cycle in the order of writes. |

### With the MMU on

In `coherence/` the MMU is off, so a virtual and a physical address are the same.
The tests in `mmu_coherence/` give each core its own view of a shared physical page,
so an invalidate has to find its line from the physical address alone. They run with
`--coherent`, and everything is cached.

| Test | Virtual address | Context | What else |
|---|---|---|---|
| `mmu_coherence/diff_va_across_cores` | Different per core | Shared | Each in a different cache set. Every kind of write. |
| `mmu_coherence/same_va_diff_context` | Same | Different per core | The tags all differ. Every kind of write. |
| `mmu_coherence/diff_va_diff_context` | Different per core | Different per core | Every kind of write. |
| `mmu_coherence/separate_page_tables` | Different per core | A context table per core | Every kind of write. |
| `mmu_coherence/same_va_diff_pa` | Same, different physical pages | Different per core | Not synonyms, so a write must not disturb another core's line. |
| `mmu_coherence/line_in_another_context` | Same | A reader switches away and back | An invalidate goes by physical address, whatever context is running. Runs with two ways, so that the second context's line does not evict the first. |
| `mmu_coherence/code_through_another_address` | Different per core | Shared | The instruction cache. |
| `mmu_coherence/lock_through_aliases` | Different per core | Different per core | A spinlock and a counter, with plain loads. |
| `mmu_coherence/fill_race` | Different per core | Shared | A write during a fill. |
| `mmu_coherence/litmus_mp` | Different per core | Shared | Message passing. |
| `mmu_coherence/pte_write_race` | Same | Shared | Core 0 rewrites a page table entry while other cores walk to it. The R update must not undo the write. |
| `mmu_coherence/pte_update_through_stale_tlb` | Same | Shared | A store through a TLB entry that is out of date must set the M bit in the entry in memory, not write the old copy back. |
| `mmu_coherence/pte_keeps_both_bits` | Same | Shared | One core stores and another loads, each walking at once. The entry ends with both R and M set. |

On one core, `validation/sparc_core/c/caches/synonyms/` covers the same combinations, with
the MMU on and on every configuration with caches. Each test maps one physical page
at two addresses, and writes through one with a store that misses, a store that hits,
a byte store, `LDSTUB` and `SWAP`, and reads through the other. The test
`faulting_access_keeps_line` covers a store or atomic that faults with the MMU's NF bit
set. Such a fault looks like a store to an uncached page, but it has no physical address,
so it must not remove a line.

### TLB shootdown

A shootdown needs the page table setups above, with an IPI to each core and an answer
from each. `tlb_shootdown/` tests `tlb_shootdown_page()`.

| Test | Checks |
|---|---|
| `tlb_shootdown/stale_without_shootdown` | Why it is needed. After core 0 changes an entry, a core that empties its caches still reads the old page, until it drops its TLB entry. |
| `tlb_shootdown/remap_page` | Core 0 keeps moving a page between two physical pages. Each round, every core reads the page chosen. |
| `tlb_shootdown/revoke_write` | Write permission taken away. A store by every core faults, and does not reach memory. |
| `tlb_shootdown/from_every_core` | Every core moves a page of its own at once, so shootdowns overlap. |
| `tlb_shootdown/other_context` | The other cores are running in another context when the entry changes. |
| `tlb_shootdown/waits_for_every_core` | The other cores hold their interrupts off for a while. The shootdown must not return before they have answered. |
| `tlb_shootdown/core_that_does_not_answer` | One core holds its interrupts off until two shootdowns have returned. Each must return anyway, and report that core, though the second cannot even send it an IPI. |

### OpenMP

`openmp/` tests the [OpenMP runtime](openmp.md) with real pragmas, through programs that also
build with the host's `gcc -fopenmp`. The script `check_on_host.py` in that folder runs the
twelve that fit on a host, with four threads, and compares their results with what the `.vprj`
files expect. The four it skips depend on this system. They count its cores, end the run with
an error code, run on one core, or print on its console.

| Test | Checks |
|---|---|
| `openmp/team_of_any_size` | Every construct, with every team size from one to the number of cores. |
| `openmp/parallel_team` | Team sizes through `num_threads`, `if` and `omp_set_num_threads()`, the data clauses, many regions in a row, and the settings a worker takes from the thread that started the region. |
| `openmp/loop_schedules` | Every schedule, on its own and combined with `parallel`, also `collapse`, loops with no iterations, and the size of a guided loop's first chunk. Every iteration runs exactly once. |
| `openmp/ordered_loops` | `ordered` blocks run in the loop's order under every schedule, also when a chunk skips the block and finishes before an older one. |
| `openmp/sync_constructs` | `critical`, named and unnamed, `atomic`, `reduction`, `barrier`, `master` and `flush`. |
| `openmp/single_and_nowait` | `single` and `copyprivate`, and one thread held back until the others have filled the runtime's ring of work-shares. |
| `openmp/sections` | Each section runs once, in any size of team, also with `lastprivate` and `nowait`. |
| `openmp/locks` | `omp_` locks and nested locks, also the owner of a nested lock. |
| `openmp/nested_and_orphaned` | A nested region has a team of one, and work-sharing pragmas work outside the function holding the region. |
| `openmp/nested_too_deep` | Nesting past the limit ends the run with the code `0xBAD0E571`. |
| `openmp/tasks` | Tasks run, with their own copies of `firstprivate` data, and `taskwait` finishes. |
| `openmp/threadprivate` | Each thread has its own copy, initialized, and `copyin` works. |
| `openmp/floating_point` | Every core can use the FPU in a region. |
| `openmp/on_one_core` | With `--run-cores 1` a program finishes, with teams of one. |
| `openmp/num_procs` | `omp_get_num_procs()` finds all four cores, and a program's return value reaches `%o0`. |
| `openmp/console_in_a_region` | The console routines work from inside a region. |
| `examples/openmp_matmul` | The [worked example](openmp.md#a-worked-example), checked against the same product done by core 0 alone. |

A hang in the runtime shows up as a run reaching its cycle limit, so these tests are the exception
to the bounded waits described [below](#checking-that-the-tests-can-fail).

### OpenMP with the MMU on

`openmp_mmu/` runs OpenMP programs with the MMU on, so that everything they touch is cached. Each
turns on every core's MMU inside its first parallel region. Most of its tests are the sixteen tests
of `openmp/` and the worked example, unchanged. A wrapper of two lines includes each original and
adds the page tables, so a test has the same source and the same expected results as the original.
Four more test what the MMU adds.

| Test | Checks |
|---|---|
| `openmp_mmu/shared_data_through_aliases` | Each thread reaches the same physical pages through a virtual address of its own. Loops, reductions, `critical`, `atomic`, `ordered` and neighbouring words still work, and each page's R and M bits end up as its use requires. |
| `openmp_mmu/private_page_per_core` | Each core runs in its own context, in which one virtual address reaches a private page. Other pages are shared, at one address or at a different one in each context. Threads also switch context inside a region. |
| `openmp_mmu/shootdown_in_dynamic_loop` | Whichever thread takes an iteration may move a page with a TLB shootdown, while others read it. No thread that has seen a page's published version may read an older one. |
| `openmp_mmu/shootdown_while_others_wait` | A shootdown while the others are idle between regions, or wait at a barrier, for `critical`, for a lock, in `ordered`, or to enter a work-share. Every wait must let the interrupt in. Also a shootdown that takes away write permission. |

### Threads

`threads/` tests the [threads library](threads.md) and the preemption hook of the startup file.
Each core runs threads of its own, and checks them itself. The first test uses the context switch
alone, the next five the cooperative scheduler, the two after them an MMU context for each thread,
and the last six preemption.

| Test | Checks |
|---|---|
| `threads/context_ping_pong` | Two contexts take turns with `thread_context_switch()`, one of them from the bottom of a call chain deeper than the register windows. Each keeps its own interrupt level and FPU enable. |
| `threads/round_robin` | Three threads and the main thread take turns at `thread_yield()`, in the order they became ready, and new threads run on the stacks of finished ones. |
| `threads/join_across_cores` | Each core joins a thread of another core, and reads the result it left. |
| `threads/exit_and_reuse` | 40 short threads on each core, on four stacks used again and again, ending in each of the ways a thread can end. |
| `threads/exit_then_stack_reused` | A core waits for a thread of another core to end, then at once writes over that thread's last frame, as a core that reused the stack would. Nothing may change it afterwards, so a thread must be marked done only once its core has left its stack. |
| `threads/thread_mutex` | Threads on every core add to one count under `thread_mutex_lock()`, and yield while they hold it. |
| `threads/mmu_context_per_thread` | Threads in different MMU contexts see their own page at the same virtual address, and a thread that changes its own context keeps it. |
| `threads/mmu_context_preempted` | The same, with preemption, and threads that never yield. |
| `threads/preemption_round_robin` | Threads that never yield each run in several slices, on every core. |
| `threads/preemption_keeps_registers` | An assembly loop in each thread checks every integer register a function may use, `%y` and the condition codes, while ticks preempt it. |
| `threads/preemption_keeps_fpu` | The same for the FPU's registers and `%fsr`, with a thread with the FPU off between those with it on. |
| `threads/ipi_messages_together` | Ticks, TLB shootdowns and the program's own IPIs at once, through the one IPI handler. |
| `threads/spin_lock_needs_preemption` | Threads spin on a plain mutex that never yields, so only a tick lets a holder on the same core run again. |
| `threads/preemption_during_psr_update` | Threads at different call depths spend most of their time between reading the PSR and writing it back changed, as `interrupts_off()` does, while ticks preempt them. Each must resume in the register window it left. |

The soak program `threads_mix` (see [below](#long-runs-of-random-work)) found a mistake in the
library. Code that reads the PSR, changes a field and writes it back, as `interrupts_off()` does,
can be preempted between the read and the write. The switch then resumed the thread in whatever
register window the core was in, so the write put back a stale window pointer, and the thread went
on in another window's registers. It showed after a few hundred rounds, as a core stopped on an
illegal instruction. The switch now resumes each thread in the window it left, as the [threads
page](threads.md#preemption) describes, and `preemption_during_psr_update` makes the race likely
enough to fail at once on the old switch.

The same soak program also showed a limit of preemption. On the sitar_model with the caches off, at a
tick of 20000 counts, a core taking its ticks by IPI could spend nearly all its time taking them and
switching, so that a thread there holding a lock others waited for hardly ran, and the run did not
end (the [threads page](threads.md#preemption) explains why the other cores are the ones exposed).
It ended at a tick of 40000, which `threads_mix` now uses. Whether a core should skip a tick that
comes too soon after its last switch is an open question.

One of these found a mistake in a test, not in the library. In an early `join_across_cores`, a core
went on to the final barrier after joining the other core's thread, without joining its own. Its own
thread then never ran again, and the core joining it waited for ever. Without preemption a core's
threads run only while the code on it yields. It showed only on the sitar_model with coherent
caches, whose timing finished the other core's thread first.

### Long runs of random work

A short test meets few of the interleavings that the cores can produce. Each program in `soak/`
chooses its work from a random generator started at `SOAK_SEED`, so a failure can be run again
exactly, and checks its own results. The folder is marked long (see [Long
tests](../validation_suite.md#long-tests)), so a run of the whole suite skips it. Naming the
folder, or adding `--long`, runs each program once with its default seed, and the script
`run_soak.py` runs them for longer, as [below](#long-runs).

| Test | What it does |
|---|---|
| `soak/openmp_mix` | Random OpenMP work. Loops on random schedules, `ordered` with skipped blocks, chains of `nowait` work-shares longer than the ring, counters under every kind of lock, barriers, `copyprivate`, threadprivate variables, nested regions, tasks and `omp_test_lock`. |
| `soak/openmp_mix_mmu_on` | The same with the MMU on, and with pages moved by TLB shootdowns while other threads read them. |
| `soak/sync_mix` | Random use of `multicore_sync.h` and IPIs, without OpenMP. |
| `soak/threads_mix` | Random use of the threads library, with preemption. Each round, each core creates 1 to 4 threads on stacks it used before, each with a random job: deep recursion that yields part way down, floating-point work across switches, counters under a thread mutex of its own core and under one shared by every core, `thread_exit()` from deep in a call chain, or work that never yields. The main thread joins them, and one thread of the next core. Guard words at the stacks' bottoms catch a thread that writes below its stack. |
| `soak/threads_mix_coop` | The same without preemption, so that threads change only where they yield, join or wait for a mutex. |

### Checking that the tests can fail

A test that cannot fail proves nothing, so these were also run on a
sitar_model with the bus lock turned off. Eight of the ten `atomics/`
tests then fail. `sync_library/` had six tests at the time, and five of
them fail.
`counter_without_lock` and `ldstub_neighbour_bytes` pass, as they
should, since neither relies on the lock. `semaphore_limit` also passes
in that run, so it is not a sensitive test of the lock underneath it,
but it does fail when the semaphore itself is removed. `flush_inside_lock`
fails when its flush is removed and the caches are on, and
`unmapped_address` fails if an access to an unmapped address leaves the
bus locked for good.

The `coherence/` tests were checked the same way, with deliberate mistakes in the
model.

| Mistake | Tests that then fail |
|---|---|
| No invalidates sent | All but `stale_without_coherence`, and all of `mmu_coherence/` but `same_va_diff_pa`, which needs none, in both models. |
| A fill in progress installs its line regardless | `fill_race` and `litmus_corr`, on the sitar_model only, since the cpp_model has no such race. |
| The snoop filter never forgets | `snoop_filter`, in both models. |
| The instruction cache is not invalidated | `instruction_cache`, in both models. |
| An older copy of a line is not removed on a fill | `code_aliases` and three others in `sparc_core/c/caches/synonyms/`, in both models. |
| The search for a line looks only in the set its physical address names | Most of `sparc_core/c/caches/synonyms/` and `mmu_coherence/`, in both models. |
| A line keeps its virtual address in place of its physical address | Most of `sparc_core/c/caches/synonyms/` and `mmu_coherence/`, in both models. |
| An atomic does not remove a copy under another address | Six of `sparc_core/c/caches/synonyms/`, in both models. |
| A store through an uncached alias does not remove the cached copy | `uncached_alias`, in both models. |
| A fault suppressed by the NF bit removes a line, as an uncached store does | `faulting_access_keeps_line`, in both models. |
| An invalidate clears the whole set, not just the matching line | `same_va_diff_pa`, in both models. |
| Tags ignore the context | `diff_pa_same_va` and `line_in_another_context`, in both models. |
| An R or M update writes back the old copy of the entry | `pte_update_through_stale_tlb` in both models, and also `pte_write_race` and `pte_keeps_both_bits` on the sitar_model, since the cpp_model has no such race. |
| An R or M update reads the entry again, without holding the bus | `pte_write_race` and `pte_keeps_both_bits`, on the sitar_model. |
| A TLB flush does nothing | Every shootdown test but the two about waiting, and also `pte_keeps_both_bits`, in both models. |
| A shootdown's handler does not drop the translation, or no IPIs are sent | `remap_page`, `revoke_write`, `from_every_core` and `other_context`, in both models. |
| The handler flushes the running context, not the one named | `other_context`, in both models. |
| The starter does not drop its own translation | `remap_page`, `revoke_write` and `from_every_core`, in both models. |
| The starter does not wait for answers | `waits_for_every_core` and `core_that_does_not_answer`, in both models. |
| The starter waits without a limit to send an IPI | `core_that_does_not_answer`, which then never ends, on the cpp_model. |
| No shootdown lock | `from_every_core`, in both models. |
| No lock around the IPI registers and the console | `console_under_lock`, `ipi_ping_pong`, `ipi_all_to_all`, and most shootdown tests, in both models. |
| Senders wait for a busy destination by retrying under the lock | `ipi_all_to_all`, which then never ends, in both models. |
| A message is written before checking for an IPI not yet taken | `ipi_all_to_all`, in both models. |

The first of these shows why each litmus test also checks that a plain load sees
the writes at the end of each round. A stale cache only ever shows old values, which
is not an outcome any litmus test forbids.

Every wait for another core is bounded, so a broken model makes a test
fail rather than run until its cycle limit.

The libraries were checked the same way, with mistakes in the code. The script `check_mutants.py`
makes 73 of them, 53 in `omp.h`, `multicore_sync.h` and `multicore_platform.h` and 20 in the threads
library and the preemption hook of `crt0_multicore.s`, one at a time in a temporary copy of the
repository. It runs each one in six modes, which are the cpp_model under its
default schedule and under `rr:1`, the same two with coherent caches on, and the sitar_model with
the caches off and on. Each mistake is caught in all six, with two exceptions. Both have a waiting
core keep taking a lock instead of waiting without it. That starves the holder only if the cores
run in lock step, so the sitar_model, whose bus rarely falls into that pattern, usually finishes
anyway.
The waiting core retries under the lock for a ring slot in one (caught in the four cpp_model modes)
and for a semaphore in the other (caught in five modes, all but the sitar_model with the caches
off). The table lists the mistakes in the runtime and where they were found.

| Mistake | Tests that then fail |
|---|---|
| A barrier does not wait | Most of `openmp/`. |
| `critical`, named or unnamed, takes no lock, or all names share one lock | `sync_constructs`. |
| `atomic` takes no lock | `sync_constructs`, `parallel_team`, `nested_and_orphaned` and `floating_point`. |
| A loop's chunks are taken without the lock | `loop_schedules`, `ordered_loops`, `sections`, `single_and_nowait`, `nested_and_orphaned` and `floating_point`. |
| `ordered` does not wait, or a chunk passes on a turn it does not hold | `ordered_loops`. |
| A slot of the work-share ring is taken over too early | `single_and_nowait`. |
| A thread waits for a ring slot by retrying under the lock | `single_and_nowait`, on the cpp_model only. The cores run in lock step there, and the thread that must leave the slot never gets the lock. |
| Every thread is first in a work-share, or none is first in `single` | Several tests, among them `single_and_nowait`. |
| `copyprivate` passes no data, or skips its barrier | `single_and_nowait`. |
| `num_threads` is ignored | `parallel_team`, `nested_and_orphaned` and `nested_too_deep`. |
| A team is not limited to the cores | `parallel_team`. |
| The census assumes every core is running | `on_one_core`. |
| A nested region gets a real team | `nested_and_orphaned`. |
| A nested region's level is not undone | `nested_and_orphaned`, `parallel_team` and `loop_schedules`. |
| A worker keeps its old settings | `parallel_team`. |
| Static chunks ignore the thread number | `loop_schedules` and `ordered_loops`. |
| Guided ignores the share of what is left | `loop_schedules`. |
| A dynamic loop overruns on its last chunk | `loop_schedules` and `nested_and_orphaned`. |
| A task's data is not copied, or not aligned | `tasks`. |
| A lock test always takes the lock, or a nested lock does not check its owner or depth | `locks`. |
| The FPU is left off | `floating_point` and `tasks`. |
| Thread-local data is shared, or not initialized | `threadprivate`. |
| Nesting too deep is not caught | `nested_too_deep`. |
| Workers are not stopped at the end | Nearly every test, which then reach their cycle limit. |

The 20 mistakes in the threads library are each caught in all six modes. Two more changes are not in
the list, because no use of the library can tell them apart from the real code. The switch raises the
interrupt level itself, but every caller in the library already holds interrupts off. The interrupt
entry takes the window pointer of the window it returns from, but a thread always resumes in the
window it trapped in.

| Mistake in the threads library | First test to fail |
|---|---|
| The switch spills no windows, restores no interrupt level or FPU enable, or saves no return address | `context_ping_pong` |
| The switch resumes a thread in the core's current window, not its own | `preemption_during_psr_update` |
| Preemption saves no FPU registers, or the restore skips `%fsr` | `preemption_keeps_fpu` |
| A yield drops the yielding thread from the queue, a finished thread is never marked done, or a join does not wait | `exit_and_reuse` |
| Preemption drops the preempted thread from the queue | `ipi_messages_together` |
| The queue runs the newest thread first | `preemption_during_psr_update` |
| An exiting thread is marked done before its core has left its stack | `exit_then_stack_reused` |
| The thread mutex takes no lock, or spins without yielding | `thread_mutex` |
| The Timer is not started again, no ticks go to the other cores, or a tick asks for no switch | `ipi_messages_together` |
| The MMU context is not switched | `mmu_context_per_thread` |
| The interrupt entry never calls the preemption hook | `ipi_messages_together` |

Running these mistakes is what showed two tests to be too weak. The critical section of
`ticket_lock_order` was so short that the cores kept their order with no waiting at all, and no test
had a handler take the lock of the code it interrupts. The first test now stays in its lock for a
while, and `handler_takes_the_same_lock` was added.

---

## Running the suite

```sh
validation/run_tests.py validation/multicore --config multicore
validation/run_tests.py validation/multicore --config multicore --sitar
```

These skip the five programs of `soak/`, which are marked long. Add `--long` to run them too, or
run `validation/multicore/soak` by itself. On a laptop the suite takes under a minute on the
cpp_model and about 12 minutes on the sitar_model, and the soak programs about a minute and a half
more there.

The tests are written to pass whatever the interleaving of the cores,
whether or not the caches are in use, and whether or not they are coherent.
Running them under several cpp scheduling strategies, with the caches on,
and with coherence on, checks all of this. Tests that need one mode ask for
it themselves in their `.vprj`.

```sh
SPARC_ALWAYS_CACHEABLE=1 validation/run_tests.py validation/multicore --config multicore --sitar
SPARC_ALWAYS_CACHEABLE=1 SPARC_COHERENT=1 validation/run_tests.py validation/multicore --config multicore --sitar
for s in rr:1 rr:4 rr-fixed:1 random:7:32 random:99:3; do
    SPARC_SCHEDULE=$s validation/run_tests.py validation/multicore --config multicore
done
```

A mistake in a library can stay hidden in any one of these modes, so a change to a library is worth
running through them all.

A change to a model is worth a run of `compare_models.py`, which compares the whole final state of
the cpp_model with the sitar_model's, and a serial run with a parallel one (see [Comparing the
models with each other](../validation_suite.md#comparing-the-models-with-each-other)).

```sh
validation/compare_models.py validation/multicore
```

Three scripts do the longer checks. Each needs the sparc-elf toolchain, so they begin with
`source compiler/toolchain_env.sh`.

### Other numbers of cores

The script `check_core_counts.py` runs the suite on builds with one, two and three cores. It works on
a temporary copy of the repository, where it changes `NUM_CORES`, builds both models, builds each C
test with that number of cores and threads, and keeps only the expected results that still apply. It
then runs the same programs on the four-core build with `--run-cores`, since a core left in reset is
not the same as a core that does not exist. Each is run with the caches off and with coherent caches
on. The tests that cannot work at some number of cores, such as a litmus test that needs a second
core, are listed in the script with the reason.

```sh
python3 validation/multicore/check_core_counts.py
```

### Checking the libraries with mistakes

```sh
python3 validation/multicore/check_mutants.py --jobs 4
python3 validation/multicore/check_mutants.py --only "semaphore waiters" --modes cpp cpp_rr1
python3 validation/multicore/check_mutants.py --library threads --jobs 4
```

This takes a long time, since a mistake that causes a hang runs each test to its cycle limit. It fails
if a mistake is caught in no mode, or if a mistake no longer applies to the library's source.
`--library` (`omp`, `sync`, `platform` or `threads`) checks one library's mistakes against its own
tests only.

### Long runs

```sh
python3 validation/multicore/soak/run_soak.py --minutes 30
python3 validation/multicore/soak/run_soak.py --minutes 30 --programs threads_mix threads_mix_coop
```

The script builds the programs of `soak/` with new seeds and more rounds, and runs them under the
schedules `rr:1`, `rr:4`, `rr:32`, `rr-fixed:1` and three random ones, with the caches off and on, and
on the sitar_model. It prints the command for any run that fails, and keeps the programs so that the
run can be repeated. Its `--rounds` and `--sitar-rounds` options make each run longer. With the
defaults a run takes up to about 35 million cycles, and with `--rounds 2000` up to about 157 million.
The threads programs are slower on the sitar_model with the caches off, up to about 96 million
cycles with the defaults. `--programs` runs only the programs named.

### One core

The single-core suites run on this configuration too, on core 0 alone.

```sh
SPARC_RUN_CORES=1 validation/run_tests.py validation/sparc_core --config multicore
```

With one core running, both models reproduce `core_l1cache_mmu_devices`
cycle for cycle, so these runs also check that the multicore models
did not change what a single core does.

---

## What the suite does not cover

The tests are thorough in what they check, but some things have not been tested.

- **More than four cores.** The suite has run on one, two, three and four cores. Nothing here
  has run on a larger build.
- **OpenMP on other cache shapes.** The cache options of the model have been tried on the atomics
  and coherence tests, not with OpenMP.
- **Runs longer than these.** The OpenMP and synchronization programs of `soak/` have had 288 runs
  of the script above, about 7.6 billion cycles in all, and none failed. The longest single run took
  about 157 million cycles. The two threads programs have had 128 runs since the switch was fixed,
  about 4.6 billion cycles, the longest about 96 million, and none failed. A rarer interleaving could
  still be waiting beyond these.
- **Preemption on a heavily loaded core.** A core that takes its ticks by IPI is not guaranteed
  any time between them (see the [threads page](threads.md#preemption)). The tests and soak
  programs use ticks long enough for their loads.
- **Fairness.** Only the ticket lock's order is checked. No test measures whether a core can be
  held off by the others under a plain mutex.
- **The cpp_model against the sitar_model.** Each is checked against a test's expected results.
  Nothing compares their cycle counts, since these differ by design.
- **The real AJIT hardware.** The model follows AJIT's documents, and has not been compared with
  traces from the hardware.

---

## How long the tests run

With the MMU off nothing is cached, so on the sitar_model every
instruction fetch of every core goes through the one shared bus, and the
cores slow each other down. `boot/staggered_halt` takes about 1.1
million cycles with four cores, hence the `MAX_CYCLES` line in its
`.vprj`, and about 150 thousand with `SPARC_ALWAYS_CACHEABLE=1`. The
[Execution Model](execution_model.md#the-sitar_model-cores-run-side-by-side)
page shows how the cycle count grows with the number of cores.
