#!/usr/bin/env python3
"""
check_mutants.py [--jobs J] [--only TEXT] [--modes MODE ...]

Checks that the tests of the multicore libraries can fail. It breaks the libraries deliberately, one
small change at a time, and runs the tests that should notice, in every mode. Each change is made in
a temporary copy of the repository, so nothing in the repository itself changes.

In each mode, a change is caught when a test fails. The run for that mode stops at the first failure,
and the table shows which test it was. A dash marks a mode in which nothing failed. That is not always
a weakness of the tests. A change that opens a race can be harmless on a schedule that never hits it,
or a waiting loop can be harmless where the cores never run in lock step. Each line's last column
gives the number of modes that caught it, and a change that no mode catches makes this script fail.

Requires the sparc-elf toolchain, and both multicore models built.
"""
import argparse
import concurrent.futures
import fnmatch
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'validation'))
import vprj  # noqa: E402
from check_core_counts import copy_repository  # noqa: E402

CONFIG = os.path.join(ROOT, 'model', 'system_models', 'multicore')
CPP = os.path.join(CONFIG, 'cpp_model', 'executable', 'sparc_sim_cpp_multicore')
SITAR = os.path.join(CONFIG, 'sitar_model', 'executable', 'sparc_sim_sitar_multicore')

CACHED = {'SPARC_ALWAYS_CACHEABLE': '1', 'SPARC_COHERENT': '1'}
MODES = {
    'cpp':          (CPP, {}),
    'cpp_rr1':      (CPP, {'SPARC_SCHEDULE': 'rr:1'}),
    'cpp_cached':   (CPP, CACHED),
    'cpp_c_rr1':    (CPP, dict(CACHED, SPARC_SCHEDULE='rr:1')),
    'sitar':        (SITAR, {}),
    'sitar_cached': (SITAR, CACHED),
}

# The tests for each library, as folders or patterns under validation/multicore/.
OMP_TESTS = ['openmp/*', 'openmp_mmu/*', 'examples/openmp_matmul', 'soak/openmp_mix', 'soak/openmp_mix_mmu_on']
SYNC_TESTS = ['sync_library/*', 'atomics/*', 'soak/sync_mix', 'openmp/locks', 'openmp/sync_constructs', 'soak/openmp_mix']
PLATFORM_TESTS = ['tlb_shootdown/*', 'interrupts/*', 'devices/*', 'openmp_mmu/shootdown_*', 'openmp/console_in_a_region',
                  'soak/openmp_mix_mmu_on', 'soak/sync_mix']
THREADS_TESTS = ['threads/*', 'examples/threads_sum', 'soak/threads_mix', 'soak/threads_mix_coop']

OMP = 'omp.h'
SYNC = 'multicore_sync.h'
PLATFORM = 'multicore_platform.h'
THREADS = 'multicore_threads.h'
CRT0 = 'compiler/crt0_multicore.s'   # a path from the repository's root, for a file outside sparc_common_routines
TESTS_OF = {OMP: OMP_TESTS, SYNC: SYNC_TESTS, PLATFORM: PLATFORM_TESTS, THREADS: THREADS_TESTS, CRT0: THREADS_TESTS}
LIBRARIES = {'omp': [OMP], 'sync': [SYNC], 'platform': [PLATFORM], 'threads': [THREADS, CRT0]}

# The six window SAVEs and RESTOREs of thread_context_switch, which spill the old thread's windows.
_STORED_PSR = '"\tst\t%l0, [%i0 + 8]\\n"\n'
_SPILL = _STORED_PSR + '\t"\tsave\t%sp, -96, %sp\\n"\n' * 6 + '\t"\trestore\\n"\n' * 6

