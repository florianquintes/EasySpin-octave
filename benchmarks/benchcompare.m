function table = benchcompare(fileA,fileB,varargin)
% benchcompare  Compare two benchmark result files
%
%   table = benchcompare(fileA,fileB)
%   table = benchcompare(fileA,fileB,'-threshold',t)
%
%   fileA and fileB are CSV files written by benchrun. Typically fileA is
%   the baseline (e.g. a MATLAB run) and fileB is the run to compare
%   against it (e.g. an Octave run).
%
%   For each case present in both files, the ratio of the median times
%   (B/A) is reported. Cases are sorted by ratio, slowest first. The
%   geometric mean over all cases is printed as an overall indicator.
%
%   With '-threshold' t, only cases with ratio > t or < 1/t are printed
%   (default: all).
%
%   table is a struct array with fields case, tA, tB, ratio, sorted by
%   ratio in descending order. Cases present in only one file have
%   ratio = NaN and are printed at the end.
%
%   See also benchrun, benchmerge, benchparallel.

threshold = 0;
iArg = 1;
while iArg <= numel(varargin)
  if strcmpi(varargin{iArg},'-threshold')
    iArg = iArg+1;
    if iArg>numel(varargin), error('''-threshold'' requires a number.'); end
    threshold = varargin{iArg};
  else
    error('Unknown argument ''%s''.',varargin{iArg});
  end
  iArg = iArg+1;
end

rowsA = readresults(fileA);
rowsB = readresults(fileB);

names = union({rowsA.case},{rowsB.case});
table = struct('case',{},'tA',{},'tB',{},'ratio',{});
for k = 1:numel(names)
  ia = find(strcmp({rowsA.case},names{k}),1);
  ib = find(strcmp({rowsB.case},names{k}),1);
  if isempty(ia) || isempty(ib)
    ratio = NaN;
    tA = nan; tB = nan;
    if ~isempty(ia), tA = rowsA(ia).tMedian; end
    if ~isempty(ib), tB = rowsB(ib).tMedian; end
  else
    tA = rowsA(ia).tMedian;
    tB = rowsB(ib).tMedian;
    ratio = tB/tA;
  end
  table(end+1) = struct('case',names{k},'tA',tA,'tB',tB,'ratio',ratio); %#ok<AGROW>
end

ratios = [table.ratio];
[~,order] = sort(ratios(:),1,'descend');
table = table(order);

fprintf('%-42s %12s %12s %8s\n','case',['median ' filetag(fileA)],['median ' filetag(fileB)],'ratio');
fprintf('%s\n',repmat('-',1,80));
logSum = 0; nSum = 0;
for k = 1:numel(table)
  if isnan(table(k).ratio)
    fprintf('%-42s %12.4g %12.4g %8s\n',table(k).case,table(k).tA,table(k).tB,'n/a');
  elseif threshold==0 || table(k).ratio>threshold || table(k).ratio<1/threshold
    fprintf('%-42s %12.4g %12.4g %8.3f\n',table(k).case,table(k).tA,table(k).tB,table(k).ratio);
  end
  if ~isnan(table(k).ratio)
    logSum = logSum + log(table(k).ratio);
    nSum = nSum + 1;
  end
end
fprintf('%s\n',repmat('-',1,80));
if nSum>0
  fprintf('%-42s %12s %12s %8.3f  (%d cases)\n','geometric mean','','',exp(logSum/nSum),nSum);
end

end

function rows = readresults(file)
fid = fopen(file,'r');
if fid<0
  error('Cannot open %s.',file);
end
cleanup = onCleanup(@()fclose(fid)); %#ok<NASGU>
lines = {};
while true
  line = fgetl(fid);
  if ~ischar(line), break; end
  lines{end+1} = line; %#ok<AGROW>
end
% First non-empty line is the header
rows = struct('case',{},'tMedian',{});
started = false;
for k = 1:numel(lines)
  line = lines{k};
  if isempty(line), continue; end
  fields = strsplit(line,',','CollapseDelimiters',false);
  if ~started
    started = true;  % header row
    continue;
  end
  if numel(fields)<11
    continue;
  end
  rows(end+1) = struct('case',fields{6},'tMedian',str2double(fields{10})); %#ok<AGROW>
end
end

function tag = filetag(file)
[~,tag] = fileparts(file);
end
