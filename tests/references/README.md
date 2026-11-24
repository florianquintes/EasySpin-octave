# Reference spectra for the Octave port

This folder holds deterministic reference data for EasySpin's simulation
routines. It is used to verify that the Octave port of EasySpin gives
exactly the same results as MATLAB.

## Layout

- `gen_<function>.m` - one generator per simulation routine. Each defines
  several cases (small spin systems and experiments) and stores inputs,
  outputs and metadata via `runandstore.m`.
- `genreferences.m` - runs all (or selected) generators.
- `checkreferences.m` - re-runs every case and compares against the stored
  reference outputs. Runs identically in MATLAB and Octave.
- `data/` - one `<function>_<case>.mat` file (format v7) per case, with the
  function name, input arguments, outputs and metadata. These files are
  committed and are the single source of truth for comparison.

## Workflow

Generate or regenerate reference data in MATLAB (easyspin on the path):

```matlab
addpath('easyspin','tests/references')
genreferences            % all generators
genreferences('pepper*') % only pepper
```

Verify in MATLAB or Octave (only `tests/references` on the path is needed):

```matlab
addpath('tests/references')
checkreferences          % all cases
checkreferences('pepper*')
ok = checkreferences('chili*',1e-8);
```

`checkreferences` loads each data file, re-runs the simulation with the
stored inputs, and computes the maximum relative deviation
`max(abs(out-ref))/max(abs(ref))` (absolute deviation if the reference is
all zero). A case passes if the deviation is within `1e-8` (default).
Cases that error during re-run are reported as `error` and count as
failed. The function returns `true` only if all cases pass.

## Conventions

- Only regenerate data when the MATLAB results are known to be correct.
  After regenerating, run `checkreferences` once to confirm
  self-consistency before committing.
- Cases are kept small and fast, and avoid randomness and ill-conditioned
  settings, so that the strict 1e-8 gate is reproducible across machines.
- The stored data is self-describing: `checkreferences` only needs the
  `.mat` files, never the generator code. The generator code is needed
  only to create or update the data.
- `estest` scans only the current folder for test files, so run it from
  `tests/`, not from `tests/references/`.
