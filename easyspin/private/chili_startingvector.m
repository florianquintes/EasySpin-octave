function stvec = chili_startingvector(Basis,lambda)

if ~isempty(lambda) && numel(lambda)~=4
  error('This functions works only for potentials with M=0, L=2,4, and K=0,2.');
end

isPotential = any(lambda);
maxKp = 2;

isNuc1 = isfield(Basis,'pI1');
isNuc2 = isfield(Basis,'pI2');

nBasis = numel(Basis.L);
stvec = zeros(nBasis,1);

% Gauss-Legendre nodes and weights on [0,1] for the orientational integrals
% (fixed high-order quadrature instead of adaptive integration, which is
% much slower)
persistent glz glw
nGL = 200;
if isempty(glz) || numel(glz)~=nGL
  beta = (1:nGL-1)./sqrt(4*(1:nGL-1).^2-1);
  T = diag(beta,1) + diag(beta,-1);
  [V,D] = eig(T);
  x = diag(D);
  w = 2*(V(1,:).').^2;
  glz = (x+1)/2;
  glw = w/2;
end

if isPotential
  % Potential-dependent factors of the integrand, fixed for all basis
  % functions (see orifun below)
  A = zeros(size(glz));
  if lambda(1), A = A + lambda(1)/2*plegendre(2,0,glz); end
  if numel(lambda)>=3 && lambda(3), A = A + lambda(3)/2*plegendre(4,0,glz); end
  expA = exp(A);
  Bpot = zeros(size(glz));
  if numel(lambda)>=2 && lambda(2), Bpot = Bpot + lambda(2)/(2*sqrt(6))*plegendre(2,2,glz); end
  if numel(lambda)==4 && lambda(4), Bpot = Bpot + lambda(4)/(6*sqrt(10))*plegendre(4,2,glz); end
end

% Basis functions with non-zero starting-vector elements (vectorized
% selection instead of a loop over all basis functions)
keep = mod(Basis.L,2)==0 & mod(Basis.K,2)==0 & Basis.M==0 & Basis.jK==1 & abs(Basis.pS)==1;
if isNuc1, keep = keep & Basis.pI1==0; end
if isNuc2, keep = keep & Basis.pI2==0; end
idx = find(keep);

if ~isPotential
  % Zero potential: non-zero value only for L==K==0
  idx = idx(Basis.L(idx)==0 & Basis.K(idx)==0);
  stvec(idx) = 1;
else
  % Zero for axial potential (max Kp == 0) and K>0
  if maxKp==0
    idx = idx(Basis.K(idx)==0);
  end
  % Compute one value per distinct (L,K) pair
  LK = [Basis.L(idx) Basis.K(idx)];
  [uLK,~,jc] = unique(LK,'rows');
  vals = zeros(size(uLK,1),1);
  for q = 1:size(uLK,1)
    L = uLK(q,1);
    K = uLK(q,2);
    value = sum(glw.*plegendre(L,K,glz).*expA.*besseli(K/2,Bpot))*(2*pi);
    value = value * sqrt((2*L+1)/prod(L-K+1:L+K));
    if K==0
      value = value/sqrt(2);
    end
    vals(q) = value;
  end
  stvec(idx) = vals(jc);
end

stvec = stvec/norm(stvec);
stvec = sparse(stvec);

end
