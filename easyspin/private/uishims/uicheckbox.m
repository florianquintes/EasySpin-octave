% uicheckbox  Octave shim for MATLAB uicheckbox
%
%   cb = uicheckbox(parent,'Name',value,...)

function cb = uicheckbox(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {}); %#ok<ASGLU>

h = uicontrol('Style','checkbox','Parent',parent);
cb = uicomp(h,'checkbox');
cb = ui_compapplyprops(cb,varargin);

end
