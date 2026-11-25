function out = subsref(g, S)

if isempty(S), out = g; return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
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
    if numel(S)>1
      out = subsref(val,S(2:end));
    else
      out = val;
    end
  case {'()','{}'}
    if numel(S)==1
      out = g(S(1).subs{:});
    else
      out = subsref(g(S(1).subs{:}),S(2:end));
    end
  otherwise
    error('uigridlayout: unsupported subscript type %s',S(1).type);
end

end
