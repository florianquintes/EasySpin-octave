function ok = test()

% Smoke test for the benchmark framework in benchmarks/
%
% Checks that the case registry is well-formed and that benchrun can
% execute a fast case and write a valid result file.

benchDir = fullfile(fileparts(which('easyspin')),'..','benchmarks');
addpath(benchDir);
cleanup = onCleanup(@()rmpath(benchDir));

% Registry structure
cases = benchcases();
ok(1) = numel(cases)>0;
names = {cases.name};
ok(2) = numel(names)==numel(unique(names));
ok(3) = all(~cellfun(@isempty,names));
ok(4) = all(cellfun(@ischar,{cases.func}));
ok(5) = all(cellfun(@iscell,{cases.args}));

% Unique case function names exist on the path
funcs = unique({cases.func});
missing = '';
for k = 1:numel(funcs)
  if isempty(which(funcs{k}))
    missing = [missing ' ' funcs{k}]; %#ok<AGROW>
  end
end
ok(6) = isempty(missing);

% Run one fast case end-to-end
outFile = [tempname '.csv'];
cleanupFile = onCleanup(@()delete(outFile));
res = benchrun('-o',outFile,'-budget',0.1,'-quiet','plegendre_L50');
ok(7) = numel(res)==1;
ok(8) = res(1).tMedian>0 && isfinite(res(1).tMedian);
ok(9) = res(1).nsamples>=3;
ok(10) = isfile(outFile);
txt = fileread(outFile);
ok(11) = numel(strfind(txt,'plegendre_L50'))==1 && numel(strsplit(strtrim(txt),sprintf('\n')))==2;

end
