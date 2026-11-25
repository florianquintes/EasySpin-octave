function benchparallel(nJobs,varargin)
% benchparallel  Run EasySpin benchmarks in parallel engine processes
%
%   benchparallel
%   benchparallel(nJobs)
%   benchparallel(nJobs,pattern1,pattern2,...)
%
%   Runs the benchmark cases from benchcases.m in nJobs separate engine
%   processes (the same engine as the current session, MATLAB or Octave).
%   Each process runs a subset of the cases via benchrun and writes a
%   partial CSV file to benchmarks/results/. When all processes are done,
%   the partial files are merged into a single result file with
%   benchmerge.
%
%   Since all cases are independent and single-threaded by default, the
%   wall-clock time of the full suite drops roughly by a factor nJobs.
%   This also provides a simple way to measure how well the benchmark
%   workload scales with the number of processes, in either engine: run
%   the same suite once with nJobs = 1 and once with nJobs > 1 and
%   compare total wall-clock times.
%
%   Case name patterns (with '*' wildcards) restrict the set of cases,
%   like in benchrun. With no nJobs argument, 4 processes are used.
%
%   Note: requires a Unix-like shell (background jobs). On Windows, run
%   benchrun directly.
%
%   See also benchrun, benchcases, benchmerge, benchcompare.

if nargin<1, nJobs = 4; end
if ~isnumeric(nJobs) || numel(nJobs)~=1 || nJobs~=round(nJobs) || nJobs<1
  error('nJobs must be a positive integer.');
end

here = fileparts(mfilename('fullpath'));
resultsDir = fullfile(here,'results');
if ~isfolder(resultsDir), mkdir(resultsDir); end
easyspinDir = fileparts(which('easyspin'));
if isempty(easyspinDir)
  error('EasySpin is not on the path.');
end

% Collect case names and partition them round-robin over the jobs
cases = benchcases();
patterns = varargin;
if ~isempty(patterns)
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
end
if isempty(cases)
  fprintf('benchparallel: no cases match the given patterns.\n');
  return;
end
chunks = repmat({{}},1,nJobs);
for k = 1:numel(cases)
  j = mod(k-1,nJobs)+1;
  chunks{j}{end+1} = cases(k).name; %#ok<AGROW>
end

% Build and launch one engine process per job
isOct = exist('OCTAVE_VERSION','builtin')>0;
partFiles = cell(1,nJobs);
tmpFiles = cell(1,nJobs);
logFiles = cell(1,nJobs);
cmds = cell(1,nJobs);
for j = 1:nJobs
  partFiles{j} = fullfile(resultsDir,sprintf('part%d.csv',j));
  tmpFiles{j} = fullfile(resultsDir,sprintf('part%d.tmp',j));
  logFiles{j} = fullfile(resultsDir,sprintf('part%d.log',j));
  if isempty(chunks{j})
    cmds{j} = '';
    continue;
  end
  nameArgs = strjoin(cellfun(@(s)['''' s ''''],chunks{j},'UniformOutput',false),',');
  evalStr = sprintf('addpath(''%s''); addpath(''%s''); benchrun(''-o'',''%s'',''-quiet'',%s); movefile(''%s'',''%s''); exit(0);',...
    easyspinDir,here,tmpFiles{j},nameArgs,tmpFiles{j},partFiles{j});
  if isOct
    cmd = sprintf('octave --no-gui --quiet --eval "%s"',evalStr);
  else
    cmd = sprintf('matlab -batch "%s"',evalStr);
  end
  cmd = sprintf('%s > ''%s'' 2>&1 &',cmd,logFiles{j});
  cmds{j} = cmd;
end

tStart = tic;
% Remove stale files from earlier runs
for j = 1:nJobs
  if isfile(partFiles{j}), delete(partFiles{j}); end
  if isfile(tmpFiles{j}), delete(tmpFiles{j}); end
end
for j = 1:nJobs
  if isempty(cmds{j})
    % write an empty file so the wait loop terminates
    fid = fopen(partFiles{j},'w');
    if fid>=0, fclose(fid); end
    continue;
  end
  system(cmds{j});
end
fprintf('benchparallel: launched %d processes (%d cases)\n',nJobs,numel(cases));

% Wait for all partial files
timeout = 7200;
while true
  allDone = true;
  for j = 1:nJobs
    if ~isfile(partFiles{j})
      allDone = false;
    end
  end
  if allDone, break; end
  if toc(tStart)>timeout
    error('benchparallel: timed out after %.0f s. Check the log files in %s.',timeout,resultsDir);
  end
  pause(1);
end

% Merge
mergedFile = fullfile(resultsDir,['bench_' datestr(now,'yyyymmdd_HHMMSS') '_merged.csv']);
benchmerge(mergedFile,partFiles{:});
for j = 1:nJobs
  delete(partFiles{j});
end
fprintf('benchparallel: done in %.1f s, results in %s\n',toc(tStart),mergedFile);

end
