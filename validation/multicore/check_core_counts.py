#!/usr/bin/env python3
"""
check_core_counts.py [--cores 1 2 3] [--models cpp sitar] [--work-dir DIR] [--keep]

Runs validation/multicore/ on models built with NUM_CORES other than 4. The suite's expected
results assume four cores, so this works on a temporary copy of the repository. In the copy it:

  1. sets NUM_CORES in the multicore configuration and builds both models,
  2. builds each C test with -DNUM_CORES=n -DTEAM=n,
  3. drops the expected results of cores the model does not have, and the expected memory and
     console output, which are written for four cores,
  4. runs the tests with the usual runner.

It then runs the same programs on the repository's own four-core build, with --run-cores n. Each
run uses both the default mode and coherent, cached memory.

Nothing in the repository itself changes. NOT_AT below lists the tests that cannot work at some
core counts, and why. Any other failure is a real one, and makes this script fail.

Requires the sparc-elf toolchain, and the `sitar` command for the Sitar models.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))

# Tests that cannot work at some core counts: the counts, and why. The rest of the suite adapts.
FOUR_CORES = {1, 2, 3}
ONE_CORE = {1}
OPENMP_NEEDS_TWO = 'one thread waits for another, or the test expects a team of one to be an active region'
NOT_AT = {
    'atomics/ldstub_neighbour_bytes':            (FOUR_CORES, 'the word it checks holds a byte from each of four cores'),
    'atomics/swap_keeps_every_value':            (FOUR_CORES, 'counts five values, one from each core and one in memory'),
    'atomics/unmapped_address':                  (FOUR_CORES, 'core 3 is the one that uses the unmapped address'),
    'coherence/snoop_filter':                    (FOUR_CORES, 'written in assembly, for four cores'),
    'devices/scratch_pad_across_cores':          (FOUR_CORES, 'the word it checks holds a byte from each of four cores'),
    'interrupts/ipi_from_core0':                 (FOUR_CORES, 'checks cores 1 to 3 by number'),
    'interrupts/ipi_ping_pong':                  ({1, 3}, 'the cores play in pairs'),
    'examples/parallel_matmul':                  ({3}, 'the example divides its rows evenly, and 3 does not divide them'),
    'examples/parallel_sum':                     ({3}, 'the example divides its numbers evenly, and 3 does not divide them'),
    'interrupts/handler_takes_the_same_lock':    (ONE_CORE, 'needs another core'),
    'coherence/litmus_iriw':                     (ONE_CORE, 'needs another core'),
    'coherence/litmus_lb':                       (ONE_CORE, 'needs another core'),
    'coherence/litmus_sb':                       (ONE_CORE, 'needs another core'),
    'mmu_coherence/pte_keeps_both_bits':         (ONE_CORE, 'needs another core'),
    'mmu_coherence/pte_update_through_stale_tlb': (ONE_CORE, 'needs another core'),
    'tlb_shootdown/core_that_does_not_answer':   (ONE_CORE, 'needs another core, to not answer'),
    'openmp/locks':                              (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp/nested_and_orphaned':                (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp/ordered_loops':                      (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp/parallel_team':                      (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp/sync_constructs':                    (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp_mmu/locks':                          (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp_mmu/nested_and_orphaned':            (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp_mmu/ordered_loops':                  (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp_mmu/parallel_team':                  (ONE_CORE, OPENMP_NEEDS_TWO),
    'openmp_mmu/sync_constructs':                (ONE_CORE, OPENMP_NEEDS_TWO),
}


# A .vprj's limit is set for four cores. With fewer, an OpenMP program also waits at startup for the
# cores that never arrive, and uncached on the sitar_model that takes millions of cycles.
MIN_CYCLE_LIMIT = 30000000
CACHED = {'SPARC_ALWAYS_CACHEABLE': '1', 'SPARC_COHERENT': '1'}


def sh(command, cwd, env=None):
    return subprocess.run(command, cwd=cwd, env=env, capture_output=True, text=True)


def copy_repository(destination):
    skip = shutil.ignore_patterns('build', 'executable', '__pycache__', 'toolchain', '*.o', '*.elf',
                                  '*.objdump', '*.hex', '*.expected')
    shutil.copytree(os.path.join(ROOT, 'model'), os.path.join(destination, 'model'), ignore=skip)
    shutil.copytree(os.path.join(ROOT, 'compiler'), os.path.join(destination, 'compiler'), ignore=skip)
    toolchain = os.path.join(ROOT, 'compiler', 'toolchain')
    if os.path.isdir(toolchain):
        os.symlink(toolchain, os.path.join(destination, 'compiler', 'toolchain'))
    os.makedirs(os.path.join(destination, 'validation', 'sparc_core', 'c'))
    for name in ('build_hex.py', 'run_tests.py', 'vprj.py'):
        shutil.copy(os.path.join(ROOT, 'validation', name), os.path.join(destination, 'validation', name))
    shutil.copytree(os.path.join(ROOT, 'validation', 'multicore'),
                    os.path.join(destination, 'validation', 'multicore'), ignore=skip)
    shutil.copytree(os.path.join(ROOT, 'validation', 'sparc_core', 'c', 'mmu'),
                    os.path.join(destination, 'validation', 'sparc_core', 'c', 'mmu'), ignore=skip)


def replace_once(path, pattern, replacement):
    with open(path) as f:
        text = f.read()
    text, count = re.subn(pattern, replacement, text, flags=re.M)
    if count != 1:
        sys.exit('ERROR: expected one match of %r in %s' % (pattern, path))
    with open(path, 'w') as f:
        f.write(text)


def set_core_count(destination, cores):
    config = os.path.join(destination, 'model', 'system_models', 'multicore')
    replace_once(os.path.join(config, 'cpp_model', 'src', 'MulticoreConfig.h'),
                 r'const unsigned int NUM_CORES = \d+;', 'const unsigned int NUM_CORES = %d;' % cores)
    replace_once(os.path.join(config, 'sitar_model', 'src', 'System.sitar'),
                 r'parameter int  NUM_CORES = \d+', 'parameter int  NUM_CORES = %d' % cores)


def test_name(vprj_path):
    return os.path.splitext(os.path.basename(vprj_path))[0]


def test_path(vprj_path, destination):
    return os.path.relpath(os.path.dirname(vprj_path), os.path.join(destination, 'validation', 'multicore'))


def adapt_tests(destination, cores):
    """Adjusts each .vprj for this core count, and removes the tests that cannot run."""
    defines = '-DNUM_CORES=%d -DTEAM=%d' % (cores, cores)
    root = os.path.join(destination, 'validation', 'multicore')
    left_out = []
    for folder, _, files in os.walk(root):
        for name in files:
            if not name.endswith('.vprj'):
                continue
            path = os.path.join(folder, name)
            relative = test_path(path, destination)
            if cores in NOT_AT.get(relative, (set(),))[0]:
                left_out.append(relative)
                shutil.rmtree(folder)
                break
            with open(path) as f:
                lines = f.read().split('\n')
            kept = []
            for line in lines:
                match = re.match(r'core(\d+)\.', line)
                if match and int(match.group(1)) >= cores:
                    continue
                # Shared memory and console output give counts written for four cores. The
                # program's own checks, which NUM_CORES and TEAM scale, still apply.
                if cores != 4 and re.match(r'(m\[|serial_lines\b|serial_out\b)', line):
                    continue
                kept.append(line)
            text = '\n'.join(kept)
            if re.search(r'^SOURCES\s*=\s*\S+\.c\s*$', text, re.M):
                if re.search(r'^COMPILE_OPTIONS\s*=', text, re.M):
                    text = re.sub(r'^(COMPILE_OPTIONS\s*=.*)$', r'\1 ' + defines, text, flags=re.M)
                else:
                    text = re.sub(r'^(SOURCES\s*=.*)$', r'\1\nCOMPILE_OPTIONS = ' + defines, text, flags=re.M)
            with open(path, 'w') as f:
                f.write(text)
    return left_out


def failures(output):
    return sorted(re.findall(r'^\[FAIL\] \S*validation/multicore/(.*)/[^/]+\.vprj', output, re.M))


def run_suite(runner_root, destination, model, extra_env):
    command = [sys.executable, os.path.join(runner_root, 'validation', 'run_tests.py'),
               os.path.join(destination, 'validation', 'multicore'), '--config', 'multicore',
               '--max-cycles', str(MIN_CYCLE_LIMIT), '--long']
    if model == 'sitar':
        command.append('--sitar')
    output = sh(command, destination, dict(os.environ, **extra_env))
    text = output.stdout + output.stderr
    summary = [line for line in text.strip().split('\n') if 'tests passed' in line]
    return failures(text), summary[-1].strip() if summary else text[-300:]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--cores', type=int, nargs='+', default=[1, 2, 3], choices=[1, 2, 3, 4])
    ap.add_argument('--models', nargs='+', default=['cpp', 'sitar'], choices=['cpp', 'sitar'])
    ap.add_argument('--work-dir', help='where to make the copies (default: a new temporary folder)')
    ap.add_argument('--keep', action='store_true', help='keep the copies afterwards')
    args = ap.parse_args()

    work = args.work_dir or tempfile.mkdtemp(prefix='sparc_core_counts_')
    all_good = True
    for cores in args.cores:
        destination = os.path.join(work, 'cores_%d' % cores)
        if os.path.exists(destination):
            shutil.rmtree(destination)
        os.makedirs(destination)
        copy_repository(destination)
        set_core_count(destination, cores)
        left_out = adapt_tests(destination, cores)

        built = sh([sys.executable, 'validation/build_hex.py', 'validation/multicore'], destination)
        if built.returncode != 0:
            print(built.stdout[-3000:])
            sys.exit('ERROR: the tests did not build for %d cores' % cores)

        for model in args.models:
            folder = os.path.join(destination, 'model', 'system_models', 'multicore',
                                  'cpp_model' if model == 'cpp' else 'sitar_model')
            result = sh(['./build.sh'], folder)
            if result.returncode != 0:
                print(result.stdout[-3000:] + result.stderr[-3000:])
                sys.exit('ERROR: the %s model did not build for %d cores' % (model, cores))
            for runner_root, how, extra in ((destination, 'NUM_CORES=%d' % cores, {}),
                                            (ROOT, '--run-cores %d' % cores, {'SPARC_RUN_CORES': str(cores)})):
                for mode, mode_env in (('default', {}), ('cached', CACHED)):
                    bad, summary = run_suite(runner_root, destination, model, dict(extra, **mode_env))
                    print('%-14s %-5s %-7s %s, %d left out' % (how, model, mode, summary, len(left_out)))
                    for name in bad:
                        print('    FAILED %s' % name)
                    all_good = all_good and not bad
                    sys.stdout.flush()
    if not args.keep and not args.work_dir:
        shutil.rmtree(work)
    print('OVERALL: %s' % ('PASS' if all_good else 'FAIL'))
    sys.exit(0 if all_good else 1)


if __name__ == '__main__':
    main()
