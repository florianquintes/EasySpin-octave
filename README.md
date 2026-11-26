# EasySpin for GNU Octave

**This is the GNU Octave version of EasySpin.** This branch is a port of the
original MATLAB toolbox to GNU Octave. It is under active development and
receives constant updates.

EasySpin is a MATLAB toolbox for simulating and analyzing Electron Paramagnetic
Resonance (EPR) spectra and magnetometry data. For documentation, packaged
releases, and the discussion forum, see the original project at
[easyspin.org](https://easyspin.org).

## Scope of this port

- The goal of this branch is **only** to make EasySpin run on GNU Octave.
  No new features are added, no EasySpin bugs are fixed, and no changes are
  made that would drift this branch away from the main branch of EasySpin.
  All other branches of this repository are ignored.
- One exception: parallel simulation on multiple CPU cores via the new
  `Opt.nCPU` option (pepper/chili/garlic/salt/saffron, stochtraj_jump,
  esfit). On Octave this uses the `parallel` package; on MATLAB the
  Parallel Computing Toolbox. See the documentation of the individual
  functions.
- Everything else — the physics, the algorithms, the design — is the work of
  Stefan Stoll and his coauthors. This port changes the minimum necessary to
  run the code on Octave.

## Citation

If you use this software, please **cite the original EasySpin**, not this port:

> S. Stoll, A. Schweiger, *EasySpin: A comprehensive software package for
> spectral simulation and analysis in EPR*, J. Magn. Reson. **178** (2006)
> 42-55. DOI: [10.1016/j.jmr.2005.08.023](https://doi.org/10.1016/j.jmr.2005.08.023)

## Original repository

- **Original source code:** <https://github.com/StollLab/easyspin>
- **Homepage and documentation:** <https://easyspin.org>
- **Discussion forum:** <https://easyspin.org/forum/>

## Requirements

- GNU Octave. Developed and tested with **Octave 8.4**. Other versions are
  not tested; older versions (below 8.4) are not supported.
- Octave Forge **optim** package, needed for the Levenberg-Marquardt
  algorithm in `esfit`:
  ```
  pkg install -forge optim
  ```
- No other add-on packages are required.

## Installation

1. Clone this repository and check out the `octave` branch:
   ```
   git clone https://github.com/florianquintes/EasySpin-octave.git
   cd EasySpin-octave
   git checkout octave
   ```
2. Add the toolbox to the Octave path:
   ```
   addpath('easyspin')
   ```
   To make this permanent, put the `addpath` line in your `.octaverc` or run
   `savepath`.
3. (Optional) If the precompiled MEX binaries do not work on your platform,
   recompile them:
   ```
   easyspin compile
   ```

## Issues

Please **only open issues in this repository if they relate to the Octave port
itself** — e.g. a function that crashes in Octave, wrong results in Octave
where MATLAB gives correct results, or installation problems with this
repository.

Do not open issues about EasySpin-specific problems (physics, usage questions,
documentation, feature requests, or bugs that also occur in MATLAB). Those
belong in the [original EasySpin repository](https://github.com/StollLab/easyspin/issues)
or on the [EasySpin forum](https://easyspin.org/forum/).

## Contributing

Contributions that improve the Octave compatibility are welcome — for example
fixing Octave-specific bugs, extending test coverage for Octave, or cleaning
up engine-specific workarounds in `easyspin/private/`.

- Keep changes minimal and focused on Octave compatibility. Do not refactor
  or add features — the port should stay close to the original EasySpin
  codebase.
- Verify that MATLAB still behaves identically after any change; the test
  suite in `tests/` and the reference data in `tests/references/` run in both
  engines. See [tests/README.md](/tests/README.md) for how to write and run
  tests.

## Repository Organization

    easyspin/      source code for EasySpin's toolbox functions
    easyspin/private/uishims/  Octave shims for MATLAB's uifigure components
    docsrc/        source code for the documentation
    examples/      collection of EasySpin example scripts
    releasing/     build scripts etc.
    tests/         unit tests for EasySpin

## License

EasySpin is released under the MIT license — see [LICENSE.md](/LICENSE.md).
