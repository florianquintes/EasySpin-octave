% ui_compvalue  Convert a uicomp control's value to MATLAB semantics
%
%   val = ui_compvalue(c)
%
% For dropdowns with ItemsData, the value is the ItemsData entry of the
% selected item; for numeric edit fields, the string is converted to a
% number.

function val = ui_compvalue(c)

h = c.hc;
switch c.style
  case 'popupmenu'
    items = get(h,'string');
    if ischar(items), items = {items}; end
    idx = get(h,'value');
    id = getappdata(h,'ui_itemsdata');
    if ~isempty(id) && numel(id)==numel(items)
      val = id(idx);
    elseif idx>=1 && idx<=numel(items)
      val = items{idx};
    else
      val = idx;
    end
  case 'edit'
    if strcmp(getappdata(h,'ui_kind'),'numeric')
      val = str2double(get(h,'string'));
    else
      val = get(h,'string');
    end
  otherwise
    val = get(h,'value');
end

end
