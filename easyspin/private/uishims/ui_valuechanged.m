% ui_valuechanged  Trampoline firing MATLAB-style ValueChangedFcn events
%
%   ui_valuechanged(h, usercb, c)
%
% Octave fires plain callbacks; this wraps them into an event struct with
% Source, Value and PreviousValue like MATLAB's ValueChangedFcn.

function ui_valuechanged(h, usercb, c)

cur = ui_compvalue(c);
prev = getappdata(h,'ui_lastvalue');
if isempty(prev), prev = cur; end
ev = struct('Source',c,'Value',cur,'PreviousValue',prev);
setappdata(h,'ui_lastvalue',cur);
usercb(c,ev);

end
