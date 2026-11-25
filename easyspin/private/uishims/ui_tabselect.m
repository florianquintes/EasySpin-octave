% ui_tabselect  Select a tab in a shimmed uitabgroup

function ui_tabselect(panel, k)

st = getappdata(panel,'ui_tabs');
if isempty(st) || k<1 || k>numel(st.tabs), return; end
st.selected = k;
setappdata(panel,'ui_tabs',st);
ui_relayouttabs(panel);

end
