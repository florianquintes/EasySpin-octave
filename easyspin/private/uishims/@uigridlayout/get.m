function val = get(g, name)

name = lower(name);
panel = g.panel;
st = getappdata(panel,'ui_grid');
switch name
  case 'rowheight'
    val = st.rowheight;
  case 'columnwidth'
    val = st.colwidth;
  case 'padding'
    val = st.padding;
  case 'spacing'
    val = st.spacing;
  case 'rowspacing'
    val = st.rowspacing;
  case 'columnspacing'
    val = st.colspacing;
  case 'layout'
    val = getappdata(panel,'ui_layout');
  case 'children'
    val = flip(get(panel,'children'));
  case 'panel'
    val = panel;
  otherwise
    try
      val = get(panel,name);
    catch
      val = [];
    end
end

end
