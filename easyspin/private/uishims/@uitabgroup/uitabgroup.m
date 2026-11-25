% uitabgroup  Octave shim for MATLAB uitabgroup
%
%   tg = uitabgroup(parent,'Name',value,...)
%
% Implements tab groups with a strip of toggle buttons ('top' or 'left')
% and one content panel per tab, stored in the panel's application data.

function tg = uitabgroup(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {}); %#ok<ASGLU>

panel = uipanel(parent,'bordertype','none');
try
  set(panel,'backgroundcolor',get(parent,'color'));
catch
end

st.tablocation = 'top';
st.tabs = [];
st.selected = 0;
setappdata(panel,'ui_tabs',st);
setappdata(panel,'ui_layout',[]);

% tab title strip
strip = uipanel(panel,'bordertype','none');
try
  set(strip,'backgroundcolor',get(panel,'backgroundcolor'));
catch
end
setappdata(strip,'ui_strip',panel);
st.strip = strip;
setappdata(panel,'ui_tabs',st);

tg.panel = panel;
tg = class(tg,'uitabgroup');

k = 1;
while k<=numel(varargin)
  name = lower(varargin{k});
  val = varargin{k+1};
  switch name
    case 'tablocation'
      st = getappdata(panel,'ui_tabs');
      st.tablocation = lower(val);
      setappdata(panel,'ui_tabs',st);
    case 'tag'
      set(panel,'tag',val);
    case 'visible'
      set(panel,'visible',val);
    otherwise
      try
        set(panel,name,val);
      catch
      end
  end
  k = k+2;
end

ui_relayouttabs(panel);
ui_relayoutparent(panel);

end
