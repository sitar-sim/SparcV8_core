#!/usr/bin/env python3
"""
compare_models.py [folder] [--config NAME ...] [--checks NAME ...] [--mode NAME ...] [--threads N ...] [--jobs J] [-v]

Runs each test on two models, or on two builds of one, and compares the
whole final state: every register of every core, all of main memory, the
number of instructions, and what went out through the Serial device. A
.vprj checks only the values its author listed, so this finds what
run_tests.py cannot, such as a store to a wrong address.

The checks:

  cpp-sitar   The cpp_model against the sitar_model. Cycles are not
              compared, since the cpp_model has no timing.
  parallel    The multicore sitar_model built with --openmp, on 2 host
              threads (--threads), against the serial build. Everything
              must be the same, the cycles and all of --stats included.
  one-core    The multicore sitar_model with one core running against
              core_l1cache_mmu_devices. The final state and the cycles
              must be the same.

Some values rightly differ between the cpp_model and the sitar_model,
since the two order things differently in time: how often a core went
round a waiting loop, or which core took a lock first. This script finds
those by itself. It runs the cpp_model in several ways, with different
schedules (Ref Scheduler.h) for a test on several cores, and with
different timer speeds. A value that is the same in all of these does
not depend on the order or on time, and the sitar_model must agree with
it. For a test on several cores it also leaves out what finished calls
and interrupt handlers left behind (Ref leftovers()). TIMING below lists
the tests for which that is not enough, and why.

By default it checks every configuration under all of validation/, and
the multicore tests with the caches off and on (--mode). Long tests
(Ref run_tests.py) need --long. It needs the simulators built, but not
the sparc-elf toolchain. Exits with 0 if nothing differs.
"""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile
import threading

import vprj

SYSTEMS = os.path.join(vprj.REPO_ROOT, 'model', 'system_models')
CONFIGS = ('core_only', 'core_mmu', 'core_mmu_devices', 'core_l1cache_mmu_devices', 'sparc_apara', 'multicore', 'apara')
NWINDOWS = 8          # Ref ImplementationDependent.h
STACK_BYTES = 1 << 20 # each core's stack region, below 0x10000000 (Ref compiler/crt0_multicore.s)
CHECKS = ('cpp-sitar', 'parallel', 'one-core')
# How the cpp_model runs: always in the first list's ways, and in the
# second's only if the sitar_model differs in a value that was the same
# throughout the first.
SEVERAL_CORES = [['--schedule', s] for s in ('rr:1', 'rr:32', 'random:1:3')]
SEVERAL_CORES_MORE = [['--schedule', s, '--timer-tick-divider', d] for s, d in (
    ('rr:2', '1'), ('rr:4', '2'), ('rr:8', '1'), ('rr:100', '3'), ('rr-fixed:1', '1'), ('rr-fixed:16', '2'),
    ('random:2:1', '1'), ('random:3:1', '2'), ('random:4:2', '3'), ('random:5:2', '1'), ('random:6:3', '2'),
    ('random:7:5', '1'), ('random:8:8', '3'), ('random:9:16', '1'), ('random:10:32', '2'), ('random:11:64', '1'),
    ('random:12:100', '2'), ('random:13:200', '1'), ('random:14:400', '1'), ('random:15:1000', '1'))]
ONE_CORE = [['--timer-tick-divider', d] for d in ('1', '3')]
ONE_CORE_MORE = [['--timer-tick-divider', d] for d in ('2', '5', '7', '11', '20', '50')]
MAX_CYCLES = 50000000  # sparc_apara's tests need far more on the sitar_model than their .vprj allows

# Tests with values that depend on order or time in a way the runs above do
# not show. For a test, or a folder of tests: which values, as a pattern for
# the names that this script prints, and why. The cpp_model's engine has no
# speed to vary, so a program that waits for it is listed here.
POLLS = (r' instructions$', 'the core polls the engine until it has finished')
READS_CYCLES = (r'^core0\.(g3|r\[80\])$|^m\[0xffff[ef]..\]$', "the program reads the engine's cycle counter")
INTERRUPTED = (r' instructions$|\.r\[|^m\[0xffff...\]$',
               'an interrupt can arrive at any instruction, and leaves what it found on the stack')
