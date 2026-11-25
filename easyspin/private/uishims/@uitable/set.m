function tbl = set(tbl, varargin)

k = 1;
while k<=numel(varargin)
  S = struct('type','.','subs','');
  S(1).subs = varargin{k};
  tbl = subsasgn(tbl,S,varargin{k+1});
  k = k+2;
end

end
