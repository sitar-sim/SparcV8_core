# log_viewer/

A small, self-contained browser tool for viewing SPARC V8 instruction
and state traces. The traces are written by `CoreLogger`
(`model/cpp_common_code/CoreLogger.h`). Every configuration's
`cpp_model` and `sitar_model` uses it, since both drive the same
`SparcCore`, so both write the same trace format.

## What's here

- **`viewer.html`** is the viewer itself. It is a single HTML file, with
  no build step and no external dependencies. It works entirely
  offline, and nothing is fetched from the network. It opens directly
  in any modern browser.
- **`test_simple_ADD.log`** and **`test_simple_ADD.objdump`** are
  symlinks to a small sample trace and its matching disassembly. They
  come from the bundled `test_simple_ADD` example (see below and
  `../validation/README.md`), so the viewer can be tried without
  building or running anything first. They keep the example's name,
  rather than `sim_trace.*`, because they are the same files that the
  walkthroughs elsewhere produce.

## Trace format

The trace is tab-separated, with one row per architectural event
(`FETCH`, `TRAP_RAISED`, `TRAP_ENTER`, `MEM_READ`, `MEM_WRITE`,
`ATOMIC`, `RESET`, `ANNUL`, `HALT`, or a generic one-off). Each row has
`seq`, `time`, `pc`, `event` and `detail`, followed by the entire
current-window processor state, with the PSR fields named and in binary
and the general registers in hex. `CoreLogger.h` says exactly what each
event logs, and why. The viewer requires only the columns `seq`, `time`,
`pc`, `event` and `detail`. It ignores any extra columns that a future
trace source adds.

## Viewing a trace

1. Build the cpp model with logging enabled, and run a test program:
   ```sh
   model/system_models/core_only/cpp_model/build.sh --logging
   model/system_models/core_only/cpp_model/executable/sparc_sim_cpp_core_only_logging \
       validation/sparc_core/test_simple_ADD/test_simple_ADD.hex
   ```
   This writes `test_simple_ADD.log` into the current directory. A
   trace file is always named after the hex file that ran.
2. Open `log_viewer/viewer.html` in a browser, by double-clicking it,
   or with `open log_viewer/viewer.html` or `xdg-open
   log_viewer/viewer.html`.
3. Click **Load trace** and pick `test_simple_ADD.log`. Then click
   **Load objdump** and pick
   `validation/sparc_core/test_simple_ADD/test_simple_ADD.objdump`, the matching
   disassembly (see `../validation/README.md`).

### Example: viewing the bundled `test_simple_ADD` example

From the repository root:

```sh
model/system_models/core_only/cpp_model/build.sh --logging
model/system_models/core_only/cpp_model/executable/sparc_sim_cpp_core_only_logging \
    validation/sparc_core/test_simple_ADD/test_simple_ADD.hex
open log_viewer/viewer.html   # or: xdg-open log_viewer/viewer.html
```

Then, in the viewer, load `test_simple_ADD.log` with **Load trace**,
and `validation/sparc_core/test_simple_ADD/test_simple_ADD.objdump` with **Load
objdump**. The trace is in the repository root, since the commands
above ran there.

### The same, with the sitar model

```sh
model/system_models/core_only/sitar_model/build.sh --logging
model/system_models/core_only/sitar_model/executable/sparc_sim_sitar_core_only_logging \
    validation/sparc_core/test_simple_ADD/test_simple_ADD.hex \
    validation/sparc_core/test_simple_ADD/test_simple_ADD.expected
```

This writes two files into the current directory. `test_simple_ADD.log`
is `sparcThread`'s trace, which the viewer loads as above. `sitar.log`
holds everything else that Sitar logs (see
`model/system_models/core_only/sitar_model/README.md`).

### Optional: serving it for automatic loading

Instead of picking the files each time, the directory holding both
files can be served over HTTP, with the files named as URL query
parameters. The viewer then fetches them as it loads.

```sh
cd log_viewer
python3 -m http.server 8000
```

Then open `http://localhost:8000/viewer.html?trace=test_simple_ADD.log`
for the bundled sample. The viewer also tries the same base name with
a `.objdump` extension, `test_simple_ADD.objdump` here. For a newly
written trace, copy it and its `.objdump` into this directory first,
or point `?trace=` at a relative path if the server's root already
covers both files. This works only over `http(s)`, not with a plain
`file://` URL, because browsers do not let a page read another local
file by name.

## Using the viewer

- **Search**: `field=value` (for example `PC=0x1c`, `l4=0x3434`, `T=56`)
  matches a specific column. Plain text with no `=` searches every
  column for a substring.
- **prev / next** step through the search matches only. The **Up** and
  **Down** arrow keys step through the trace row by row, whatever the
  search.
- Clicking a row in the **Trace** panel selects it and shows its state.
  Clicking a line in **Disassembly** jumps to the first trace row at
  that address.
- The **Trace** panel's event column is colored by event type (for
  example `FETCH` amber, `EXECUTED` green, the two trap events orange,
  `HALT` red, `RESET` purple, memory events blue), so a given kind of
  row is easy to pick out while scanning.
- All three panels (Disassembly, Trace, State) can be resized on their
  own, by dragging the thin dividers between them.
- A light and dark theme toggle is at the top right.