SCHEDULER = (r' in (threads|threads_cores|workers)\+|\.[fg]\d+$|\.fsr$',
             'where the ticks fell decides how often threads changed, and which one ran last')
TIMING = {
    # Tests on several cores.
    'multicore/openmp_mmu/private_page_per_core/private_page_per_core':
        (r' in owner', 'the thread that took each chunk of a dynamic loop'),
    'multicore/threads': SCHEDULER,
    'multicore/examples/threads_sum': SCHEDULER,
    # Tests of the engine.
    'sparc_apara/basic/imem_registers/imem_registers': READS_CYCLES,
    'sparc_apara/basic/run_interrupt/run_interrupt': INTERRUPTED,
    'sparc_apara/interference/host_while_running/host_while_running': POLLS,
    'sparc_apara/interference/shared_counter/shared_counter':
        (r' instructions$|^m\[0xfffffec\]$', 'the core counts how often it polls the engine'),
    'sparc_apara/linalg/saxpy/saxpy': POLLS,
    'sparc_apara/setup/cold_state/cold_state': READS_CYCLES,
    'sparc_apara/setup/offload_interrupt/offload_interrupt': INTERRUPTED,
    'sparc_apara/setup/offload_poll/offload_poll': POLLS,
    'sparc_apara/setup/reload_program/reload_program': POLLS,
}


def simulator(config, model, suffix=''):
    name = 'apara_sim' if config == 'apara' else 'sparc_sim'
    tail = '' if config == 'apara' else '_' + config
    return os.path.join(SYSTEMS, config, model + '_model', 'executable', '%s_%s%s%s' % (name, model, tail, suffix))


class Cpus:
    """Shares out the host's CPUs. A parallel simulation takes one for each
    of its threads: with more threads than CPUs, the barriers between
    them make it hundreds of times slower."""

    def __init__(self, count):
        self.free = self.count = count
        self.changed = threading.Condition()

    def run(self, command, threads=1):
        threads = min(threads, self.count)
        with self.changed:
            self.changed.wait_for(lambda: self.free >= threads)
            self.free -= threads
        try:
            # Only the options below count, not what the user's environment sets. A
            # waiting thread soon gives up its CPU, in case something else needs it.
            env = {k: v for k, v in os.environ.items() if not k.startswith(('SPARC_', 'OMP_', 'GOMP_'))}
            env['GOMP_SPINCOUNT'] = '1000'
            return subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env)
        finally:
            with self.changed:
                self.free += threads
                self.changed.notify_all()


CPUS = Cpus(os.cpu_count() or 1)


def relative(path):
    return os.path.splitext(os.path.relpath(path, vprj.VALIDATION_ROOT))[0]


class Run:
    """One simulation: what it printed, and its final state as a dict."""

    def __init__(self, config, model, test, options, threads=None):
        source, _ = vprj.parse_vprj(test)
        hex_file = os.path.splitext(os.path.join(os.path.dirname(test), source))[0] + '.hex'
        limit = max(MAX_CYCLES, vprj.parse_max_cycles(test) or 0)
        has_serial = 'devices' in vprj.config_components(config)
        with tempfile.TemporaryDirectory(prefix='compare_models_') as folder:
            dump, serial = os.path.join(folder, 'state'), os.path.join(folder, 'serial')
            command = [simulator(config, model, '_openmp' if threads else ''), hex_file, '', str(limit), '--dump-state', dump]
            command += options + vprj.parse_run_options(test)  # the test's own options win
            command += ['--threads', str(threads)] if threads else []
            self.command = ' '.join(command[:4] + command[6:]).replace("  ", " '' ")
            command += ['--stats'] + (['--serial-out', serial] if has_serial else [])
            result = CPUS.run(command, threads or 1)
            self.printed = result.stdout.decode('latin-1')
            self.state = {}
            if not os.path.isfile(dump):
                self.error = (self.printed + result.stderr.decode('latin-1')).strip()[-300:] or 'no final state'
                return
            with open(dump) as f:
                for line in f:
                    words = line.split()
                    if words[0] == 'CORE':
                        self.state['core%s halted' % words[1]] = words[2]
                        self.state['core%s instructions' % words[1]] = words[3]
                    elif words[0] == 'MEM':
                        self.state['m[%s]' % words[1]] = words[2]
                    else:
                        self.state[' '.join(words[:-1]).replace('REG ', '')] = words[-1]
            if has_serial and os.path.isfile(serial):
                with open(serial, 'rb') as f:
                    self.state['serial output'] = repr(f.read())
        halted = [v for k, v in self.state.items() if k.endswith(' halted')]
        self.error = None if halted and set(halted) == {'1'} else 'did not halt within %d cycles' % limit


