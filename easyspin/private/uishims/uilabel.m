% uilabel  Octave shim for MATLAB uilabel
%
%   lbl = uilabel(parent,'Name',value,...)

function lbl = uilabel(parent, varargin)

[parent, varargin] = ui_parseargs(parent, varargin, {});

h = uicontrol('Style','text','Parent',parent);
lbl = uicomp(h,'text');
lbl = ui_compapplyprops(lbl,varargin);

end
