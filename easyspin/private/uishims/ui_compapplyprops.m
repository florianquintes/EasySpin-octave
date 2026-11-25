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

end
