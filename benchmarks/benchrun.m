function results = benchrun(varargin)
% benchrun  Run EasySpin performance benchmarks
%
%   results = benchrun
%   results = benchrun(pattern1,pattern2,...)
%   results = benchrun(...,'-o',file)
%   results = benchrun(...,'-budget',seconds)
%   benchrun('-list')
%   benchrun(...,'-quiet')
%
%   Runs a set of benchmark cases defined in benchcases.m and reports the
%   timing statistics for each. Timings are stored in a CSV file in the
%   results folder, so that runs from MATLAB and Octave, or from different
%   code versions, can be compared with benchcompare.
%
%   Arguments starting with '-' are options, all others are case name
%   patterns. A pattern matches a case name exactly, unless it contains
%   the wildcard '*', which matches any sequence of characters. With no
%   patterns, all cases are run.
%
%   Options:
%     -list            list matching case names without running them
%     -o file          write results to file instead of the default
%                      benchmarks/results/bench_<engine>_<timestamp>.csv
%     -budget t        time budget per case in seconds (default 1.0);
%                      more repetitions are taken for fast cases, fewer
%                      for slow ones
%     -quiet           don't print per-case result lines
%
%   For each case, one warmup run is executed and discarded, then the case
%   is run repeatedly until the time budget is used up. For very fast
%   cases, several runs are batched into one timing sample. The reported
%   statistics (min/median/mean/max) are over all samples, each sample
%   being the per-run time.
%
%   results is a struct array with fields name, nsamples, batchSize,
%   tMin, tMedian, tMean, tMax (all times in seconds).
%
%   To compare two result files, use benchcompare. To run cases in
%   parallel (multiple engine processes), use benchparallel and merge the
%   result files with benchmerge.
%
%   See also benchcases, benchcompare, benchmerge, benchparallel.

results = struct('name',{},'nsamples',{},'batchSize',{},...
  'tMin',{},'tMedian',{},'tMean',{},'tMax',{});

