function delete(tbl)

if isobject(tbl)
  if ishghandle(tbl.hc)
    delete(tbl.hc);
  end
end

end
