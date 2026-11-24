function tf = contains(txt,pat,varargin)
% contains  Test whether a string contains a substring
%
%   tf = contains(txt,pat)
%   tf = contains(txt,pat,'IgnoreCase',flag)
%
%   Compat helper that implements MATLAB's contains for the test suite,
%   where the built-in function is not available in Octave. Supports the
%   forms used in the tests: char or cellstr inputs, and the 'IgnoreCase'
%   option.

ignoreCase = false;
for k = 1:2:numel(varargin)
  if strcmpi(varargin{k},'IgnoreCase')
    ignoreCase = logical(varargin{k+1});
  end
end
if iscell(txt)
  tf = cellfun(@(s)contains1(s,pat,ignoreCase),txt);
elseif iscell(pat)
  tf = cellfun(@(p)contains1(txt,p,ignoreCase),pat);
else
  tf = contains1(txt,pat,ignoreCase);
end

end

function tf = contains1(txt,pat,ignoreCase)
if ignoreCase
  txt = lower(txt);
  pat = lower(pat);
end
if isempty(pat)
  tf = true;
else
  tf = ~isempty(strfind(txt,pat));
end
end
