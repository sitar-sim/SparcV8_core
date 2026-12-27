# performance_evaluation/

Models and programs for measuring performance. The validation suites
check that a model is correct and give a pass or a fail. The work here
gives measurements instead, of two kinds:

- the speed of the simulator itself, such as the speedup of a parallel
  Sitar run on a many-core host;
- the performance of the simulated systems, such as benchmark workloads
  run on the `multicore`, `sparc_apara` and later configurations, and
  the characterization of those systems.

The models here are built from the configurations in
`model/system_models/` but are not configurations themselves. The
validation suites do not run anything in this folder.

- **`parallel_speedup/`** runs 16 independent copies of the `multicore`
  system in one simulation, enough work per simulated cycle for a
  parallel Sitar run to be faster than a serial one. See its README and
  the [Parallel Simulation](https://sitar-sim.github.io/SparcV8_core/parallel_simulation.html)
  page.
