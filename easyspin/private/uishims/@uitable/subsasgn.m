function tbl = subsasgn(tbl, S, val)

if isempty(S), return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    h = tbl.hc;
    if numel(S)>1
      % nested assignment (e.g. tbl.Layout.Row) is not needed for tables
      return
    end
    switch name
      case 'data'
        set(h,'data',val);
      case 'selection'
        setappdata(h,'ui_selection',val);
      case 'celleditcallback'
        set(h,'celleditcallback',@(hh,evt) ui_tblcallback(h,evt,val));
      case {'cellselectioncallback','keypressfcn','selectiontype','columnsortable'}
        setappdata(h,['ui_extra_' name],val);
      otherwise
        try
          set(h,name,val);
        catch
          setappdata(h,['ui_extra_' name],val);
        end
    end
  case {'()','{}'}
    if numel(S)==1
      tbl(S(1).subs{:}) = val;
    else
      tbl(S(1).subs{:}) = subsasgn(tbl(S(1).subs{:}),S(2:end),val);
    end
  otherwise
    error('uitable shim: unsupported subscript type %s',S(1).type);
end

end
