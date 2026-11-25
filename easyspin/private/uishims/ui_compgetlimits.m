function val = ui_compgetlimits(c, name)

h = c.hc;
if strcmp(name,'limits')
  val = [get(h,'min'),get(h,'max')];
else  % step
  lim = [get(h,'min'),get(h,'max')];
  ss = get(h,'sliderstep');
  if isempty(ss) || lim(2)<=lim(1)
    val = 1;
  else
    val = ss(1)*(lim(2)-lim(1));
  end
end

end
