% uicomp  Internal constructor for the uicontrol wrapper class
%
%   c = uicomp(h, style)
%
% h is a uicontrol handle, style is the uicontrol style string. Used by
% the uilabel/uibutton/uidropdown/uicheckbox/uieditfield/uislider shims.

function c = uicomp(h, style)

if nargin==0
  % placeholder element for growing object arrays in Octave
  c.hc = [];
  c.style = '';
  c = class(c,'uicomp');
  return
end

c.hc = h;
c.style = style;
c = class(c,'uicomp');

end
