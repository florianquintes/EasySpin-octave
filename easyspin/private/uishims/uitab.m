% uitab  Octave shim for MATLAB uitab
%
%   tab = uitab(tabgroup,'Title',title,'Name',value,...)
%
% Returns the content panel handle of the new tab; tab management is done
% by the @uitabgroup shim.

function tab = uitab(tg, varargin)

if isobject(tg)
  panel = tg.panel;
elseif ishghandle(tg)
  panel = tg;
else
  error('uitab: first argument must be a tab group');
end

st = getappdata(panel,'ui_tabs');
if isempty(st), error('uitab: invalid tab group'); end

strip = st.strip;
content = uipanel(panel,'bordertype','none');
try
  set(content,'backgroundcolor',get(panel,'backgroundcolor'));
catch
end

titlestr = '';
k = 1;
while k<=numel(varargin)
  if ischar(varargin{k}) && k+1<=numel(varargin) && strcmpi(varargin{k},'Title')
    titlestr = varargin{k+1};
    varargin(k:k+1) = [];
  else
    k = k+1;
  end
end

idx = numel(st.tabs)+1;
btn = uicontrol(strip,'Style','togglebutton','String',titlestr,...
  'units','pixels','Callback',@(h,e) ui_tabselect(panel, idx));
st.tabs(idx).title = titlestr;
st.tabs(idx).content = content;
st.tabs(idx).button = btn;
if st.selected==0
  st.selected = idx;
end
setappdata(panel,'ui_tabs',st);

k = 1;
while k<=numel(varargin)
  name = lower(varargin{k});
  val = varargin{k+1};
  switch name
    case 'title'
      set(btn,'string',val);
      st = getappdata(panel,'ui_tabs');
      st.tabs(idx).title = val;
      setappdata(panel,'ui_tabs',st);
    case 'tooltip'
      try
        set(btn,'tooltipstring',val);
      catch
      end
    case 'tag'
      set(content,'tag',val);
    case 'visible'
      set(content,'visible',val);
    otherwise
      try
        set(content,name,val);
      catch
      end
  end
  k = k+2;
end

tab = content;

end
