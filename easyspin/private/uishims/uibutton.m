% uibutton  Octave shim for MATLAB uibutton
%
%   btn = uibutton(parent,'Name',value,...)
%   btn = uibutton(parent,'state','Name',value,...)   % state button

function btn = uibutton(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {'state'});

if strcmp(styleword,'state')
  style = 'togglebutton';
else
  style = 'pushbutton';
end

h = uicontrol('Style',style,'Parent',parent);
btn = uicomp(h,style);
btn = ui_compapplyprops(btn,varargin);

end
