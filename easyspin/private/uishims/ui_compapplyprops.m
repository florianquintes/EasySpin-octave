% ui_compapplyprops  Apply constructor name/value pairs to a uicomp

function c = ui_compapplyprops(c, args)

k = 1;
while k<=numel(args)
  if k+1>numel(args)
    error('ui shim: property/value pairs are unbalanced');
  end
  ui_compsetprop(c, lower(args{k}), args{k+1});
  k = k+2;
end

% Components without an explicit Layout get flow-placed into the parent
% grid; always refresh the parent layout after construction. uicomp wraps
% a handle in .hc, container wrappers in .panel.
try
  h = c.hc;
catch
  h = c.panel;
end
ui_relayoutparent(h);

end
