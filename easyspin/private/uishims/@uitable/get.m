function val = get(tbl, name)

S = struct('type','.','subs',name);
val = subsref(tbl,S);

end
