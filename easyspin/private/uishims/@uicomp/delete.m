function delete(c)

if isobject(c)
  h = c.hc;
  if ishghandle(h)
    parent = get(h,'parent');
    delete(h);
    if ishghandle(parent) && ~isempty(getappdata(parent,'ui_grid'))
      ui_relayout(parent);
    end
  end
end

end
