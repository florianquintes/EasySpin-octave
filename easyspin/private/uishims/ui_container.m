% ui_container  Unwrap a shim parent object to its container handle

function h = ui_container(parent)

if isobject(parent)
  h = parent.panel;  % uigridlayout, uitabgroup and uitab wrappers
else
  h = parent;
end

end
