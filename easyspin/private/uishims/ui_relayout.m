% ui_relayout  Position all children of a uigridlayout shim panel
%
%   ui_relayout(panel)
%
% panel is the uipanel handle backing a grid (or a @uigridlayout object).
% Grid geometry is stored in the panel's 'ui_grid' application data.
% Children are discovered from the panel's Children list. Per-child layout
% (row, column, spans) is stored in each child's 'ui_layout' application
% data; children without layout data are placed in flow order
% (creation order, row-major) into free cells.

function ui_relayout(grid)

if isobject(grid)
  panel = grid.panel;
else
  panel = grid;
end
st = getappdata(panel,'ui_grid');
if isempty(st), return; end

sz = size(panel);
if sz(1)==0, return; end

pos = get(panel,'position');
% ensure pixel units
unit = get(panel,'units');
set(panel,'units','pixels');
if ~strcmp(unit,'pixels')
  pos = get(panel,'position');
end

pad = st.padding;  % [left bottom right top]
inner = [pos(1)+pad(1), pos(2)+pad(2), pos(3)-pad(1)-pad(3), pos(4)-pad(2)-pad(4)];
if inner(3)<0, inner(3) = 0; end
if inner(4)<0, inner(4) = 0; end

spc = st.spacing;
rsp = st.rowspacing;
csp = st.colspacing;

rowh = ui_resolvecell(st.rowheight, st.rows, inner(4), rsp);
colw = ui_resolvecell(st.colwidth, st.cols, inner(3), csp);

kids = get(panel,'children');
% children are returned newest-first; flow order is creation order
kids = flip(kids);

occupied = false(st.rows, st.cols);
for k = 1:numel(kids)
  kid = kids(k);
  if ~ishghandle(kid), continue; end
  lay = getappdata(kid,'ui_layout');
  if isempty(lay) || ~isstruct(lay) || isempty(lay.row) || isempty(lay.column)
    % flow placement: first free cell, row-major
    r = 0; c = 0;
    for rr = 1:st.rows
      for cc = 1:st.cols
        if ~occupied(rr,cc), r = rr; c = cc; break; end
      end
      if r>0, break; end
    end
    if r==0, continue; end
    rowspan = 1; colspan = 1;
    occupied(r,c) = true;
  else
    r = lay.row(1);
    if numel(lay.row)>1, rowspan = lay.row(2)-lay.row(1)+1; else, rowspan = 1; end
    c = lay.column(1);
    if numel(lay.column)>1, colspan = lay.column(2)-lay.column(1)+1; else, colspan = 1; end
    occupied(max(1,min(st.rows,r)),max(1,min(st.cols,c))) = true;
  end

  if r>st.rows || c>st.cols, continue; end

  x = pad(1)+sum(colw(1:c-1)) + csp*(c-1);
  w = sum(colw(c:min(c+colspan-1,st.cols))) + csp*max(0,colspan-1);
  ch = sum(rowh(r:min(r+rowspan-1,st.rows))) + rsp*max(0,rowspan-1);
  if w<=0 || ch<=0, continue; end

  % Child positions are relative to the grid panel (row 1 at the top)
  y = pos(4)-pad(4)-ch - (sum(rowh(1:r-1)) + rsp*(r-1));
  ui_placechild(kid, [x y w ch]);
end

set(panel,'units',unit);

end