# What each change is: a name, the file, the text and what replaces it.
MUTANTS = [
    ('barrier does not wait', OMP, "while (read_shared(&omp_team.barrier_generation) == generation)\n\t\t\t;", "(void) generation;"),
    ('critical takes no lock', OMP, "void GOMP_critical_start(void)\n{\n\tacquire_mutex_using_swap((int) &omp_critical_lock);", "void GOMP_critical_start(void)\n{"),
    ('named critical shares one lock', OMP, "void GOMP_critical_name_start(void** word)\n{\n\tacquire_mutex_using_swap((int) word);", "void GOMP_critical_name_start(void** word)\n{\n\tacquire_mutex_using_swap((int) &omp_critical_lock);"),
    ('named critical takes no lock', OMP, "void GOMP_critical_name_start(void** word)\n{\n\tacquire_mutex_using_swap((int) word);", "void GOMP_critical_name_start(void** word)\n{"),
    ('atomic takes no lock', OMP, "void GOMP_atomic_start(void)\n{\n\tacquire_mutex_using_swap((int) &omp_atomic_lock);", "void GOMP_atomic_start(void)\n{"),
    ('shared chunks taken without the lock', OMP, "\tint32_t next, end, incr, chunk, left, taken = 0;\n\n\tacquire_mutex_using_swap((int) &w->lock);", "\tint32_t next, end, incr, chunk, left, taken = 0;\n"),
    ('ordered does not wait', OMP, "if (c->holds_chunk)\n\t\twhile (omp_read(&w->ordered_turn) != c->chunk_start)\n\t\t\t;", ";"),
    ('ordered turn not moved on', OMP, "w->ordered_turn = c->chunk_end;", "w->ordered_turn = c->chunk_start;"),
    ('ordered turn passed on without having it', OMP, "while (omp_read(&w->ordered_turn) != c->chunk_start)\n\t\t\t;\n\t\tmemory_fence();", "memory_fence();"),
    ('ring slot taken over too early', OMP, "if (read_shared(&w->tag) == 0 || read_shared(&w->threads_left) == t->team_size)", "if (1)"),
    ('ring wait retries with no wait', OMP, "\t\twhile (read_shared(&w->tag) != tag && read_shared(&w->threads_left) != t->team_size)\n\t\t\t;\n", ""),
    ('every thread is first in a work-share', OMP, "*first = 0;\n\t\t\treturn w;", "*first = 1;\n\t\t\treturn w;"),
    ('nobody is first in single', OMP, "return is_first;\n}\n\n// `single copyprivate`", "return 0;\n}\n\n// `single copyprivate`"),
    ('copyprivate gives no data', OMP, "omp_current_work_share(t)->copyprivate = data;", "(void) data;"),
    ('copyprivate without the barrier', OMP, "omp_current_work_share(t)->copyprivate = data;\n\tomp_barrier(t);", "omp_current_work_share(t)->copyprivate = data;"),
    ('num_threads ignored', OMP, "uint32_t i, size = requested != 0 ? requested : (uint32_t) t->nthreads_var;", "uint32_t i, size = (uint32_t) t->nthreads_var;"),
    ('no clamp to the cores', OMP, "if (size > omp_num_procs)\n\t\tsize = omp_num_procs;", "(void) 0;"),
    ('census assumes all cores', OMP, "if (polls >= OMP_CENSUS_POLLS)\n\t\t\t\treturn;", "{}\n\t\tif (0) return;"),
    ('nested region gets a team', OMP, "if (size <= 1 || t->level > 0)", "if (size <= 1)"),
    ('nested level not undone', OMP, "t->serial_depth--;\n\t\tt->level--;", "t->serial_depth--;"),
    ('worker keeps no settings', OMP, "t->nthreads_var    = omp_read(&omp_team.nthreads_var);", ""),
    ('static chunk ignores thread number', OMP, "from = (c->static_trip * size + id) * chunk;", "from = (c->static_trip * size) * chunk;"),
    ('guided ignores the share', OMP, "if (share > chunk)\n\t\t\t\tchunk = share;", "(void) share;"),
    ('dynamic ignores a smaller last chunk', OMP, "*last  = chunk < left ? next + chunk * incr : end;", "*last  = next + chunk * incr;"),
    ('task copy skipped', OMP, "copy_fn(copy, data);\n\t\tfn(copy);", "fn(data);"),
    ('task not aligned', OMP, "char* copy = (char*) (((uint32_t) raw + align - 1) & ~((uint32_t) align - 1));", "char* copy = raw + 1;"),
    ('lock test always takes', OMP, "return atomic_swap(&lock->word, 1) == 0;", "atomic_swap(&lock->word, 1); return 1;"),
    ('nest lock test ignores other owners', OMP, "if (read_shared(&lock->owner) != me)\n\t{\n\t\tif (atomic_swap(&lock->word, 1) != 0)\n\t\t\treturn 0;", "if (read_shared(&lock->owner) != me)\n\t{\n\t\tatomic_swap(&lock->word, 1);"),
    ('nest unset releases at once', OMP, "if (depth == 0)\n\t{\n\t\tlock->owner = 0;", "if (1)\n\t{\n\t\tlock->owner = 0;"),
    ('FPU left off', OMP, "omp_enable_fpu();\n", ""),
    ('thread-locals not initialized', OMP, "copies[i] = i < initialized ? __tdata_start[i] : 0;", "copies[i] = 0;"),
    ('nesting too deep not caught', OMP, "if (t->serial_depth == OMP_MAX_SERIAL_DEPTH)\n\t\t\tomp_fatal(OMP_FATAL_NESTED_TOO_DEEP);", ""),
    ('workers not stopped at the end', OMP, "omp_stop_workers();\n\tomp_halt_this_core(o0, o1);", "omp_halt_this_core(o0, o1);"),

    ('LDSTUB mutex does not wait', SYNC, "while (atomic_ldstub(lock) != 0)\n\t\twhile (read_shared_byte(lock) != 0)\n\t\t\t;", "(void) atomic_ldstub(lock);"),
    ('SWAP mutex does not wait', SYNC, "while (atomic_swap(lock, 1) != 0)\n\t\twhile (read_shared(lock) != 0)\n\t\t\t;", "(void) atomic_swap(lock, 1);"),
    ('fetch and add without its guard', SYNC, "acquire_mutex_using_ldstub((int) &c->guard);\n\told = read_shared(&c->value);", "old = read_shared(&c->value);"),
    ('ticket lock does not wait', SYNC, "while (read_shared(&l->now_serving) != ticket)\n\t\t;", "(void) ticket;"),
    ('sync barrier does not wait', SYNC, "while (read_shared(&b->sense) != sense)\n\t\t\t;", ";"),
    ('sync barrier count not cleared', SYNC, "b->arrived.value = 0;", ""),
    ('semaphore ignores its count', SYNC, "if (count > 0)\n\t{\n\t\ts->count = count - 1;", "if (1)\n\t{\n\t\ts->count = count - 1;"),
    ('semaphore post returns nothing', SYNC, "s->count = read_shared(&s->count) + 1;", ""),
    ('semaphore waiters keep taking the guard', SYNC, "\t\twhile (read_shared(&s->count) == 0)\n\t\t\t;\n", "\t\t;\n"),

    ('shootdown handler flushes nothing', PLATFORM, "tlb_flush_page(read_shared(&shootdown_va), read_shared(&shootdown_context));", ""),
    ('shootdown handler does not answer', PLATFORM, "__ajit_store_word_mmu_bypass__(number, (uint32_t) &shootdown_done[this_core_id()]);", "(void) number;"),
    ('shootdown does not wait for answers', PLATFORM, "for (tries = 0; read_shared(&shootdown_done[c]) != number; tries++)\n\t\t\tif (tries >= SHOOTDOWN_WAIT_LIMIT)\n\t\t\t{\n\t\t\t\tunanswered++;\n\t\t\t\tbreak;\n\t\t\t}", "(void) tries;"),
    ('shootdown does not flush the starter', PLATFORM, "uint32_t not_sent = 0;\n\n\ttlb_flush_page(va, context);\n", "uint32_t not_sent = 0;\n"),
    ('page flush ignores the context', PLATFORM, "uint32_t current = mmu_context();\n\tmmu_set_context(context);", "uint32_t current = mmu_context();\n\t(void) context;"),
    ('shootdowns not one at a time', PLATFORM, "acquire_mutex_using_ldstub((int) &shootdown_lock);\n\tnumber", "number"),
    ('shootdown send waits for ever', PLATFORM, "if (c != id && !tlb_shootdown_send_ipi(c))\n\t\t\tnot_sent |= 1u << c;", "if (c != id)\n\t\t\tipi_send(c, (void*) IPI_MESSAGE_SHOOTDOWN);"),
    ('IPI left set by its handler', PLATFORM, "__ajit_clear_ipi_interrupt__(PLATFORM_IPI_BASE, id, 0);", ""),
    ('IPI senders keep taking the lock', PLATFORM, "while (ipi_pending(destination_core))\n\t\t\t;\n", ""),
    ('platform lock leaves interrupts on', PLATFORM, "uint32_t level = interrupts_off();\n\tacquire_mutex_using_ldstub((int) lock);", "uint32_t level = 0;\n\tacquire_mutex_using_ldstub((int) lock);"),
    ('console takes no lock', PLATFORM, "uint32_t level = platform_lock(&console_lock);\n\t__ajit_serial_puts_via_bypass__((char*) s, 0xFFFFFFFFu);\n\tplatform_unlock(&console_lock, level);", "__ajit_serial_puts_via_bypass__((char*) s, 0xFFFFFFFFu);"),
    # the threads library, and the preemption hook in crt0_multicore.s
    ('switch spills no windows', THREADS, _SPILL, _STORED_PSR),
    ('switch restores no interrupt level', THREADS, '"\tset\t0x1f00, %l3\\n"', '"\tset\t0x1000, %l3\\n"'),
    ('switch restores no FPU enable', THREADS, '"\tset\t0x1f00, %l3\\n"', '"\tset\t0x0f00, %l3\\n"'),
    # Not here: the switch leaving interrupts on (no PIL 15 while it runs). Every caller in the
    # library, thread_yield(), thread_exit() and the preemption hook, already holds interrupts off,
    # so the switch's own raise is a second defense that no use of the library reaches, and no
    # test can catch its removal (it was caught in no mode).
    ('switch saves no return address', THREADS, '\t"\tst\t%i7, [%i0 + 4]\\n"\n', ''),
    ('switch resumes a thread in the current window', THREADS,
     '"\tand\t%l2, 0x1f, %l3\\n"', '"\trd\t%psr, %l3\\n"\n\t"\tand\t%l3, 0x1f, %l3\\n"'),
    ('preemption saves no FPU registers', THREADS, 'if (interrupted_psr & PSR_EF_BIT)', 'if (0)'),
    ('FPU restore skips %fsr', THREADS, '\\n\\tld [%0 + 128], %%fsr"', '"'),
    ('yield drops the current thread', THREADS,
     "\t\tcore->current->state = THREAD_READY;\n\t\tthreads_enqueue(core, core->current);\n",
     "\t\tcore->current->state = THREAD_READY;\n"),
    ('preemption drops the current thread', THREADS,
     "\tthreads_enqueue(core, core->current);\n\tif (interrupted_psr", "\tif (interrupted_psr"),
    ('queue runs the newest first', THREADS,
     "\tt->next = 0;\n\tif (core->tail)\n\t\tcore->tail->next = t;\n\telse\n\t\tcore->head = t;\n\tcore->tail = t;",
     "\tt->next = core->head;\n\tcore->head = t;\n\tif (!core->tail)\n\t\tcore->tail = t;"),
    ('exited thread done before its stack is free', THREADS,
     "\tcore->exited = core->current;\n\tthreads_switch_to(core, next);",
     "\tcore->current->state = THREAD_DONE;\n\tthreads_switch_to(core, next);"),
    ('finished thread never marked done', THREADS, "\t\tt->state = THREAD_DONE;", "\t\t(void) t;"),
    ('join does not wait', THREADS, "\twhile (!thread_done(t))\n\t\tthread_yield();", "\t(void) t;"),
    ('thread mutex takes no lock', THREADS,
     "\twhile (!try_acquire_mutex_using_ldstub((int) lock))\n\t\tthread_yield();", "\t(void) lock;"),
    ('thread mutex spins without yielding', THREADS,
     "\twhile (!try_acquire_mutex_using_ldstub((int) lock))\n\t\tthread_yield();",
     "\twhile (!try_acquire_mutex_using_ldstub((int) lock))\n\t\t;"),
    ('Timer not started again', THREADS,
     "\tif (threads_tick_counts)\n\t\t__ajit_write_timer_control_register_via_bypass__((threads_tick_counts << 1) | 1u);", ""),
    ('no ticks sent to other cores', THREADS, "ipi_try_send(c, (void*) IPI_MESSAGE_TICK);", ";"),
    ('tick IPI asks for no switch', THREADS, "\tcore->ticks++;\n\tcore->need_switch = 1;", "\tcore->ticks++;"),
    ('MMU context not switched', THREADS,
     "\tif (next->mmu_context != context)\n\t\tmmu_set_context(next->mmu_context);", ""),
    ('interrupt entry never calls the hook', CRT0,
     "\tcall\t%g1\t\t\t! hook(PSR at the interrupt)", "\tnop\t\t\t\t! hook(PSR at the interrupt)"),
    # Not here: the interrupt return keeping the trapped window's CWP. Since the switch resumes
    # every thread in the window it left, that CWP is the current one anyway.
]


