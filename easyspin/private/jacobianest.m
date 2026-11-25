
function [jac,err] = jacobianest(fun,x0,MaxRelStep)
% jacobianest: estimate of the Jacobian matrix of a vector valued function of n variables
% usage: [jac,err] = jacobianest(fun,x0)
%
% 
% arguments: (input)
%  fun - (vector valued) analytical function to differentiate.
%        fun must be a function of the vector or array x0.
% 
%  x0  - vector location at which to differentiate fun
%        If x0 is an nxm array, then fun is assumed to be
%        a function of n*m variables.
%
%
% arguments: (output)
%  jac - array of first partial derivatives of fun.
%        Assuming that x0 is a vector of length p
%        and fun returns a vector of length n, then
%        jac will be an array of size (n,p)
%
%  err - vector of error estimates corresponding to
%        each partial derivative in jac.
%
%
% Example: (nonlinear least squares)
%  xdata = (0:.1:1)';
%  ydata = 1+2*exp(0.75*xdata);
%  fun = @(c) ((c(1)+c(2)*exp(c(3)*xdata)) - ydata).^2;
%
%  [jac,err] = jacobianest(fun,[1 1 1])
%
%  jac =
%           -2           -2            0
%      -2.1012      -2.3222     -0.23222
%      -2.2045      -2.6926     -0.53852
%      -2.3096      -3.1176     -0.93528
%      -2.4158      -3.6039      -1.4416
%      -2.5225      -4.1589      -2.0795
%       -2.629      -4.7904      -2.8742
%      -2.7343      -5.5063      -3.8544
%      -2.8374      -6.3147      -5.0518
%      -2.9369      -7.2237      -6.5013
%      -3.0314      -8.2403      -8.2403
%
%  err =
%   5.0134e-15   5.0134e-15            0
%   5.0134e-15            0   2.8211e-14
%   5.0134e-15   8.6834e-15   1.5804e-14
%            0     7.09e-15   3.8227e-13
%   5.0134e-15   5.0134e-15   7.5201e-15
%   5.0134e-15   1.0027e-14   2.9233e-14
%   5.0134e-15            0   6.0585e-13
%   5.0134e-15   1.0027e-14   7.2673e-13
%   5.0134e-15   1.0027e-14   3.0495e-13
%   5.0134e-15   1.0027e-14   3.1707e-14
%   5.0134e-15   2.0053e-14   1.4013e-12
%
%  (At [1 2 0.75], jac should be numerically zero)
%
%
% See also: derivest, gradient, gradest
%
%
% Author: John D'Errico
% e-mail: woodchips@rochester.rr.com
% Release: 1.0
% Release date: 3/6/2007

if nargin<3
  MaxRelStep = 0.01;
end
StepRatio = 2 + 1e-7;
nSteps = 10;

% was a string supplied?
if ischar(fun)
  fun = str2func(fun);
end

% get the length of x0 for the size of jac
nx = numel(x0);
if numel(MaxRelStep)==1
  MaxRelStep = MaxRelStep*ones(1,nx);
end

% evaluate fun at the center point
f0 = fun(x0);
f0 = f0(:);
n = length(f0);
if n==0
  % empty begets empty
  jac = zeros(0,nx);
  err = jac;
  return
end
steps = StepRatio.^(0:-1:-nSteps);
nsteps = length(steps);

% total number of derivatives we will need to take
jac = zeros(n,nx);
err = jac;
for i = 1:nx % loop over all variables
  relativedelta = MaxRelStep(i)*steps;
  x0_i = x0(i);
  if x0_i ~= 0
    delta = x0_i*relativedelta;
  else
    delta = relativedelta;
  end
  
  % evaluate at each step, centered around x0_i
  % difference to give a second-order estimate
  fdel = zeros(n,nsteps);
  for j = 1:nsteps
    drawnow % allows loop to be interruptible
    fp = fun(swapelement(x0,i,x0_i + delta(j)));
    [fm,~,UserStop] = fun(swapelement(x0,i,x0_i - delta(j)));
    if UserStop % interrupt Jacobian estimation
      jac = []; err = []; return;
    end
    fdel(:,j) = fp(:) - fm(:);
  end
  
  % these are pure second-order estimates of the
  % first derivative, for each trial delta.
  derest = fdel.*repmat(0.5 ./ delta,n,1);

  % The error term on these estimates has a second-order
  % component, but also some 4th- and 6th-order terms in it.
  % Use Romberg exrapolation to improve the estimates to
  % 6th order, as well as to provide the error estimate.

  % Romberg extrapolation, vectorized over all n output components
  % (the per-component loop below was very slow in engines without JIT
  % compilation, e.g. Octave)
  rombexpon = [2 4];
  nexpon = length(rombexpon);
  ne = nsteps;
  nwin = ne - (nexpon+2) + 1;
  ind = bsxfun(@plus,(1:nexpon+2).',0:nwin-1);  % nwin x (nexpon+2)
  % (Octave flattens matrix subscripts, so index with ind(:) and reshape)
  rhs = permute(reshape(derest(:,ind(:)),n,nexpon+2,nwin),[2 3 1]);  % (nexpon+2) x nwin x n
  srinv = 1/StepRatio;
  rmat = ones(nexpon+2,nexpon+1);
  rmat(2,2:3) = srinv.^rombexpon;
  rmat(3,2:3) = srinv.^(2*rombexpon);
  rmat(4,2:3) = srinv.^(3*rombexpon);
  [qromb,rromb] = qr(rmat,0);
  rinv = rromb\eye(nexpon+1);
  cov1 = sum(rinv.^2,2); % 1 spare dof
  % batched page-wise products via reshaping (pages are contiguous blocks)
  tmp = reshape(qromb'*reshape(rhs,nexpon+2,[]),nexpon+1,nwin,n);
  rombcoefs = reshape(rinv*reshape(tmp,nexpon+1,[]),nexpon+1,nwin,n);
  der_romb = squeeze(rombcoefs(1,:,:)).';  % n x nwin
  resid = rhs - reshape(rmat*reshape(rombcoefs,nexpon+1,[]),nexpon+2,nwin,n);
  s = sqrt(sum(resid.^2,1));
  errest = squeeze(s).'*12.7062047361747*sqrt(cov1(1));  % n x nwin

  % trim off 3 estimates at each end of the scale
  nest = nwin;
  trim = [1:3, nest+(-2:0)];
  [der_romb,tags] = sort(der_romb,2);
  der_romb(:,trim) = [];
  tags(:,trim) = [];
  errest = errest(sub2ind(size(errest),repmat((1:n).',1,size(tags,2)),tags));

  % now pick the estimate with the lowest predicted error
  [err(:,i),ind] = min(errest,[],2);
  jac(:,i) = der_romb(sub2ind(size(der_romb),(1:n).',ind));

end

end


% =======================================
%      sub-functions
% =======================================
function vec = swapelement(vec,ind,val)
% swaps val as element ind, into the vector vec
vec(ind) = val;
end


