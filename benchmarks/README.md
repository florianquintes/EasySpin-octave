# Performance benchmarks

This folder contains a benchmark suite for EasySpin that measures the
runtime of representative workloads for the main toolbox functions. It is
meant for comparing performance between

- MATLAB and GNU Octave (the two supported engines),
- different code versions or ports,
- single-process and multi-process execution.

## Running

Start MATLAB or Octave with `easyspin/` and this `benchmarks/` folder on
the path, then:

```matlab
benchrun                 % run all cases (a few minutes)
benchrun('pepper*')      % run only pepper cases
benchrun('-list')        % list all case names without running
```

Each case is a deterministic call to one EasySpin function (see
`benchcases.m`). For every case, one warmup run is discarded, then the
call is repeated until a per-case time budget (default 1 s) is used up;
for very fast calls, several calls are batched into one timing sample.
The min/median/mean/max of the per-run times over all samples are
reported.

Results are written to a CSV file in `results/` (gitignored), one row per
case, together with metadata (date/time, engine, engine version, host,
architecture):

```
benchmarks/results/bench_matlab_20260101_120000.csv
```

## Comparing runs

```matlab
benchcompare('results/bench_matlab_....csv','results/bench_octave_....csv')
```

prints one line per case with the ratio of the median times (second
file / first file), sorted slowest-first, plus the geometric mean over
all cases as an overall indicator. The two files should come from the
same machine; timings across machines are not comparable.

## Multiprocessing

Because all cases are independent, the suite can be split across several
engine processes:

```matlab
benchparallel            % run all cases in 4 parallel engine processes
benchparallel(8)         % 8 processes
benchparallel(8,'chili*','saffron*')   % restricted to matching cases
```

Each process runs a subset of the cases via `benchrun` and writes a
partial CSV file; the files are then merged into a single result file.
Running the same suite with `benchparallel(1)` and `benchparallel(n)`
and comparing total wall-clock times gives the scaling with the number
of processes for the current engine. To compare multi-process scaling
between engines, run `benchparallel` in each engine.

Note: `benchparallel` requires a Unix-like shell (it starts background
jobs). On Windows, run `benchrun` directly.

## Adding cases

Cases are defined in `benchcases.m`. Each case has a unique name
`<function>_<scenario>`, a function name, and a cell array of input
arguments. Keep cases deterministic (seed the RNG if random data is
needed) and sized so the whole suite runs in a few minutes. Simple
constant-returning functions (`hbar`, `planck`, ...) are not benchmarked:
their runtime is dominated by call overhead.

Cases that error are reported as `ERROR` and skipped in the output;
a case that errors in one engine but not the other shows up as `n/a`
in `benchcompare`.

## Files

    benchcases.m      benchmark case registry
    benchrun.m        run cases and write results to CSV
    benchcompare.m    compare two result CSV files
    benchparallel.m   run cases in parallel engine processes
    benchmerge.m      merge result CSV files
    results/          result files (gitignored)
