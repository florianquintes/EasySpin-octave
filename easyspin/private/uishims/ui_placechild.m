% ui_placechild  Set the pixel position of a grid child
%
%   ui_placechild(h, pos)
%
% h is a graphics handle (uicontrol, axes, uitable, uipanel) or an old-style
% shim wrapper object (struct with a .panel field).

function ui_placechild(h, pos)

if isobject(h)
  ui_placechild(h.panel, pos);
  return
end
if ~ishghandle(h), return; end

tp = get(h,'type');
set(h,'units','pixels');
if strcmp(tp,'uipanel')
  set(h,'position',pos);
  if ~isempty(getappdata(h,'ui_grid'))
    ui_relayout(h);
  elseif ~isempty(getappdata(h,'ui_tabs'))
    ui_relayouttabs(h);
  end
else
  set(h,'position',pos);
end

end