def differences(a, b, ignore=()):
    """What differs between two states: [(name, value in a, value in b)]. A
    memory word that is not in a state is 0."""
    return [(name, a.get(name, '0x0'), b.get(name, '0x0')) for name in sorted(set(a) | set(b))
            if name not in ignore and a.get(name, '0x0') != b.get(name, '0x0')]


def with_variables(found, test):
    """The differences, with the name of the variable that a memory word is
    in, from the symbol table in the test's .objdump."""
    source, _ = vprj.parse_vprj(test)
    objdump = os.path.splitext(os.path.join(os.path.dirname(test), source))[0] + '.objdump'
    variables = []
    if found and os.path.isfile(objdump):
        with open(objdump) as f:
            for m in re.finditer(r'^ *\d+: ([0-9a-f]{8}) +(\d+) OBJECT +\w+ +\w+ +\w+ (\S+)$', f.read(), re.M):
                variables.append((int(m.group(1), 16), int(m.group(2)), m.group(3)))
    named = []
    for name, one, two in found:
        if name.startswith('m['):
            address = int(name[2:-1], 16)
            for start, size, variable in variables:
                if start <= address < start + size:
                    name += ' in %s+0x%x' % (variable, address - start)
                    break
        named.append((name, one, two))
    return named


def timing_pattern(test):
    """The pattern of the TIMING entry for a test or a folder above it."""
    for place, (pattern, _) in TIMING.items():
        if (relative(test) + '/').startswith(place + '/'):
            return pattern
    return None


def without_threads(printed):
    """What a run printed, without the block of --stats that says which
    host thread ran each module."""
    return re.sub(r'\n=== threads ===\n.*?(?=\n=== core 0)', '', printed, flags=re.S)


def same_model(one, two, test, statistics):
    """The comparison of two builds that must agree in everything."""
    if one.error or two.error:
        return [(run.command, run.error, '') for run in (one, two) if run.error], 0
    found = differences(one.state, two.state)
    if statistics and not found and without_threads(one.printed) != without_threads(two.printed):
        found = [('--stats', 'differ', '')]
    return with_variables(found, test), 0


def cpp_sitar(sitar, config, test, options, several_cores):
    """The comparison of the two models. Returns (differences, number of
    values left out because they depend on the order or on time)."""
    first, more = [[]], []
    if several_cores:
        first, more = SEVERAL_CORES, SEVERAL_CORES_MORE
    elif 'devices' in vprj.config_components(config):
        first, more = ONE_CORE, ONE_CORE_MORE
    if sitar.error:
        return [(sitar.command, sitar.error, '')], 0
    left_out = {'CYCLES'} | (leftovers(sitar.state) if several_cores else set())
    varies, reference, found = set(), None, []
    for ways in (first, more):
        for way in ways:
            run = Run(config, 'cpp', test, options + way)
            if run.error:
                return [(run.command, run.error, '')], len(varies)
            if several_cores:
                left_out |= leftovers(run.state)
            reference = reference or run
            varies |= {name for name, _, _ in differences(reference.state, run.state, left_out)}
            if ways is more:
                found = [f for f in found if f[0] not in varies | left_out]
                if not found:
                    break
        if ways is first:
            found = differences(reference.state, sitar.state, left_out | varies)
            pattern = timing_pattern(test)
            if pattern:
                listed = {f[0].split(' in ')[0] for f in with_variables(found, test) if re.search(pattern, f[0])}
                found = [f for f in found if f[0] not in listed]
        if not found:
            break
    return with_variables(found, test), len(varies)


