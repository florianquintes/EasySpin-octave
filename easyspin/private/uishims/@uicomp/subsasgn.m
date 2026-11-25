function c = subsasgn(c, S, val)

tag = 'ASGN';
if isempty(S), return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    h = c.hc;
    if numel(S)>1
      if strcmp(name,'layout')
        lay = getappdata(h,'ui_layout');
        if isempty(lay), lay = struct('row',[],'column',[]); end
        if strcmp(S(2).type,'.')
          switch lower(S(2).subs)
            case 'row', lay.row = val;
            case 'column', lay.column = val;
          end
        end
        setappdata(h,'ui_layout',lay);
        ui_relayoutparent(h);
      elseif strcmp(name,'userdata')
        ud = get(h,'userdata');
        if isempty(ud) && ~iscell(ud), ud = {}; end
        if strcmp(S(2).type,'{}')
          ud{S(2).subs{:}} = val;
        elseif strcmp(S(2).type,'()')
          ud(S(2).subs{:}) = val;
        else
          ud.(S(2).subs) = val;
        end
        set(h,'userdata',ud);
      end
      return
    end
    ui_compsetprop(c,name,val);
  case {'()','{}'}
    s = struct(c);
    idx = S(1).subs;
    try
      el = s(idx{:});
    catch
      % grow the array; struct growth works where object growth fails
      s(idx{:}) = struct('hc',[],'style','');
      el = s(idx{:});
    end
    if numel(S)==1
      s(idx{:}) = struct(val);
    else
      el = subsasgn(class(el,'uicomp'),S(2:end),val);
      s(idx{:}) = struct(el);
    end
    c = class(s,'uicomp');
  otherwise
    error('uicomp: unsupported subscript type %s',S(1).type);
end

end
