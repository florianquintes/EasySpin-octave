% parapply   Apply a function to a list of items, in parallel if requested
%
%   out = parapply(fcn,items,nCPU,nout)
%
%   fcn     function handle (or name) of the function to apply
%   items   cell array; items{i} is a cell array with the input arguments
%           for the i-th call, fcn(items{i}{:})
%   nCPU    number of CPU cores to use (1 = serial). See Opt.nCPU.
%   nout    number of output arguments of fcn (default 1)
%
%   out     cell array with one entry per item; out{i} is a 1-by-nout cell
%           array with the outputs of the i-th call.
%
% On Octave, parallel execution uses parcellfun from the parallel package.
% On MATLAB, it uses parfeval on a parallel pool; if the Parallel Computing
% Toolbox is not available, execution falls back to serial. The workers
% must have EasySpin on their path. For Octave, fcn and all items must be
% serializable (function handles to subfunctions cannot be used, use file
% functions).
%
% Workers do not emit logmsg output.

function out = parapply(fcn,items,nCPU,nout)

if nargin<3, nCPU = 1; end
if nargin<4, nout = 1; end

nItems = numel(items);
out = cell(nItems,1);

useParallel = nCPU>1 && nItems>1;
if useParallel && is_octave
  if isempty(which('parcellfun'))
    pkg load parallel;
  end
  if isempty(which('parcellfun'))
    useParallel = false;
    warning('EasySpin:parapplyNoParallelPackage',['Opt.nCPU>1 requires the ',...
      'parallel package on Octave. Running serially.']);
  end
end
if useParallel && ~is_octave && isempty(which('gcp'))
  useParallel = false;
  warning('EasySpin:parapplyNoParallelToolbox',['Opt.nCPU>1 requires the ',...
    'Parallel Computing Toolbox on MATLAB. Running serially.']);
end

if ~useParallel
  % Serial
  for i = 1:nItems
    out{i} = cell(1,nout);
    [out{i}{:}] = fcn(items{i}{:});
  end
  return
end

if is_octave
  % Regroup items into one cell array per argument position, as required
  % by parcellfun
  nArgs = numel(items{1});
  argArrays = cell(1,nArgs);
  for k = 1:nArgs
    argArrays{k} = cell(1,nItems);
    for i = 1:nItems
      argArrays{k}(i) = items{i}(k);
    end
  end
  raw = cell(1,nout);
  [raw{:}] = parcellfun(nCPU,fcn,argArrays{:},'UniformOutput',false,'ErrorHandler',@pfeh);
  for i = 1:nItems
    out{i} = cell(1,nout);
    for k = 1:nout
      v = raw{k}(i);
      % parcellfun wraps results in cells, once more when chunked
      while iscell(v) && numel(v)==1
        v = v{1};
      end
      out{i}{k} = v;
    end
  end
else
  % MATLAB
  pool = gcp('nocreate');
  if isempty(pool)
    pool = parpool(nCPU);
  end
  futures = cell(1,nItems);
  for i = 1:nItems
    futures{i} = parfeval(pool,fcn,nout,items{i}{:});
  end
  wait(futures{:});
  for i = 1:nItems
    out{i} = cell(1,nout);
    [out{i}{:}] = fetchOutputs(futures{i});
  end
end

% If a worker call errored, the error handler returned the error structure.
% Rethrow the first error found.
for i = 1:nItems
  for k = 1:nout
    v = out{i}{k};
    if isstruct(v) && isfield(v,'identifier') && isfield(v,'message') && isfield(v,'stack')
      error(v);
    end
  end
end

end

function out = pfeh(err,varargin)
% Error handler for parcellfun: pass the error structure back as the result
out = err;
end
