function out = subsref(c, S)

tag = 'REF';
if isempty(S), out = c; return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    h = c.hc;
    switch name
      case 'value'
        val = ui_compvalue(c);
      case 'text'
        val = get(h,'string');
      case 'items'
        val = get(h,'string');
      case 'itemsdata'
        val = getappdata(h,'ui_itemsdata');
      case 'layout'
        val = getappdata(h,'ui_layout');
      case 'hc'
        val = h;
      case {'limits','step'}
        val = ui_compgetlimits(c,name);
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
    s = struct(c);
    el = s(S(1).subs{:});
    if numel(S)==1
      out = class(el,'uicomp');
    else
      out = subsref(class(el,'uicomp'),S(2:end));
    end
  otherwise
    error('uicomp: unsupported subscript type %s',S(1).type);
end

end
