% uislider  Octave shim for MATLAB uislider
%
%   sl = uislider(parent,'Name',value,...)

function sl = uislider(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {});

h = uicontrol('Style','slider','Parent',parent);
sl = uicomp(h,'slider');
sl = ui_compapplyprops(sl,varargin);

end
