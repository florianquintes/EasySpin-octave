function out = subsref(tbl, S)

if isempty(S), out = tbl; return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    h = tbl.hc;
    switch name
      case 'selection'
        val = getappdata(h,'ui_selection');
        if isempty(val), val = []; end
      case 'hc'
        val = h;
      case {'cellselectioncallback','keypressfcn','selectiontype','columnsortable'}
        val = getappdata(h,['ui_extra_' name]);
      otherwise
        try
          val = get(h,name);
        catch
          val = getappdata(h,['ui_extra_' name]);
        end
    end
    if numel(S)>1
      out = subsref(val,S(2:end));
    else
      out = val;
    end
  case {'()','{}'}
    if numel(S)==1
      out = tbl(S(1).subs{:});
    else
      out = subsref(tbl(S(1).subs{:}),S(2:end));
    end
  otherwise
    error('uitable shim: unsupported subscript type %s',S(1).type);
end

end
