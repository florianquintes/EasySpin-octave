% timestamp  Current date and time as string
%
%   str = timestamp
%   str = timestamp(fmt)
%
%   Returns the current date and time as a string. With a date format
%   string fmt (e.g. 'dd/MM/yy'), returns the formatted date.
%
%   Replaces datetime/timestamp(), which is not available in Octave.

function str = timestamp(fmt)

if is_octave
  if nargin==0
    str = datestr(now);
  else
    str = datestr(now,fmt);
  end
else
  if nargin==0
    str = timestamp();
  else
    str = char(datetime,fmt);
  end
end

end
