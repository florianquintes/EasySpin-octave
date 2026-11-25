function c = set(c, varargin)

k = 1;
while k<=numel(varargin)
  ui_compsetprop(c, lower(varargin{k}), varargin{k+1});
  k = k+2;
end

end