% Parse arguments
%---------------------------------------------------------------------
patterns = {};
outFile = '';
budget = 1.0;
listOnly = false;
quiet = false;
iArg = 1;
while iArg <= nargin
  arg = varargin{iArg};
  if ischar(arg) && numel(arg)>1 && arg(1)=='-'
    switch lower(arg)
      case '-list'
        listOnly = true;
      case '-o'
        iArg = iArg+1;
        if iArg>nargin, error('''-o'' requires a file name.'); end
        outFile = varargin{iArg};
      case '-budget'
        iArg = iArg+1;
        if iArg>nargin, error('''-budget'' requires a number.'); end
        budget = varargin{iArg};
        if ~isnumeric(budget) || numel(budget)~=1 || budget<=0
          error('''-budget'' requires a positive number.');
        end
      case '-quiet'
        quiet = true;
      otherwise
        error('Unknown option ''%s''. Valid options are -list, -o, -budget, -quiet.',arg);
    end
  else
    patterns{end+1} = arg; %#ok<AGROW>
  end
  iArg = iArg+1;
end
if isempty(patterns), patterns = {'*'}; end

% Locate benchmarks folder and collect cases
%---------------------------------------------------------------------
here = fileparts(mfilename('fullpath'));
addpath(here);
cases = benchcases();
sel = false(size(cases));
for k = 1:numel(cases)
  for p = 1:numel(patterns)
    if ~isempty(regexpi(cases(k).name,['^' strrep(patterns{p},'*','.*') '$'],'once'))
      sel(k) = true;
      break;
    end
  end
end
cases = cases(sel);
if isempty(cases)
  fprintf('benchrun: no cases match the given patterns.\n');
  return;
end

if listOnly
  for k = 1:numel(cases)
    fprintf('%s\n',cases(k).name);
  end
  if nargout==0, clear results; end
  return;
end

% Prepare output file
%---------------------------------------------------------------------
if isempty(outFile)
  if ~isfolder(fullfile(here,'results'))
    mkdir(fullfile(here,'results'));
  end
  outFile = fullfile(here,'results',...
    ['bench_' engineName() '_' datestr(now,'yyyymmdd_HHMMSS') '.csv']);
end
outDir = fileparts(outFile);
if ~isempty(outDir) && ~isfolder(outDir)
  mkdir(outDir);
end

fid = fopen(outFile,'w');
if fid<0
  error('Cannot open %s for writing.',outFile);
end
cleanup = onCleanup(@()fclose(fid)); %#ok<NASGU>
fprintf(fid,'timestamp,engine,engineVersion,host,arch,case,nsamples,batchSize,tMin_s,tMedian_s,tMean_s,tMax_s\n');

meta = sprintf('%s,%s,%s,%s,%s',...
  datestr(now,'yyyy-mm-dd HH:MM:SS'),engineName(),engineVersion(),hostName(),computer());

if ~quiet
  fprintf('EasySpin benchmarks: %d cases, %.1f s budget per case\n',numel(cases),budget);
  fprintf('%-42s %11s %8s %8s  %s\n','case','median [s]','min','max','samples');
  fprintf('%s\n',repmat('-',1,86));
end

% Run all cases
%---------------------------------------------------------------------
tStart = tic;
rng(0);
nError = 0;
for k = 1:numel(cases)
  stats = timecase(cases(k).func,cases(k).args,budget,cases(k).nout);
  if isnan(stats.tMedian)
    nError = nError+1;
    if ~quiet
      fprintf('%-42s %11s\n',cases(k).name,['ERROR: ' stats.errorMsg]);
    end
    continue;
  end
  results(end+1) = struct('name',cases(k).name,'nsamples',stats.nsamples,...
    'batchSize',stats.batchSize,'tMin',stats.tMin,'tMedian',stats.tMedian,...
    'tMean',stats.tMean,'tMax',stats.tMax); %#ok<AGROW>
  fprintf(fid,'%s,%s,%d,%d,%.6g,%.6g,%.6g,%.6g\n',meta,cases(k).name,...
    stats.nsamples,stats.batchSize,stats.tMin,stats.tMedian,stats.tMean,stats.tMax);
  if ~quiet
    fprintf('%-42s %11.4g %8.3g %8.3g  %d\n',cases(k).name,stats.tMedian,...
      stats.tMin,stats.tMax,stats.nsamples);
  end
end

totalTime = toc(tStart);
if ~quiet
  fprintf('%s\n',repmat('-',1,86));
  fprintf('Total: %.1f s (%d cases, %d errors)\n',totalTime,numel(cases),nError);
  fprintf('Results written to %s\n',outFile);
end

end

% Time a single case
%---------------------------------------------------------------------
function stats = timecase(func,args,budget,nout)

stats = struct('nsamples',0,'batchSize',1,'tMin',NaN,'tMedian',NaN,...
  'tMean',NaN,'tMax',NaN,'errorMsg','');

% Warmup run (JIT, caching, first-call overhead)
try
  runcall(func,args,nout);
catch err
  stats.errorMsg = err.message;
  return;
end

% Probe run to determine batch size
t0 = tic;
runcall(func,args,nout);
tProbe = toc(t0);
if tProbe<2e-3
  batchSize = max(1,min(10000,round(0.05/max(tProbe,eps))));
else
  batchSize = 1;
end

% Collect timing samples
if tProbe>0.2
  minSamples = 3; maxSamples = 3;
else
  minSamples = 5; maxSamples = 20;
end
samples = zeros(1,maxSamples);
nSamples = 0;
elapsed = 0;
while nSamples<maxSamples && (nSamples<minSamples || elapsed<budget)
  t0 = tic;
  for k = 1:batchSize
    runcall(func,args,nout);
  end
  dt = toc(t0)/batchSize;
  nSamples = nSamples+1;
  samples(nSamples) = dt;
  elapsed = elapsed + dt*batchSize;
end
samples = samples(1:nSamples);

stats.nsamples = nSamples;
stats.batchSize = batchSize;
stats.tMin = min(samples);
stats.tMedian = median(samples);
stats.tMean = mean(samples);
stats.tMax = max(samples);

end

% Call a function with the requested number of outputs
%---------------------------------------------------------------------
function runcall(func,args,nout)
out = cell(1,max(nout,1));
[out{:}] = feval(func,args{:}); %#ok<NASGU>
end

% Engine identification
%---------------------------------------------------------------------
function name = engineName()
if exist('OCTAVE_VERSION','builtin')>0
  name = 'octave';
else
  name = 'matlab';
end
end

function v = engineVersion()
v = version();
end

function h = hostName()
if exist('OCTAVE_VERSION','builtin')>0
  h = uname().nodename;
else
  h = getenv('COMPUTERNAME');
  if isempty(h)
    h = computer();
  end
end
h = strrep(h,',','');
end
