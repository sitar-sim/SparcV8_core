# validation/multicore/threads/

Tests of the threads library, `compiler/sparc_common_routines/multicore_threads.h`, and of the
preemption hook in `compiler/crt0_multicore.s`. Each core runs threads of its own, and the tests
check each core's threads separately. The first test uses the context switch alone. The next five
use the cooperative scheduler, the two after them an MMU context for each thread, and the last
six preemption by the Timer.

| Test | What it checks |
|---|---|
| `context_ping_pong` | Two contexts take turns with `thread_context_switch()`, one of them from the bottom of a call chain deeper than the register windows. Each keeps its own interrupt level and FPU enable, and the new one starts on its own stack with its argument. |
| `round_robin` | Three threads and the main thread take turns at `thread_yield()`, in the order they became ready. The number of switches is the one the order implies, and new threads run on the stacks of finished ones. |
| `join_across_cores` | Each core joins a thread of another core, and reads the result that thread left. |
| `exit_then_stack_reused` | Cores in pairs. One core's thread exits from deep in a call chain, on a stack from a shared pool. The other core waits for it to be done, then at once writes a pattern over that thread's last frame, and checks later that nothing changed it. A thread must be marked done only once its core has left its stack. |
| `exit_and_reuse` | 40 short threads on each core, on four stacks used again and again. Some return, some call `thread_exit()` from deep in a call chain, and some yield first. Each runs exactly once. |
| `thread_mutex` | Threads on every core add to one count under `thread_mutex_lock()`, and yield while they hold it. A spinning lock would never let the holder run again. |
| `mmu_context_per_thread` | The main thread and three threads on each core, each in its own MMU context, see their own page at the same virtual address. A thread that moves itself to another context stays there across its switches. |
| `mmu_context_preempted` | The same, with preemption, and threads that never yield. |
| `preemption_round_robin` | Threads that never yield each run in several slices, so ticks preempt and resume them. Every core takes ticks, core 0 from the Timer and the others by IPI. |
| `preemption_keeps_registers` | An assembly loop checks `%g1-%g4`, `%o0-%o5`, `%l0-%l7`, `%i2-%i5`, `%y` and the condition codes, in each thread, while ticks preempt it and other threads fill the same registers. |
| `preemption_keeps_fpu` | The same for `%f0-%f31` and the rounding mode of `%fsr`, with a thread with the FPU off running between the two that have it on. |
| `ipi_messages_together` | Ticks, TLB shootdowns and the program's own IPIs at once, through the one IPI handler. Every message reaches the program's handler in order, and every shootdown is answered. |
| `spin_lock_needs_preemption` | Threads spin on a plain mutex that never yields. Only a tick lets a holder on the same core run again. |
| `preemption_during_psr_update` | Threads at different call depths spend most of their time between reading the PSR and writing it back changed, as `interrupts_off()` does, while ticks preempt them. Each must resume in the register window it left, or the write puts back another window's pointer. The soak program `threads_mix` first found this race. |

`examples/threads_sum` is the worked example of the documentation's "Threads and Preemption" page.

```sh
validation/run_tests.py validation/multicore/threads --config multicore
validation/run_tests.py validation/multicore/threads --config multicore --sitar
```

The threads' stacks are in each core's own stack region (`thread_stack_of_this_core()`), not in
`.bss`, which core 0 clears a byte at a time at startup. The preemption tests use a tick of 20000
Timer counts. A shorter tick leaves the threads little time to run, since a tick and a switch cost a
few thousand cycles at `-O0`, and more with the caches off on the sitar_model.
