function ok = checkreferences(pattern,tol)
% checkreferences  Re-run reference cases and compare against stored data.
%
%   ok = checkreferences
%   ok = checkreferences(pattern)
%   ok = checkreferences(pattern,tol)
%
%   pattern  glob pattern for the data files, e.g. 'pepper*' (default '*')
%   tol      maximum allowed relative deviation (default 1e-8)
%
%   For each file in data/ matching the pattern, this re-runs the
%   simulation with the stored input arguments and compares all stored
%   outputs against the stored reference outputs. The maximum relative
%   deviation is computed as max(abs(out-ref))/max(abs(ref)); if the
%   reference is all zero, the maximum absolute deviation is used.
%
%   Runs identically in MATLAB and Octave. Returns true if all cases are
%   within tolerance. Cases that error during re-run are reported as
%   'error' and count as failed.

if nargin<1, pattern = '*'; end
if nargin<2, tol = 1e-8; end
if ~any(pattern=='*'), pattern = [pattern '*']; end

here = fileparts(mfilename('fullpath'));
files = dir(fullfile(here,'data',[pattern '.mat']));
if isempty(files)
  fprintf('checkreferences: no reference data matching ''%s''\n',pattern);
  ok = false;
  return;
end

fprintf('%-42s %14s  %s\n','case','max rel dev','status');
fprintf('%s\n',repmat('-',1,65));
% Some cases contain deliberate random noise: resfields adds FuzzLevel
% (relative 1e-10) random noise to the Hamiltonian to break near-degeneracies.
% The stored reference contains one particular realization of that noise.
% MATLAB reproduces it exactly because its rand stream is deterministic across
% sessions. Octave's rand stream differs, so the noise realization differs and
% near-degenerate levels shift, amplifying the deviation well above 1e-8.
% For these cases, use a larger tolerance.
caseTolerance = struct();
caseTolerance.pepper_rhombic_2nuclei = 1e-5;
nFailed = 0;
for k = 1:numel(files)
  file = files(k).name;
  data = load(fullfile(here,'data',file));
  name = strrep(file,'.mat','');
  tolThis = tol;
  if isfield(caseTolerance,name), tolThis = caseTolerance.(name); end
  try
    out = cell(1,data.nout);
    [out{:}] = feval(data.func,data.args{:});
    dev = maxreldev(out,data.out);
    if isnan(dev) || isinf(dev) || dev>tolThis
      status = 'FAILED';
      nFailed = nFailed + 1;
    else
      status = 'ok';
    end
    fprintf('%-42s %14.3e  %s\n',name,dev,status);
  catch err
    status = 'error';
    nFailed = nFailed + 1;
    fprintf('%-42s %14s  %s (%s)\n',name,'',status,err.message);
  end
end
fprintf('%s\n',repmat('-',1,65));
if nFailed==0
  fprintf('all %d cases passed (tolerance %g)\n',numel(files),tol);
  ok = true;
else
  fprintf('%d of %d cases FAILED (tolerance %g)\n',nFailed,numel(files),tol);
  ok = false;
end

end

function dev = maxreldev(a,b)
% Maximum relative deviation between two values of any type.
% Structs and cell arrays are compared recursively.

if isstruct(a) || isstruct(b)
  if ~(isstruct(a) && isstruct(b)), dev = Inf; return; end
  if ~isequal(size(a),size(b)), dev = Inf; return; end
  fa = fieldnames(a);
  fb = fieldnames(b);
  if ~isequal(sort(fa),sort(fb)), dev = Inf; return; end
  dev = 0;
  for f = 1:numel(fa)
    dev = max(dev,maxreldev(a.(fa{f}),b.(fa{f})));
  end
elseif iscell(a) || iscell(b)
  if ~(iscell(a) && iscell(b)), dev = Inf; return; end
  if ~isequal(size(a),size(b)), dev = Inf; return; end
  dev = 0;
  for k = 1:numel(a)
    dev = max(dev,maxreldev(a{k},b{k}));
  end
else
  if ~isequal(size(a),size(b)), dev = Inf; return; end
  if isempty(a), dev = 0; return; end
  a = double(a);
  b = double(b);
  na = isnan(a);
  nb = isnan(b);
  if any(na~=nb), dev = Inf; return; end
  a(na) = 0;
  b(nb) = 0;
  refmax = max(abs(b(:)));
  if refmax==0
    dev = max(abs(a(:)));
  else
    dev = max(abs(a(:)-b(:)))/refmax;
  end
end

end
