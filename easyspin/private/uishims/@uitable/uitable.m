% uitable  Octave shim for MATLAB uitable (wraps Octave's native uitable)
%
%   tbl = uitable(parent,'Name',value,...)
%
% Properties without an Octave equivalent (Selection, SelectionType,
% CellSelectionCallback, KeyPressFcn, ColumnSortable) are stored and
% served by the wrapper.

function tbl = uitable(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {}); %#ok<ASGLU>

% create the native uitable
if isempty(parent)
  ht = __go_uitable__(gcf);
else
  ht = __go_uitable__(parent);
end

tbl.hc = ht;
tbl = class(tbl,'uitable');


% apply constructor properties
k = 1;
while k<=numel(varargin)
  name = lower(varargin{k});
  val = varargin{k+1};
  switch name
    case 'data'
      set(ht,'data',val);
    case 'selection'
      setappdata(ht,'ui_selection',val);
    case 'celleditcallback'
      set(ht,'celleditcallback',@(hh,evt) ui_tblcallback(tbl,evt,val));
    case 'cellselectioncallback'
      setappdata(ht,'ui_cellselectioncallback',val);
    case 'keypressfcn'
      setappdata(ht,'ui_keypressfcn',val);
    case {'selectiontype','columnsortable'}
      setappdata(ht,['ui_extra_' name],val);
    otherwise
      try
        set(ht,name,val);
      catch
        setappdata(ht,['ui_extra_' name],val);
      end
  end
  k = k+2;
end

end
