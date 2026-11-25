% ui_tblcallback  Trampoline converting Octave uitable edit events to the
% MATLAB-style event struct expected by EasySpin callbacks

function ui_tblcallback(src, evt, userfcn)

if nargin<2, evt = struct(); end

ev = struct();
ev.Source = src;
if isfield(evt,'index')
  ev.Indices = evt.index;
elseif isfield(evt,'Indices')
  ev.Indices = evt.Indices;
else
  ev.Indices = [];
end
if isfield(evt,'oldvalue')
  ev.OldValue = evt.oldvalue;
elseif isfield(evt,'OldData')
  ev.OldValue = evt.OldData;
else
  ev.OldValue = [];
end
if isfield(evt,'newvalue')
  ev.NewValue = evt.newvalue;
elseif isfield(evt,'NewData')
  ev.NewValue = evt.NewData;
else
  ev.NewValue = [];
end

userfcn(src, ev);

end
