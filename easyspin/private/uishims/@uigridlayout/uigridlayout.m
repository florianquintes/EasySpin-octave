% uigridlayout  Octave shim for MATLAB uigridlayout
%
%   g = uigridlayout(parent,[rows cols],'Name',value,...)
%
% Simulates a MATLAB grid layout container with a uipanel. Grid geometry
% is stored in the panel's application data; children are discovered from
% the panel's Children list and positioned by ui_relayout.

function g = uigridlayout(parent, gridsize, varargin)

container = ui_container(parent);

if nargin<2, gridsize = [1 1]; end

panel = uipanel(container,'bordertype','none');
try
  set(panel,'backgroundcolor',get(container,'color'));
catch
end

st.rows = gridsize(1);
st.cols = gridsize(2);
st.rowheight = {};
st.colwidth = {};
st.padding = [0 0 0 0];
st.spacing = 10;
st.rowspacing = 10;
st.colspacing = 10;
setappdata(panel,'ui_grid',st);
setappdata(panel,'ui_layout',[]);  % no explicit layout: flow placement

g.panel = panel;
g = class(g,'uigridlayout');

% apply constructor name/value pairs
g = ui_gridapplyprops(g, varargin);

ui_relayout(g);
ui_relayoutparent(panel);

end
