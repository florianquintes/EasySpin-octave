% optimalassignment  Solve a square linear assignment problem
%
%   pairs = optimalassignment(cost)
%
%   Finds the one-to-one assignment of rows to columns that minimizes the
%   total cost. cost must be a square n-by-n matrix. pairs is n-by-2, with
%   one row per assigned row: pairs(k,:) = [rowIdx colIdx].
%
%   Replacement for MATLAB's matchpairs (not available in Octave), used
%   with square cost matrices. Implements the shortest augmenting path
%   algorithm of Jonker-Volgenant in O(n^3).
%
%   Literature:
%     R. Jonker, A. Volgenant, "A shortest augmenting path algorithm for
%     dense and sparse linear assignment problems", Computing 38, 325-340
%     (1987). DOI 10.1007/BF02278710.

function pairs = optimalassignment(cost)

n = size(cost,1);
if size(cost,2)~=n
  error('Cost matrix must be square.');
end

% Internal indexing: columns 1..n+1 with column 1 as dummy; potentials
% u(r+1) for row r, v(j) and p(j) for column index j.
INF = inf;
u = zeros(1,n+1);
v = zeros(1,n+1);
p = zeros(1,n+1);   % p(j): row assigned to column j
way = zeros(1,n+1);

for i = 1:n
  p(1) = i;
  j0 = 1;
  minv = INF*ones(1,n+1);
  used = false(1,n+1);
  while true
    used(j0) = true;
    i0 = p(j0);
    delta = INF;
    j1 = 0;
    for j = 2:n+1
      if ~used(j)
        cur = cost(i0,j-1) - u(i0+1) - v(j);
        if cur < minv(j)
          minv(j) = cur;
          way(j) = j0;
        end
        if minv(j) < delta
          delta = minv(j);
          j1 = j;
        end
      end
    end
    for j = 1:n+1
      if used(j)
        u(p(j)+1) = u(p(j)+1) + delta;
        v(j) = v(j) - delta;
      else
        minv(j) = minv(j) - delta;
      end
    end
    j0 = j1;
    if p(j0)==0
      break
    end
  end
  while true
    j1 = way(j0);
    p(j0) = p(j1);
    j0 = j1;
    if j0==1
      break
    end
  end
end

pairs = zeros(n,2);
for c = 1:n
  if p(c+1)>0
    pairs(p(c+1),:) = [p(c+1) c];
  end
end

end
