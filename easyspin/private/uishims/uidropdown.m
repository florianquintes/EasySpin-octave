% uidropdown  Octave shim for MATLAB uidropdown
%
%   dd = uidropdown(parent,'Name',value,...)

function dd = uidropdown(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {}); %#ok<ASGLU>

h = uicontrol('Style','popupmenu','Parent',parent);
dd = uicomp(h,'popupmenu');
dd = ui_compapplyprops(dd,varargin);

end
