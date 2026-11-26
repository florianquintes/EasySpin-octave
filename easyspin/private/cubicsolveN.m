% cubicsolveN   Solve many cubic equations on [0,1] at once
%
%   [Z,d1,d2] = cubicsolveN(C,LoopFields)
%
%   Vectorized version of cubicsolve (see cubicsolve.c). C is a 4xN matrix
%   with the real coefficients of N cubic polynomials
%       y = C(1,k)*t^3 + C(2,k)*t^2 + C(3,k)*t + C(4,k)
%   Z is an Nx3 matrix with the roots in [0,1] of each polynomial, sorted
%   ascending, padded with NaN. If LoopFields is false, at most one root
%   per polynomial is returned (as in cubicsolve with MultipleRoots=false).
%   d1 and d2 contain the first and second derivatives at the root
%   positions (NaN-padded like Z).
%
%   The algorithm replicates cubicsolve.c exactly (same branching, same
%   Newton iteration, same exact formulas), so results are identical.

function [Z,d1,d2] = cubicsolveN(C,LoopFields)

if nargin<2, LoopFields = true; end

n = size(C,2);
Z = NaN(n,3);

a = C(1,:);
b = C(2,:);
c = C(3,:);
d = C(4,:);

if all(a==0) && all(b==0) && all(c==0) && all(d==0)
  error('All coefficients of the cubic spline are zero!');
end

% Monotonicity test and early rejection (as in cubicsolve.c)
isMonotonic = false(1,n);
if ~LoopFields
  isMonotonic = (c.*(3*a+2*b+c)>0) & (c.*a<0);
end
SameSign = (a+b+c+d).*d > 0;

reject = false(1,n);
reject(isMonotonic) = SameSign(isMonotonic);
idx = find(~isMonotonic & ~reject);
if ~isempty(idx)
  yex = d(idx) + c(idx).*(2*a(idx)+b(idx))./(3*a(idx)+2*b(idx));
  reject(idx) = SameSign(idx) & yex.*d(idx) > 0;
end

% Roots at t=0
isZeroRoot = (d==0) & ~reject;
Z(isZeroRoot,1) = 0;

% Newton-Raphson on monotonic cubics
active = isMonotonic & ~reject & ~isZeroRoot;
converged = false(1,n);
leftRange = false(1,n);
t = NaN(1,n);
t(active) = -d(active)./(a(active)+b(active)+c(active));
for iStep = 1:11
  idx = find(active & ~converged & ~leftRange);
  if isempty(idx), break; end
  delta = ((a(idx).*t(idx)+b(idx)).*t(idx)+c(idx)).*t(idx)+d(idx);
  delta = delta./((3*a(idx).*t(idx)+2*b(idx)).*t(idx)+c(idx));
  tnew = t(idx) - delta;
  leftRange(idx) = tnew<0 | tnew>1;
  converged(idx) = abs(delta)<1e-11 & ~leftRange(idx);
  t(idx) = tnew;
end
Z(active & converged,1) = t(active & converged);

% Exact solver for all remaining entries
exact = ~reject & ~isZeroRoot & ~(active & converged);
idx = find(exact);
if ~isempty(idx)
  a_ = a(idx); b_ = b(idx); c_ = c(idx); d_ = d(idx);
  nE = numel(idx);
  roots = NaN(nE,3);

  allzero = a_==0 & b_==0 & c_==0 & d_==0;
  if any(allzero)
    error('All coefficients of the cubic spline are zero!');
  end

  % Cubic branch (C1 ~= 0)
  isCub = a_~=0;
  iC = find(isCub);
  if ~isempty(iC)
    ac = a_(iC);
    aa = b_(iC)./ac;
    bb = c_(iC)./ac;
    cc = d_(iC)./ac;
    Q = (aa.*aa-3*bb)/9;
    R = (2*aa.*aa.*aa-9*aa.*bb+27*cc)/54;
    QQQ = Q.*Q.*Q;
    three = R.*R < QQQ;
    % three real roots
    iT = iC(three);
    if ~isempty(iT)
      th = acos(R(three)./sqrt(QQQ(three)));
      Q2 = -2*sqrt(Q(three));
      s1 = Q2.*cos(th/3) - aa(three)/3;
      s2 = Q2.*cos((th+2*pi)/3) - aa(three)/3;
      s3 = Q2.*cos((th-2*pi)/3) - aa(three)/3;
      ok1 = s1>=0 & s1<=1; ok2 = s2>=0 & s2<=1; ok3 = s3>=0 & s3<=1;
      roots(iT,1) = s1; roots(iT,2) = s2; roots(iT,3) = s3;
      roots(iT(~ok1),1) = NaN;
      roots(iT(~ok2),2) = NaN;
      roots(iT(~ok3),3) = NaN;
    end
    % one real root
    iO = iC(~three);
    if ~isempty(iO)
      Ro = R(~three);
      A = -(abs(Ro)+sqrt(Ro.*Ro-QQQ(~three))).^(1/3);
      A(Ro<0) = -A(Ro<0);
      B = zeros(size(A));
      B(A~=0) = Q(~three)(A~=0)./A(A~=0);
      s1 = A + B - aa(~three)/3;
      ok1 = s1>=0 & s1<=1;
      roots(iO,1) = s1;
      roots(iO(~ok1),1) = NaN;
    end
  end

  % Quadratic branch (C1 == 0, C2 ~= 0)
  isQuad = ~isCub & b_~=0;
  iQ = find(isQuad);
  if ~isempty(iQ)
    R = c_(iQ).*c_(iQ) - 4*b_(iQ).*d_(iQ);
    hasReal = R>=0;
    iiQ = iQ(hasReal);
    if ~isempty(iiQ)
      R = R(hasReal);
      sqR = sqrt(R);
      sgn = ones(size(R));
      sgn(c_(iiQ)<0) = -1;
      Q = -(c_(iiQ) + sgn.*sqR)/2;
      s1 = Q./b_(iiQ);
      s2 = d_(iiQ)./Q;
      ok1 = s1>=0 & s1<=1;
      ok2 = s2>=0 & s2<=1;
      roots(iiQ,1) = s1;
      roots(iiQ,2) = s2;
      roots(iiQ(~ok1),1) = NaN;
      roots(iiQ(~ok2),2) = NaN;
    end
  end

  % Linear branch (C1 == 0, C2 == 0, C3 ~= 0)
  isLin = ~isCub & ~isQuad & c_~=0;
  iL = find(isLin);
  if ~isempty(iL)
    s1 = -d_(iL)./c_(iL);
    ok1 = s1>=0 & s1<=1;
    roots(iL,1) = s1;
    roots(iL(~ok1),1) = NaN;
  end

  % Sort ascending (NaN sorts to the end)
  roots = sort(roots,2);
  Z(idx,:) = roots;
end

% First and second derivatives at the roots (as in cubicsolve.c)
if nargout>1
  d1 = Z;
  d2 = Z;
  t = Z;
  valid = ~isnan(t);
  d1(valid) = (3*a(valid).*t(valid)+2*b(valid)).*t(valid)+c(valid);
  d2(valid) = 6*a(valid).*t(valid)+2*b(valid);
end

end
