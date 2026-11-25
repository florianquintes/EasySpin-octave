function ui_relayoutparent(h)

p = get(h,'parent');
while ishghandle(p) && ~strcmp(get(p,'type'),'figure')
  if ~isempty(getappdata(p,'ui_grid'))
    ui_relayout(p);
    return
  elseif ~isempty(getappdata(p,'ui_tabs'))
    ui_relayouttabs(p);
    return
  end
  p = get(p,'parent');
end

end
