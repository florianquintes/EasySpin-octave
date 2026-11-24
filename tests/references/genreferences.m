function genreferences(pattern)
% genreferences  Generate all reference data for the Octave port.
%
%   genreferences
%   genreferences(pattern)
%
%   pattern  glob pattern for the generator names, e.g. 'pepper*' (default '*')
%
%   Runs each matching gen_<function>.m script in this folder. Each script
%   simulates a set of cases and stores inputs, outputs and metadata in
%   data/<function>_<case>.mat. Run this in MATLAB with easyspin/ on the
%   path. Verify with checkreferences afterwards.

if nargin<1, pattern = '*'; end
if ~any(pattern=='*'), pattern = [pattern '*']; end

here = fileparts(mfilename('fullpath'));
files = dir(fullfile(here,['gen_' pattern '.m']));
if isempty(files)
  error('No generators matching ''%s'' found.',pattern);
end

fprintf('Generating reference data in %s\n',fullfile(here,'data'));
for k = 1:numel(files)
  fprintf('%s\n',files(k).name);
  feval(['gen_' files(k).name(5:end-2)]);
end
fprintf('Done. Run checkreferences to verify.\n');

end
