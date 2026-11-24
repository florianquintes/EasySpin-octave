% is_octave  Determine whether the code is running in GNU Octave
%
%   tf = is_octave
%
%   Returns true if the code runs in GNU Octave, false if it runs in MATLAB.

function tf = is_octave

tf = exist('OCTAVE_VERSION','builtin')>0;

end
