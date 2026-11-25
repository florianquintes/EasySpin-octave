% ui_resolvecell  Resolve grid size tokens ('1x', '2.5x', pixel numbers)
%
%   dims = ui_resolvecell(cellentries, n, total, spacing)
%
% cellentries may be a cell array of tokens (numbers = pixels, 'Nx' =
% stretch with weight N), a numeric vector, or empty. Entries beyond the
% list default to weight 1 ('1x').

function dims = ui_resolvecell(entries, n, total, spacing)

dims = ones(1,n);  % default: stretch weight 1
if isempty(entries), entries = {}; end
if isnumeric(entries), entries = num2cell(entries(:).'); end
if ~iscell(entries), entries = {entries}; end

weights = ones(1,n);
px = zeros(1,n);
for k = 1:n
  if k<=numel(entries)
    e = entries{k};
    if ischar(e)
      w = sscanf(e,'%fx');
      if isempty(w), w = 1; end
      weights(k) = w;
    elseif isnumeric(e) && isscalar(e)
      px(k) = e;
      weights(k) = 0;
    end
  end
end

stretchtotal = total - sum(px) - spacing*(n-1);
if stretchtotal<0, stretchtotal = 0; end
wsum = sum(weights);
if wsum>0
  dims = px + weights*stretchtotal/wsum;
else
  dims = px;
end

end
