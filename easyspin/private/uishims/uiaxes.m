% uiaxes  Octave shim for MATLAB uiaxes
%
%   ax = uiaxes(parent,'Name',value,...)
%
% Returns a plain axes object; grids position it like any other child.

function ax = uiaxes(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {}); %#ok<ASGLU>

ax = axes('Parent',parent);

k = 1;
while k<=numel(varargin)
  name = lower(varargin{k});
  val = varargin{k+1};
  switch name
    case 'layer'
      set(ax,'layer',val);
    case 'units'
      set(ax,'units',val);
    otherwise
      try
        set(ax,name,val);
      catch
      end
  end
  k = k+2;
end

ui_relayoutparent(ax);

end