def leftovers(state):
    """The values that no program can use any more, once every core has
    halted: the register windows of calls that have returned, and memory
    below each core's stack pointer. How deep a stack once went depends on
    where interrupts arrived. A core halts in the window of its `ta 0`
    trap, one below its program's, so its program's %sp is this window's
    %fp."""
    names = set()
    stacks = {}
    for core in {name.split('.')[0] for name in state if name.startswith('core') and '.' in name}:
        def register(name):
            return int(state[core + '.' + name], 16)
        current, invalid = register('psr') & 31, register('wim')
        live = {(current * 16 + n) % (16 * NWINDOWS) for n in range(24)}
        window = (current + 1) % NWINDOWS
        while window != current and not invalid >> window & 1:
            live |= {(window * 16 + n) % (16 * NWINDOWS) for n in range(24)}
            window = (window + 1) % NWINDOWS
        names |= {'%s.r[%d]' % (core, n) for n in range(16 * NWINDOWS) if n not in live}
        pointer = register('r[%d]' % ((current * 16 + 22) % (16 * NWINDOWS)))
        if 0x10000000 - 4 * STACK_BYTES <= pointer < 0x10000000:
            stacks[pointer // STACK_BYTES] = pointer
    for name in state:
        if name.startswith('m['):
            address = int(name[2:-1], 16)
            if address < stacks.get(address // STACK_BYTES, 0):
                names.add(name)
    return names


class AparaPrograms:
    """The tests of the engine alone. Its simulators read other files than
    the SPARC ones, which its own runner prepares."""

    def __init__(self):
        sys.path.insert(0, os.path.join(vprj.VALIDATION_ROOT, 'apara'))
        import run_tests
        self.runner = run_tests
        self.prepared = {}

    def prepare(self, test):
        """False for a test of the assembler, which runs nothing. Not safe
        from several threads: the C compiler is not."""
        try:
            self.prepared[test] = self.runner.prepare(test)
        except self.runner.Skip:
            return False
        return True

    def final_state(self, model, test):
        folder, settings, threads = self.prepared[test]
        command = [simulator('apara', model)] + self.runner.sim_args(folder, threads) + ['--dump-results', '-']
        if settings['MAX_CYCLES']:
            command += ['--max-bundles' if model == 'cpp' else '--max-cycles', settings['MAX_CYCLES']]
        lines = CPUS.run(command).stdout.decode().splitlines()
        state = {}
        for line in lines[lines.index('! APARA engine final state') + 1:]:
            name, _, value = line.rpartition(' ')
            state[name] = value
        return state

    def compare(self, test):
        found = differences(self.final_state('cpp', test), self.final_state('sitar', test))
        return [('cpp-sitar', found, 0)]


def is_long(test, root):
    folder = vprj.long_folder(test)
    return folder and not (os.path.abspath(root) + os.sep).startswith(folder + os.sep)


def compare_test(config, mode, test, checks, threads):
    """Every check of one test on one configuration, in one cache mode.
    Returns [(check, differences, number of values left out)]."""
    several = 'multicore' in vprj.requirements(test)
    options = ['--always-cacheable'] if mode == 'cached' else []
    alone = list(options)
    if config == 'multicore':
        options += (['--coherent'] if mode == 'cached' else []) + ([] if several else ['--run-cores', '1'])
    results = []
    sitar = Run(config, 'sitar', test, options)
    if 'cpp-sitar' in checks:
        results.append(('cpp-sitar',) + cpp_sitar(sitar, config, test, options, several))
    if 'parallel' in checks:
        for n in threads:
            results.append(('parallel, %d threads' % n,) + same_model(sitar, Run(config, 'sitar', test, options, n), test, True))
    if 'one-core' in checks:
        results.append(('one-core',) + same_model(Run('core_l1cache_mmu_devices', 'sitar', test, alone), sitar, test, False))
    return results


def plan(args):
    """The tests to compare: [(configuration, mode, test, checks, function)]."""
    tasks = []
    tests = [t for t in vprj.find_vprj_files(args.root) if args.long or not is_long(t, args.root)]
    apara = None
    for config in args.config:
        for test in tests:
            need = vprj.requirements(test)
            if need - vprj.config_components(config):
                continue
            checks = {'cpp-sitar'}
            if config == 'multicore':
                checks.add('parallel' if 'multicore' in need else 'one-core')
            checks &= set(args.checks)
            if not checks:
                continue
            if config == 'apara':
                apara = apara or AparaPrograms()
                if apara.prepare(test):
                    tasks.append((config, '', test, checks, lambda t=test: apara.compare(t)))
                continue
            for mode in args.mode if config in ('multicore', 'core_l1cache_mmu_devices') else ('',):
                tasks.append((config, mode, test, checks, lambda c=config, m=mode, t=test, k=checks:
                              compare_test(c, m, t, k, args.threads)))
    return tasks


def needed_simulators(tasks):
    need = set()
    for config, _, _, checks, _ in tasks:
        need.add(simulator(config, 'sitar'))
        if 'cpp-sitar' in checks:
            need.add(simulator(config, 'cpp'))
        if 'parallel' in checks:
            need.add(simulator(config, 'sitar', '_openmp'))
        if 'one-core' in checks:
            need.add(simulator('core_l1cache_mmu_devices', 'sitar'))
    return sorted(need)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('root', nargs='?', default=vprj.VALIDATION_ROOT, help='folder to search for tests (default: validation/)')
    ap.add_argument('--config', nargs='+', choices=CONFIGS, default=CONFIGS)
    ap.add_argument('--checks', nargs='+', choices=CHECKS, default=CHECKS)
    ap.add_argument('--mode', nargs='+', choices=('uncached', 'cached'), default=('uncached', 'cached'),
                    help='the cache mode, for configurations with caches (default: both)')
    ap.add_argument('--long', action='store_true', help='also the long tests')
    ap.add_argument('--threads', type=int, nargs='+', default=[2], help='host threads for the parallel check (default: 2)')
    ap.add_argument('--jobs', type=int, default=CPUS.count, help='host CPUs to use (default: all)')
    ap.add_argument('-v', '--verbose', action='store_true', help='list every comparison, and every difference')
    args = ap.parse_args()
    CPUS.free = CPUS.count = max(1, args.jobs)

    tasks = plan(args)
    if not tasks:
        sys.exit('No tests to compare under %s' % args.root)
    missing = [s for s in needed_simulators(tasks) if not os.path.isfile(s)]
    if missing:
        sys.exit('error: these simulators are not built (Ref each build.sh):\n  ' + '\n  '.join(missing))

    print('%d runs of tests to compare, on %d CPUs. Differences are listed as they are found.' % (len(tasks), CPUS.count), flush=True)
    # The longest first, so that no long one is left to run alone at the end.
    tasks.sort(key=lambda task: -(vprj.parse_max_cycles(task[2]) or 0) if task[0] != 'apara' else 0)
    pool = concurrent.futures.ThreadPoolExecutor(CPUS.count)
    running = {pool.submit(task[4]): task for task in tasks}
    totals = {}
    different = 0
    for done in concurrent.futures.as_completed(running):
        config, mode, test, _, _ = running[done]
        for check, found, varying in done.result():
            name = '%s%s: %s' % (config, ', ' + mode if mode else '', check)
            total = totals.setdefault(name, [0, 0, 0])
            total[0] += not found
            total[1] += 1
            total[2] += varying > 0
            different += bool(found)
            if found or args.verbose:
                print('[%s] %s: %s%s' % ('DIFFERENT' if found else 'SAME', name, relative(test),
                                         ' (%d values depend on order or time)' % varying if varying else ''), flush=True)
            shown = found if args.verbose else found[:8]
            for item, one, two in shown:
                print('    %s: %s, %s' % (item, one, two), flush=True)
            if len(found) > len(shown):
                print('    and %d more' % (len(found) - len(shown)))
    print()
    for name in sorted(totals):
        same, count, varying = totals[name]
        print('%-55s %d/%d the same%s' % (name, same, count,
              ' (%d with values that depend on order or time)' % varying if varying else ''))
    print('OVERALL: %s' % ('PASS' if not different else 'FAIL, %d comparisons differ' % different))
    return 0 if not different else 1


if __name__ == '__main__':
    sys.exit(main())
