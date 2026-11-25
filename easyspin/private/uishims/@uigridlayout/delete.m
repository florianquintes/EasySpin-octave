function delete(g)

if isobject(g)
  if ishghandle(g.panel)
    delete(g.panel);
  end
end

end