def find_tests(root, patterns):
    """The .vprj files under root that match the patterns, in order."""
    found = []
    multicore = os.path.join(root, 'validation', 'multicore')
    every_test = vprj.find_vprj_files(multicore)
    for pattern in patterns:
        for path in every_test:
            test = os.path.relpath(os.path.dirname(path), multicore)
            if fnmatch.fnmatch(test, pattern) and path not in found:
                found.append(path)
    return found


def fails(path, mode):
    """Returns True if the test at this .vprj fails in this mode."""
    executable, extra_env = MODES[mode]
    folder = os.path.dirname(path)
    source, expected = vprj.parse_vprj(path)
    prefix = os.path.join(folder, os.path.splitext(source)[0])
    with open(prefix + '.expected', 'w') as f:
        f.write('\n'.join(expected) + '\n')
    limit = max(200000, vprj.parse_max_cycles(path) or 0)
    result = subprocess.run([executable, prefix + '.hex', prefix + '.expected', str(limit)] + vprj.parse_run_options(path),
                            capture_output=True, text=True, env=dict(os.environ, **extra_env))
    return result.returncode != 0


def build_tests(root, tests):
    """Builds these tests' programs. A program that does not build counts as caught, in every mode."""
    env = vprj.subprocess_env()
    for path in tests:
        folder = os.path.dirname(path)
        source, _ = vprj.parse_vprj(path)
        extension = os.path.splitext(source)[1]
        script = os.path.join(root, 'compiler', 'compile_c.sh' if extension == '.c' else 'assemble.sh')
        run_env = dict(env, COMPILE_OPTIONS=vprj.parse_compile_options(path))
        startup = vprj.parse_startup(path)
        if startup:
            run_env['CRT0'] = startup
        result = subprocess.run([script, os.path.join(folder, source)], capture_output=True, text=True, env=run_env)
        if result.returncode != 0:
            return False
    return True


