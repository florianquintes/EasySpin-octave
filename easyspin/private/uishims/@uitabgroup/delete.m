function delete(tg)

if isobject(tg)
  if ishghandle(tg.panel)
    delete(tg.panel);
  end
end

end
