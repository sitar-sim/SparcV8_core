# validation/sparc_core/

Tests of one SPARC core, on its own or with the MMU, the devices and the
caches. They run on every SPARC configuration, from `core_only` up, and
also on `sparc_apara` and on `multicore` (on core 0 alone, see
`../multicore/README.md`). The component suites inside `c/` need a
configuration that has that component, as their `REQUIRES` files say.

- `asm/` -- hand-written, opcode-level assembly tests, one instruction or
  a small family of instructions each. See `asm/README.md`.
- `c/` -- bare-metal C mini-benchmarks, and the component suites `mmu/`,
  `devices/` and `caches/`. See `c/README.md`.
- `test_simple_ADD/` -- the small example program used throughout the
  docs and by every configuration's `run_simple_test.sh`. See
  `../README.md`.

```bash
python3 validation/run_tests.py validation/sparc_core --config core_only
python3 validation/run_tests.py validation/sparc_core --config core_l1cache_mmu_devices --sitar
```
