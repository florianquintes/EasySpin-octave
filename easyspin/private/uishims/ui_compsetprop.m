% ui_compsetprop  Set a property on a uicomp wrapper, mapping MATLAB
% uifigure component property names to Octave uicontrol properties.

function ui_compsetprop(c, name, val)

if numel(c)>1
  for kk = 1:numel(c)
    ui_compsetprop(c(kk), name, val);
  end
  return
end

h = c.hc;
switch name
  case 'text'
    set(h,'string',val);
  case 'value'
    if strcmp(c.style,'popupmenu')
      items = get(h,'string');
      if ischar(items), items = {items}; end
      id = getappdata(h,'ui_itemsdata');
      if iscell(id) && all(cellfun(@isnumeric,id))
        id = [id{:}];
      end
      if ischar(val) || (iscell(val) && isscalar(val) && ischar(val{1}))
        s = val;
        if iscell(s), s = s{1}; end
        idx = find(strcmp(items,s),1);
        if isempty(idx)
          v = str2double(s);
          if ~isempty(id) && any(id==v)
            idx = find(id==v,1);
          elseif ~isnan(v) && v>=1 && v<=numel(items) && v==round(v)
            idx = v;
          else
            idx = 1;
          end
        end
        set(h,'value',idx);
      else
        % Numeric values are interpreted like MATLAB dropdown values:
        % first against ItemsData, then as an index into Items.
        if ~isempty(id) && any(id==val)
          idx = find(id==val,1);
        elseif ~isempty(val) && val>=1 && val<=numel(items) && val==round(val)
          idx = val;
        else
          idx = 1;
        end
        set(h,'value',idx);
      end
    elseif strcmp(c.style,'edit') && strcmp(getappdata(h,'ui_kind'),'numeric')
      set(h,'string',num2str(val));
    elseif strcmp(c.style,'edit') && strcmp(getappdata(h,'ui_kind'),'textarea')
      set(h,'string',val);
    elseif strcmp(c.style,'edit')
      if ischar(val) || iscell(val)
        set(h,'string',val);
      else
        set(h,'string',num2str(val));
      end
    else
      set(h,'value',val);
    end
  case 'items'
    set(h,'string',val);
  case 'itemsdata'
    setappdata(h,'ui_itemsdata',val);
  case 'buttonpushedfcn'
    set(h,'callback',@(hh,ee) val(c,struct()));
  case 'valuechangedfcn'
    set(h,'callback',@(hh,ee) ui_valuechanged(h,val,c));
    setappdata(h,'ui_lastvalue',ui_compvalue(c));
  case 'statechangedfcn'
    set(h,'callback',@(hh,ee) ui_valuechanged(h,val,c));
    setappdata(h,'ui_lastvalue',ui_compvalue(c));
  case 'limits'
    if strcmp(c.style,'slider')
      set(h,'min',val(1),'max',val(2));
    end
  case 'step'
    if strcmp(c.style,'slider')
      lim = [get(h,'min'),get(h,'max')];
      if lim(2)>lim(1)
        set(h,'sliderstep',[val/(lim(2)-lim(1)),val/(lim(2)-lim(1))]);
      end
    end
  case 'tooltip'
    set(h,'tooltipstring',val);
  case 'fontcolor'
    set(h,'foregroundcolor',val);
  case 'foregroundcolor'
    set(h,'foregroundcolor',val);
  case 'backgroundcolor'
    set(h,'backgroundcolor',val);
  case {'horizontalalign','horizontalalignment'}
    if strcmp(c.style,'text') || strcmp(c.style,'edit')
      set(h,'horizontalalignment',val);
    end
  case 'position'
    set(h,'units','pixels','position',val);
    ui_relayoutparent(h);
  case 'layout'
    lay = struct('row',[],'column',[]);
    if isstruct(val)
      if isfield(val,'Row'), lay.row = val.Row; end
      if isfield(val,'Column'), lay.column = val.Column; end
    end
    setappdata(h,'ui_layout',lay);
    ui_relayoutparent(h);
  case {'placeholder','format','type','interpreter','fontsmoothing','verticalalign','verticalalignment','wordwrap'}
    % no Octave equivalent, ignore
  case 'enable'
    set(h,'enable',val);
  case 'visible'
    set(h,'visible',val);
  case 'tag'
    set(h,'tag',val);
  case 'userdata'
    set(h,'userdata',val);
  case 'fontsize'
    set(h,'fontsize',val);
  case 'fontweight'
    set(h,'fontweight',val);
  case 'fontname'
    set(h,'fontname',val);
  case 'string'
    set(h,'string',val);
  case 'callback'
    set(h,'callback',val);
  case 'keypressfcn'
    % Octave uicontrol has no keypressfcn, ignore
  otherwise
    try
      set(h,name,val);
    catch
      setappdata(h,['ui_extra_' name],val);
    end
end

end
