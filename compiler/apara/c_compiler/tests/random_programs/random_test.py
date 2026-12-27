#!/usr/bin/env python3
"""Random programs, compiled, run, and compared with the host's C.

    python3 random_test.py --seeds 0:500       # these seeds
    python3 random_test.py --minutes 10        # new seeds, for this long
    python3 random_test.py --reduce 1234       # make a failing seed's program small
    python3 random_test.py --file prog.c       # judge one program

A program that fails is worth keeping. Reduce it, fix the compiler, and
put the small program in found/, whose programs every run judges again.
"""
import argparse
import multiprocessing
import os
import re
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
sys.path.insert(0, HERE)
import support  # noqa: E402,F401
import generator  # noqa: E402
import judge  # noqa: E402


def try_program(src):
    """Returns (verdict, message)."""
    try:
        return judge.judge(src), ''
    except judge.Failure as e:
        return e.args
    except Exception as e:   # the compiler or a checker broke down
        return 'crash', '%s: %s' % (type(e).__name__, e)


def try_seed(seed):
    return (seed,) + tuple(try_program(generator.program(seed)))


def found():
    folder = os.path.join(HERE, 'found')
    return sorted(os.path.join(folder, f) for f in os.listdir(folder) if f.endswith('.c'))


def campaign(seeds, jobs, seconds=None):
    """Judges the seeds, up to 20 failures. Returns ({verdict: count}, [(seed, verdict, message)])."""
    counts, failures, start = {}, [], time.time()
    with multiprocessing.Pool(jobs) as pool:
        for seed, verdict, message in pool.imap_unordered(try_seed, seeds, chunksize=4):
            counts[verdict] = counts.get(verdict, 0) + 1
            if verdict not in ('ok', 'too large'):
                failures.append((seed, verdict, message))
                print('seed %d: %s: %s' % (seed, verdict, message))
                sys.stdout.flush()
            if len(failures) == 20 or (seconds and time.time() - start > seconds):
                pool.terminate()
                break
    return counts, failures


# ----------------------------------------------------------------------
# Making a failing program small
# ----------------------------------------------------------------------


def blocks(lines):
    """(first, last) line numbers of each { ... } that spans lines."""
    out = []
    for i, l in enumerate(lines):
        if l.rstrip().endswith('{') and not l.strip().startswith('}'):
            depth = 0
            for j in range(i, len(lines)):
                depth += lines[j].count('{') - lines[j].count('}')
                if depth == 0:
                    out.append((i, j))
                    break
    return out


def reduce_program(src, seconds=120):
    """Removes lines, blocks and parts of expressions, as long as the
    program still fails in the same way."""
    start = time.time()
    kind = try_program(src)[0]
    if kind in ('ok', 'too large'):
        return src, kind
    fails = lambda ls: time.time() - start < seconds and try_program('\n'.join(ls))[0] == kind
    lines, changed = src.split('\n'), True
    while changed and time.time() - start < seconds:
        changed = False
        for i, j in blocks(lines):
            for shorter in (lines[:i] + lines[j + 1:], lines[:i] + lines[i + 1:j] + lines[j + 1:]):
                if fails(shorter):
                    lines, changed = shorter, True
                    break
            if changed:
                break
        if changed:
            continue
        n = max(1, len(lines) // 2)
        while n >= 1:
            i = 0
            while i < len(lines):
                shorter = lines[:i] + lines[i + n:]
                if fails(shorter):
                    lines, changed = shorter, True
                else:
                    i += n
            n //= 2
        for k in range(len(lines)):
            again = True
            while again:
                again = False
                for m in re.finditer(r'\(([^()]*(?:\([^()]*\))?[^()]*)\)', lines[k]):
                    if re.match(r'(u?int\d+_t|float|double|void)\b', m.group(1)):
                        continue
                    parts = re.split(r' (?:[-+*&|^/%]|<<|>>|[<>=!]=|<|>|&&|\|\||\?|:) ', m.group(1))
                    for part in ['0L', '1L'] + (parts if len(parts) > 1 else []):
                        if len(part) >= len(m.group(0)):
                            continue
                        shorter = list(lines)
                        shorter[k] = lines[k][:m.start()] + part + lines[k][m.end():]
                        if fails(shorter):
                            lines, again, changed = shorter, True, True
                            break
                    if again:
                        break
    return '\n'.join(lines), kind


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--seeds', help='first:last')
    ap.add_argument('--minutes', type=float)
    ap.add_argument('--reduce', type=int, metavar='SEED')
    ap.add_argument('--file')
    ap.add_argument('-j', '--jobs', type=int, default=max(1, min(4, (os.cpu_count() or 1) - 1)))
    a = ap.parse_args()
    if a.reduce is not None or a.file:
        src = open(a.file).read() if a.file else generator.program(a.reduce)
        if a.reduce is not None:
            src, _ = reduce_program(src)
            print(src)
        print('%s %s' % tuple(try_program(src)))
        return 0
    if a.seeds:
        lo, hi = (int(x) for x in a.seeds.split(':'))
        seeds, seconds = range(lo, hi), None
    else:
        first = int(time.time()) * 1000    # seeds not used before
        seeds, seconds = range(first, first + 10 ** 7), 60 * (a.minutes or 1)
    counts, failures = campaign(seeds, a.jobs, seconds)
    print(', '.join('%d %s' % (n, k) for k, n in sorted(counts.items(), key=lambda x: -x[1])))
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main())
