% p_ncpu   Parse the Opt.nCPU option (number of CPU cores for parallelization)
%
%   [nCPU,Opt] = p_ncpu(Opt)
%
%   Opt.nCPU is an integer with the following meaning:
%     0  use all available CPU cores
%     1  run serially (default if Opt.nCPU is absent)
%     n  use n CPU cores
%
%   If Opt.nCPU is absent, nCPU is 1 and Opt is returned unchanged.

function [nCPU,Opt] = p_ncpu(Opt)

if nargin<1, Opt = struct(); end

if ~isfield(Opt,'nCPU')
  nCPU = 1;
  return
end

nCPU = Opt.nCPU;
if ~isnumeric(nCPU) || ~isscalar(nCPU) || ~isfinite(nCPU) || nCPU<0 || nCPU~=round(nCPU)
  error('Opt.nCPU must be a non-negative integer (0 = all available cores, 1 = serial).');
end
nCPU = double(nCPU);

if nCPU==0
  if exist('OCTAVE_VERSION','builtin')>0
    nCPU = nproc();
  else
    nCPU = feature('numcores');
  end
end

% Store the normalized value
Opt.nCPU = nCPU;

end
