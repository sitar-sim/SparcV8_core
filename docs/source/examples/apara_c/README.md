# docs/source/examples/apara_c/

The example programs of [Writing C for the Engine](../../apara/c_tutorial.md),
the tutorial on programming the APARA engine in C.

- `engine/`: Part 1, programs for the engine on its own. Each `.vprj`
  checks a program's results with `validation/apara/run_tests.py`.
- `system/`: Part 2, a SPARC program (`layer.c`) that offloads a C kernel
  (`layer_kernel.c`) to the engine's four threads. `layer.vprj` is a test
  for `validation/run_tests.py --config sparc_apara`.

Only the sources are kept here. The tutorial copies them into a working
folder of its own, and builds them there. This folder is not part of the
validation suite.
