function val = get(tg, name)

S = struct('type','.','subs','');
S(1).subs = name;
val = subsref(tg,S);

end
