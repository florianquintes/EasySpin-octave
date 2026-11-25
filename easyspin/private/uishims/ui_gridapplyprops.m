function g = ui_gridapplyprops(g, args)

panel = g.panel;
st = getappdata(panel,'ui_grid');
k = 1;
while k<=numel(args)
  name = lower(args{k});
  val = args{k+1};
  switch name
    case 'rowheight'
      st.rowheight = val;
    case 'columnwidth'
      st.colwidth = val;
    case 'padding'
      st.padding = val;
    case 'spacing'
      st.spacing = val;
      st.rowspacing = val;
      st.colspacing = val;
    case 'rowspacing'
      st.rowspacing = val;
    case 'columnspacing'
      st.colspacing = val;
    case 'tag'
      set(panel,'tag',val);
    case 'visible'
      set(panel,'visible',val);
    case 'backgroundcolor'
      set(panel,'backgroundcolor',val);
    case 'position'
      set(panel,'units','pixels','position',val);
    case 'layout'
      lay = struct('row',[],'column',[]);
      if isstruct(val)
        if isfield(val,'Row'), lay.row = val.Row; end
        if isfield(val,'Column'), lay.column = val.Column; end
      end
      setappdata(panel,'ui_layout',lay);
    case 'title'
      % ignored for grids
    otherwise
      try
        set(panel,name,val);
      catch
      end
  end
  k = k+2;
end
setappdata(panel,'ui_grid',st);

end
