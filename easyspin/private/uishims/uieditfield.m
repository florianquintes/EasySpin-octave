% uieditfield  Octave shim for MATLAB uieditfield
%
%   ed = uieditfield(parent,'Name',value,...)
%   ed = uieditfield(parent,'numeric','Name',value,...)

function ed = uieditfield(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {'numeric','text'});

h = uicontrol('Style','edit','Parent',parent);
if strcmp(styleword,'numeric')
  setappdata(h,'ui_kind','numeric');
end
ed = uicomp(h,'edit');
ed = ui_compapplyprops(ed,varargin);

end
