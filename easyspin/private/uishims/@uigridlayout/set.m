function g = set(g, varargin)

g = ui_gridapplyprops(g, varargin);
ui_relayout(g);
ui_relayoutparent(g.panel);

end
