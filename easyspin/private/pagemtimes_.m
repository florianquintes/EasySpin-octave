% pagemtimes_  Batched matrix multiplication over array pages
%
%   C = pagemtimes_(A,B)
%
%   Computes C(:,:,k1,k2,...) = A(:,:,k1,k2,...)*B(:,:,k1,k2,...) over all
%   pages, with implicit expansion of singleton page dimensions. This is a
%   replacement for MATLAB's pagemtimes (R2020b), which is not available
%   in Octave. Only the two-input form without transposition options is
%   supported.

function C = pagemtimes_(A,B)

sa = size(A);
sb = size(B);
if ndims(A)<3, sa(3) = 1; end
if ndims(B)<3, sb(3) = 1; end
nd = max(numel(sa),numel(sb));
sa(end+1:nd) = 1;
sb(end+1:nd) = 1;

pa = sa(3:nd);
pb = sb(3:nd);
pc = max(pa,pb);
if any(pa~=pc & pa~=1) || any(pb~=pc & pb~=1)
  error('pagemtimes_: page dimensions are not compatible.');
end

ma = sa(1); na = sa(2);
nb = sb(1); nc = sb(2);
if na~=nb
  error('pagemtimes_: inner matrix dimensions do not agree.');
end

nPages = prod(pc);
ks = 1:nPages;
idxC = cell(1,nd-2);
[idxC{:}] = ind2sub(pc,ks);

ka = ones(1,nPages);
kb = ones(1,nPages);
for d = 1:nd-2
  if pa(d)==1
    idxA = ones(1,nPages);
  else
    idxA = idxC{d};
  end
  if pb(d)==1
    idxB = ones(1,nPages);
  else
    idxB = idxC{d};
  end
  ka = ka + (idxA-1)*prod(sa(3:d+1));
  kb = kb + (idxB-1)*prod(sb(3:d+1));
end

A = reshape(A,[ma*na prod(pa)]);
B = reshape(B,[nb*nc prod(pb)]);
C = zeros(ma,nc,nPages);

for p = 1:nPages
  C(:,:,p) = reshape(A(:,ka(p)),ma,na) * reshape(B(:,kb(p)),nb,nc);
end

C = reshape(C,[ma nc pc]);

end