def check_mutant(mutant, modes, work):
    name, library, text, replacement = mutant
    root = tempfile.mkdtemp(prefix='mutant_', dir=work)
    try:
        copy_repository(root)
        if library:
            path = os.path.join(root, library) if '/' in library else \
                os.path.join(root, 'compiler', 'sparc_common_routines', library)
            with open(path) as f:
                source = f.read()
            if source.count(text) != 1:
                return name, None
            with open(path, 'w') as f:
                f.write(source.replace(text, replacement))
        if library in TESTS_OF:
            patterns = TESTS_OF[library]
        else:   # the unchanged libraries: every test, or one library's (a list of patterns)
            patterns = text or (OMP_TESTS + SYNC_TESTS + PLATFORM_TESTS + THREADS_TESTS)
        tests = find_tests(root, patterns)
        if not build_tests(root, tests):
            return name, {mode: '(does not build)' for mode in modes}
        caught = {}
        for mode in modes:
            caught[mode] = None
            for test in tests:
                if fails(test, mode):
                    caught[mode] = os.path.relpath(os.path.dirname(test), os.path.join(root, 'validation', 'multicore'))
                    break
        return name, caught
    finally:
        shutil.rmtree(root, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--jobs', type=int, default=os.cpu_count())
    ap.add_argument('--only', help='only the changes whose names contain this text')
    ap.add_argument('--modes', nargs='+', default=list(MODES), choices=list(MODES))
    ap.add_argument('--library', choices=list(LIBRARIES),
                    help='only the changes to this library, checked against its own tests')
    args = ap.parse_args()

    work = tempfile.mkdtemp(prefix='sparc_mutants_')
    patterns = []
    if args.library:
        for library in LIBRARIES[args.library]:
            patterns += [p for p in TESTS_OF[library] if p not in patterns]
    name, baseline = check_mutant(('unchanged', None, patterns, ''), args.modes, work)
    broken = {mode: test for mode, test in baseline.items() if test}
    if broken:
        sys.exit('ERROR: the unchanged libraries fail: %s' % broken)
    print('The unchanged libraries pass in every mode: %s' % ', '.join(args.modes))
    sys.stdout.flush()

    mutants = [m for m in MUTANTS if (not args.only or args.only in m[0]) and
               (not args.library or m[1] in LIBRARIES[args.library])]
    not_caught = []
    not_applied = []
    per_mode_misses = {mode: 0 for mode in args.modes}
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for name, caught in pool.map(lambda m: check_mutant(m, args.modes, work), mutants):
            if caught is None:
                not_applied.append(name)
                print('%-44s DID NOT APPLY' % name)
                continue
            count = sum(1 for mode in args.modes if caught[mode])
            print('%-44s %d/%d  %s' % (name, count, len(args.modes),
                                       '  '.join('%s=%s' % (mode, caught[mode] or '-') for mode in args.modes)))
            sys.stdout.flush()
            for mode in args.modes:
                if not caught[mode]:
                    per_mode_misses[mode] += 1
            if count == 0:
                not_caught.append(name)
    shutil.rmtree(work, ignore_errors=True)

    print('%d changes, %d did not apply, %d not caught in any mode' % (len(mutants), len(not_applied), len(not_caught)))
    print('Not caught, per mode: %s' % ', '.join('%s %d' % (mode, per_mode_misses[mode]) for mode in args.modes))
    for name in not_caught:
        print('    NOT CAUGHT: %s' % name)
    good = not not_caught and not not_applied
    print('OVERALL: %s' % ('PASS' if good else 'FAIL'))
    sys.exit(0 if good else 1)


if __name__ == '__main__':
    main()
