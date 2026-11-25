function out = subsref(tg, S)

if isempty(S), out = tg; return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    panel = tg.panel;
    st = getappdata(panel,'ui_tabs');
    switch name
      case 'children'
        val = [];
        for k = 1:numel(st.tabs)
          val(k) = st.tabs(k).content;
        end
        if isempty(val), val = []; end
      case 'selectedtab'
        if st.selected>=1 && st.selected<=numel(st.tabs)
          val = st.tabs(st.selected).content;
        else
          val = [];
        end
      case 'tablocation'
        val = st.tablocation;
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
      out = tg(S(1).subs{:});
    else
      out = subsref(tg(S(1).subs{:}),S(2:end));
    end
  otherwise
    error('uitabgroup: unsupported subscript type %s',S(1).type);
end

end
