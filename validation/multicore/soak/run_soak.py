#!/usr/bin/env python3
"""
run_soak.py [--minutes M] [--rounds R] [--sitar-rounds R] [--jobs J] [--first-seed S]

Runs the programs of validation/multicore/soak/ for a long time, to give rare interleavings a
chance to happen. It builds each program with a larger SOAK_ROUNDS and a new SOAK_SEED, in a
temporary folder, and runs it on the cpp_model on many schedules and on the Sitar model, with memory
uncached and cached. It goes on with new seeds until the time is up.

A failure prints the command that runs it again. Exits with 0 if every run passed.

Requires the sparc-elf toolchain, and both multicore models built.
"""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'validation'))
import vprj  # noqa: E402

CONFIG = os.path.join(ROOT, 'model', 'system_models', 'multicore')
CPP = os.path.join(CONFIG, 'cpp_model', 'executable', 'sparc_sim_cpp_multicore')
SITAR = os.path.join(CONFIG, 'sitar_model', 'executable', 'sparc_sim_sitar_multicore')
PROGRAMS = ('openmp_mix', 'openmp_mix_mmu_on', 'sync_mix', 'threads_mix', 'threads_mix_coop')
CYCLES_PER_ROUND = 3000000   # the threads programs need about 2.1 million a round on the sitar_model with the caches off
MIN_CYCLES = 40000000
MODES = (('uncached', []), ('cached', ['--always-cacheable', '--coherent']))


def schedules(seed):
    return ['rr:1', 'rr:4', 'rr:32', 'rr-fixed:1', 'random:%d:1' % seed, 'random:%d:3' % seed, 'random:%d:32' % seed]


def build(program, seed, rounds, folder):
    """Builds a program for a seed, unless that is already done. Returns its prefix."""
    source = os.path.join(HERE, program, program + '.c')
    prefix = os.path.join(folder, '%s_seed%d_rounds%d' % (program, seed, rounds))
    project = os.path.join(HERE, program, program + '.vprj')
    env = vprj.subprocess_env()
    env['CRT0'] = vprj.parse_startup(project)
    env['COMPILE_OPTIONS'] = ' '.join([vprj.parse_compile_options(project), '-DSOAK_ROUNDS=%d' % rounds,
                                       '-DSOAK_SEED=%d' % seed])
    result = subprocess.run([os.path.join(ROOT, 'compiler', 'compile_c.sh'), source, prefix],
                            capture_output=True, text=True, env=env)
    if result.returncode != 0:
        sys.exit('ERROR building %s:\n%s%s' % (program, result.stdout, result.stderr))
    return prefix


def cycle_limit(rounds):
    return max(MIN_CYCLES, rounds * CYCLES_PER_ROUND)


def expected_registers(project):
    """What a .vprj expects of %o0 and %o1, as {(core, register): value}."""
    _, lines = vprj.parse_vprj(project)
    expected = {}
    for line in lines:
        match = re.match(r'REG (?:core(\d+)\.)?(o[01]) (\S+)', line)
        if match:
            expected[(int(match.group(1) or 0), match.group(2))] = int(match.group(3), 16)
    return expected


def run_one(run):
    """One run. Returns (run, passed, cycles, what went wrong). The simulator gives its cycle count
    only when it is not checking results, so this checks them itself."""
    executable, prefix, rounds, options = run
    command = [executable, prefix + '.hex', '', str(cycle_limit(rounds))] + options
    output = subprocess.run(command, capture_output=True, text=True).stdout
    match = re.search(r'halted after (\d+) cycles', output)
    if not match:
        return run, False, 0, 'it did not halt'
    final = {}
    for register in ('o0', 'o1'):
        values = re.findall(r'^%s (0x[0-9a-f]+)$' % register, output, re.M)
        for core, value in enumerate(values):
            final[(core, register)] = int(value, 16)
    name = os.path.basename(prefix).split('_seed')[0]
    wrong = ['core %d %s is %#x, not %#x' % (key[0], key[1], final.get(key, -1), value)
             for key, value in expected_registers(os.path.join(HERE, name, name + '.vprj')).items()
             if final.get(key) != value]
    return run, not wrong, int(match.group(1)), '; '.join(wrong)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--minutes', type=float, default=10.0, help='how long to go on starting runs (default 10)')
    ap.add_argument('--rounds', type=int, default=400, help='rounds per program on the cpp_model (default 400)')
    ap.add_argument('--sitar-rounds', type=int, default=40, help='rounds per program on the Sitar model (default 40)')
    ap.add_argument('--jobs', type=int, default=os.cpu_count(), help='runs at once (default: every processor)')
    ap.add_argument('--first-seed', type=int, default=100, help='the first SOAK_SEED (default 100)')
    ap.add_argument('--programs', nargs='+', default=list(PROGRAMS), choices=list(PROGRAMS),
                    help='only these programs (default: all)')
    args = ap.parse_args()

    deadline = time.time() + args.minutes * 60
    folder = tempfile.mkdtemp(prefix='sparc_soak_')
    runs = total_cycles = longest = failed = reported = 0
    seed = args.first_seed
    seen = set()
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        pending = set()
        while True:
            # Keep every processor busy, adding a new seed's runs when there are too few waiting.
            if time.time() < deadline and len(pending) < args.jobs * 2:
                for program in args.programs:
                    project = os.path.join(HERE, program, program + '.vprj')
                    base = vprj.parse_run_options(project)
                    long_build = build(program, seed, args.rounds, folder)
                    short_build = build(program, seed, args.sitar_rounds, folder)
                    for mode, options in MODES:
                        # The mode's flags are added after the .vprj's own options, without
                        # reordering them, so an option that takes a value keeps it.
                        run_options = base + [option for option in options if option not in base]
                        for schedule in schedules(seed):
                            pending.add(pool.submit(run_one, (CPP, long_build, args.rounds,
                                                              run_options + ['--schedule', schedule])))
                        pending.add(pool.submit(run_one, (SITAR, short_build, args.sitar_rounds, run_options)))
                seed += 1
            if not pending:
                break
            done, pending = concurrent.futures.wait(pending, timeout=5,
                                                    return_when=concurrent.futures.FIRST_COMPLETED)
            for future in done:
                run, passed, cycles, problem = future.result()
                runs += 1
                total_cycles += cycles
                longest = max(longest, cycles)
                if not passed:
                    failed += 1
                    executable, prefix, rounds, options = run
                    print('FAILED %s %s.hex "" %d %s' % (executable, prefix, cycle_limit(rounds), ' '.join(options)))
                    print('    %s' % problem)
                    sys.stdout.flush()
                name = os.path.basename(run[1]).split('_seed')[0]
                seen.add(name)
            # Every 25 runs. A wait in which no run finished does not print the same line again.
            if runs // 25 > reported:
                reported = runs // 25
                print('%d runs, %d failed, %.1f million simulated cycles, seed %d' %
                      (runs, failed, total_cycles / 1e6, seed))
                sys.stdout.flush()
    print('%d runs of %s, seeds %d to %d: %d failed, %.1f million simulated cycles, the longest run %.1f million' %
          (runs, ', '.join(sorted(seen)), args.first_seed, seed - 1, failed, total_cycles / 1e6, longest / 1e6))
    print('OVERALL: %s' % ('PASS' if failed == 0 else 'FAIL'))
    if failed:
        print('The programs, for running the failures again, are in %s' % folder)
    else:
        shutil.rmtree(folder)
    sys.exit(0 if failed == 0 else 1)


if __name__ == '__main__':
    main()
