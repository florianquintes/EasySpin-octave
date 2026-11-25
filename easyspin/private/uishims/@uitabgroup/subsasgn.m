function tg = subsasgn(tg, S, val)

if isempty(S), return; end

switch S(1).type
  case '.'
    name = lower(S(1).subs);
    panel = tg.panel;
    switch name
      case 'selectedtab'
        if ishghandle(val)
          idx = 0;
          st = getappdata(panel,'ui_tabs');
          for k = 1:numel(st.tabs)
            if st.tabs(k).content==val
              idx = k;
              break;
            end
          end
          if idx>0, ui_tabselect(panel, idx); end
        elseif isnumeric(val) && isscalar(val)
          ui_tabselect(panel, val);
        end
      case 'visible'
        set(panel,'visible',val);
      case 'tag'
        set(panel,'tag',val);
      case 'position'
        set(panel,'units','pixels','position',val);
        ui_relayouttabs(panel);
        ui_relayoutparent(panel);
      case 'tablocation'
        st = getappdata(panel,'ui_tabs');
        st.tablocation = lower(val);
        setappdata(panel,'ui_tabs',st);
        ui_relayouttabs(panel);
      case 'layout'
        lay = struct('row',[],'column',[]);
        if isstruct(val)
          if isfield(val,'Row'), lay.row = val.Row; end
          if isfield(val,'Column'), lay.column = val.Column; end
        end
        setappdata(panel,'ui_layout',lay);
        ui_relayoutparent(panel);
      case 'userdata'
        if numel(S)>1
          ud = get(panel,'userdata');
          if isempty(ud) && ~iscell(ud), ud = {}; end
          if strcmp(S(2).type,'{}')
            ud{S(2).subs{:}} = val;
          elseif strcmp(S(2).type,'()')
            ud(S(2).subs{:}) = val;
          else
            ud.(S(2).subs) = val;
          end
          set(panel,'userdata',ud);
        else
          set(panel,'userdata',val);
        end
      otherwise
        try
          set(panel,name,val);
        catch
        end
    end
  case {'()','{}'}
    if numel(S)==1
      tg(S(1).subs{:}) = val;
    else
      tg(S(1).subs{:}) = subsasgn(tg(S(1).subs{:}),S(2:end),val);
    end
  otherwise
    error('uitabgroup: unsupported subscript type %s',S(1).type);
end

end
