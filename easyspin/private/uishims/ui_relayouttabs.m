% ui_relayouttabs  Position the tab strip and content panels of a shimmed
% uitabgroup and update tab visibility

function ui_relayouttabs(panel)

st = getappdata(panel,'ui_tabs');
if isempty(st), return; end

set(panel,'units','pixels');
pos = get(panel,'position');

stripw = 96;
striph = 26;
if strcmp(st.tablocation,'left')
  strippos = [0 0 stripw pos(4)];
  contentarea = [stripw 0 pos(3)-stripw pos(4)];
else
  strippos = [0 pos(4)-striph pos(3) striph];
  contentarea = [0 0 pos(3) pos(4)-striph];
end

set(st.strip,'position',strippos);
set(st.strip,'units','pixels');

% lay out buttons in the strip
n = numel(st.tabs);
if n>0
  if strcmp(st.tablocation,'left')
    bh = min(24, striph/max(n,1));
    for k = 1:n
      set(st.tabs(k).button,'units','pixels',...
          'position',[2, striph-k*bh-1, stripw-4, bh-2]);
    end
  else
    bw = pos(3)/max(n,1);
    for k = 1:n
      set(st.tabs(k).button,'units','pixels',...
          'position',[(k-1)*bw+1, 2, bw-2, striph-4]);
    end
  end
end

% position content panels
for k = 1:n
  set(st.tabs(k).content,'units','pixels','position',contentarea);
  if k==st.selected
    set(st.tabs(k).content,'visible','on');
  else
    set(st.tabs(k).content,'visible','off');
  end
  if ~isempty(getappdata(st.tabs(k).content,'ui_grid'))
    ui_relayout(st.tabs(k).content);
  end
end

end
