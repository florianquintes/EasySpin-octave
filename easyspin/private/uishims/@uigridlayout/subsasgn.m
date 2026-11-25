function g = subsasgn(g, S, val)

if isempty(S), return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    panel = g.panel;
    if numel(S)>1
      % nested assignment, e.g. g.Layout.Row = 1
      if strcmp(name,'layout')
        lay = getappdata(panel,'ui_layout');
        if isempty(lay), lay = struct('row',[],'column',[]); end
        if strcmp(S(2).type,'.')
          switch lower(S(2).subs)
            case 'row', lay.row = val;
            case 'column', lay.column = val;
          end
        end
        setappdata(panel,'ui_layout',lay);
        ui_relayout(g);
        ui_relayoutparent(panel);
      end
      return
    end
    st = getappdata(panel,'ui_grid');
    switch name
      case 'rowheight'
        st.rowheight = val;
        setappdata(panel,'ui_grid',st);
        ui_relayout(g);
      case 'columnwidth'
        st.colwidth = val;
        setappdata(panel,'ui_grid',st);
        ui_relayout(g);
      case 'padding'
        st.padding = val;
        setappdata(panel,'ui_grid',st);
        ui_relayout(g);
      case 'spacing'
        st.spacing = val;
        st.rowspacing = val;
        st.colspacing = val;
        setappdata(panel,'ui_grid',st);
        ui_relayout(g);
      case 'rowspacing'
        st.rowspacing = val;
        setappdata(panel,'ui_grid',st);
        ui_relayout(g);
      case 'columnspacing'
        st.colspacing = val;
        setappdata(panel,'ui_grid',st);
        ui_relayout(g);
      case 'layout'
        lay = struct('row',[],'column',[]);
        if isstruct(val)
          if isfield(val,'Row'), lay.row = val.Row; end
          if isfield(val,'Column'), lay.column = val.Column; end
        end
        setappdata(panel,'ui_layout',lay);
        ui_relayout(g);
        ui_relayoutparent(panel);
      case 'children'
        % read-only, ignore
      otherwise
        try
          set(panel,name,val);
        catch
        end
        ui_relayout(g);
        ui_relayoutparent(panel);
    end
  case {'()','{}'}
    if numel(S)==1
      g(S(1).subs{:}) = val;
    else
      g(S(1).subs{:}) = subsasgn(g(S(1).subs{:}),S(2:end),val);
    end
  otherwise
    error('uigridlayout: unsupported subscript type %s',S(1).type);
end

end
