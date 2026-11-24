function runandstore(func,casename,args,nout)
% runandstore  Run one reference case and store inputs, outputs and metadata.
%
%   runandstore(func,casename,args,nout)
%
%   func     name of the simulation function
%   casename short case name
%   args     cell array of input arguments for the simulation function
%   nout     number of output arguments to request and store
%
%   Stores everything in data/<func>_<casename>.mat (MAT file format v7).
%   The stored data is self-contained: it contains the function name, the
%   input arguments and the outputs, so that checkreferences() can re-run
%   the case without access to this file.

here = fileparts(mfilename('fullpath'));

out = cell(1,nout);
[out{:}] = feval(func,args{:});

meta = struct;
meta.generated = datestr(now,31);
meta.matlabversion = version;

file = fullfile(here,'data',[func '_' casename '.mat']);
save('-v7',file,'func','casename','args','nout','out','meta');
fprintf('  stored %s\n',file);

end
