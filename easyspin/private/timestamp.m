% timestamp  Current date and time as string
%
%   str = timestamp
%   str = timestamp(fmt)
%
%   Returns the current date and time as a string. With a date format
%   string fmt (e.g. 'dd/MM/yy'), returns the formatted date. The format
%   string follows the datetime conventions in MATLAB and the datestr
%   conventions in Octave.
%
%   Replaces datetime('now')/char(...), which is not available in Octave.

function str = timestamp(fmt)

if is_octave
  if nargin==0
    str = datestr(now);
  else
    str = datestr(now,fmt);
  end
else
  if nargin==0
    str = char(datetime('now'));
  else
    str = char(datetime('now','Format',fmt));
  end
end

end
