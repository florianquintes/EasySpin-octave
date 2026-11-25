function val = get(c, name)

S = struct('type','.','subs',name);
S(1).type = '.';
S(1).subs = name;
val = subsref(c,S);

end
