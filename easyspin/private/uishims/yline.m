function yl = yline(ax, y, varargin)

% Octave shim for MATLAB yline: constant horizontal line in an axes
if isobject(ax), ax = ax.hc; end

yl = line('Parent',ax,'YData',[y y],'XData',get(ax,'xlim'));

k = 1;
while k<=numel(varargin)
  name = lower(varargin{k});
  val = varargin{k+1};
  switch name
    case 'displayname'
      set(yl,'displayname',val);
    case 'color'
      set(yl,'color',val);
    case 'linestyle'
      set(yl,'linestyle',val);
    case 'linewidth'
      set(yl,'linewidth',val);
    otherwise
      try
        set(yl,name,val);
      catch
      end
  end
  k = k+2;
end

end
