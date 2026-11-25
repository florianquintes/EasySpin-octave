% uitextarea  Octave shim for MATLAB uitextarea
%
%   ta = uitextarea(parent,'Name',value,...)
%
% Maps to a multiline edit uicontrol; Value is a cell array of strings.

function ta = uitextarea(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {});

h = uicontrol('Style','edit','Parent',parent,'Max',2,'Min',0);
setappdata(h,'ui_kind','textarea');
ta = uicomp(h,'edit');

k = 1;
while k<=numel(varargin)
  name = lower(varargin{k});
  val = varargin{k+1};
  switch name
    case 'value'
      if iscell(val)
        set(h,'string',val);
      else
        set(h,'string',char(val));
      end
    case 'editable'
      set(h,'enable','on');
    otherwise
      ui_compsetprop(ta,name,val);
  end
  k = k+2;
end

end
