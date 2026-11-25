% Propagate trajectories of orientational quaternions

% Implementation based on 
%  [1] Sezer, et al., J.Chem.Phys. 128, 165106 (2008)
%       https://doi.org/10.1063/1.2908075
%  [2] Leimkuhler, Appl.Math.Res.Express 2013, 34 (2013)
%       https://doi.org/10.1093/amrx/abs010
%    newer method for SDE integration that starts with weak convergence of 
%    order 1, but approaches weak convergence of order 2 exponentially fast

function q = stochtraj_proprottraj(q, Sim, iter)

nSteps = Sim.nSteps;
nTraj = Sim.nTraj;
dt = Sim.dt;
Sim.Diff = Sim.Diff(:);
Diff = Sim.Diff;
lambda = Sim.lambda;
LMK = Sim.LMK;
if ~isfield(Sim,'interpGrad')
  interpGrad = [];
else
  interpGrad = Sim.interpGrad;
end

isEigenPot = ~isempty(lambda);
isNumericPot = ~isempty(interpGrad);

if iter>1
    % If propagation is being extended, initialize q from the last set
  startStep = 1;
else
  % First step has already been initialized by starting orientation, so
  % skip to second step
  startStep = 2;
end

%  Pre-calculate angular steps due to random torques
%  (Eq. 61 from reference, without factor of 1/2)
randAngSteps = genRandSteps(Sim);

if ~isEigenPot && ~isNumericPot
  % No orienting potential: the angular step at every time step is known
  % in advance, so the sequential quaternion recursion
  %   q(iStep) = R(iStep)*q(iStep-1)
  % can be evaluated as a cumulative product of per-step rotation
  % matrices, computed with a parallel prefix scan (all pages at once).
  % This is mathematically identical to the loop below, but much faster
  % in engines without JIT compilation (e.g. Octave).
  nStepsScan = nSteps - startStep + 1;
  if nStepsScan>0
    if startStep==1
      % Propagation is being extended: start from the last orientation set
      q0 = q(:,:,end);
      q = zeros(4,nTraj,nSteps);
    else
      q0 = q(:,:,startStep-1);
    end
    AngSteps = randAngSteps(:,:,startStep:nSteps);
    for iTraj = 1:nTraj
      R = rotmatPages(AngSteps(:,iTraj,:));
      offset = 1;
      while offset<nStepsScan
        idxHi = offset+1:nStepsScan;
        idxLo = 1:nStepsScan-offset;
        R(:,:,idxHi) = pagemtimes4(R(:,:,idxHi),R(:,:,idxLo));
        offset = 2*offset;
      end
      q0t = reshape(repmat(q0(:,iTraj),1,1,nStepsScan),4,1,nStepsScan);
      qNew = pagemtimes4(R,q0t);
      q(:,iTraj,startStep:nSteps) = reshape(qNew,4,1,nStepsScan);
    end
  end
  return;
end

for iStep = startStep:nSteps
  
  if iStep==1
    qLast = q(:,:,end);
    q = zeros(4,nTraj,nSteps);
  else
    qLast = q(:,:,iStep-1);
  end
  
  currRandAngStep = randAngSteps(:,:,iStep);
  
  % Calculate total torque
  if isEigenPot
    % use Wigner functions of quaternions to calculate torque
    torque = stochtraj_calcanistorque(LMK, lambda, qLast);
    AngStep = torque.*(Diff*dt) + currRandAngStep;
  elseif isNumericPot
    % use orienting pseudopotential functions of Euler angles to calculate
    % torque
    [alpha, beta, gamma] = quat2euler(qLast,'active');
    grad = interpGrad([alpha.',beta.',gamma.']);
    torque = -reshape(grad,[],3).';
    AngStep = torque.*(Diff*dt) + currRandAngStep;
  else
    % If there is no orienting potential, then there is no torque to
    % calculate
    AngStep = currRandAngStep;
  end

  % Calculate size and normalized axis vector of angular step
  theta = sqrt(sum(AngStep.^2, 1));
  ux = AngStep(1,:,:)./theta;
  uy = AngStep(2,:,:)./theta;
  uz = AngStep(3,:,:)./theta;
  
  st = sin(theta/2);
  ct = cos(theta/2);

%   U = [    ct, -ux.*st, -uy.*st, -uz.*st; ...
%        ux.*st,      ct,  uz.*st, -uy.*st; ...
%        uy.*st, -uz.*st,      ct,  ux.*st; ...
%        uz.*st,  uy.*st, -ux.*st,      ct];

  % Calculate q for the first time step
  
  q1 = qLast(1,:);
  q2 = qLast(2,:);
  q3 = qLast(3,:);
  q4 = qLast(4,:);

  q(1,:,iStep) = q1.*ct - q2.*ux.*st - q3.*uy.*st - q4.*uz.*st;
  q(2,:,iStep) = q2.*ct + q1.*ux.*st - q4.*uy.*st + q3.*uz.*st;
  q(3,:,iStep) = q3.*ct + q4.*ux.*st + q1.*uy.*st - q2.*uz.*st;
  q(4,:,iStep) = q4.*ct - q3.*ux.*st + q2.*uy.*st + q1.*uz.*st;
  
%   diff = 1.0-sqrt(sum(q(:,:,iStep).*q(:,:,iStep), 1));
%   
%   if any(abs(diff(:)) > 1e-14)
%     error('Quaternions are not normalized on step %d.\n', iStep)
%   end
  
end

end

% Page-wise matrix multiplication of two arrays of 4x4 matrices
%   A and B are 4 x 4 x K, the result is C(:,:,k) = A(:,:,k)*B(:,:,k).
%   Equivalent to pagemtimes (MATLAB R2020b+, Octave 9+), implemented with
%   broadcasting so that it also works in older engines.
function C = pagemtimes4(A,B)

K = size(A,3);
C = zeros(4,size(B,2),K);
for r = 1:4
  Ar = reshape(A(r,:,:),4,1,K);
  for c = 1:size(B,2)
    C(r,c,:) = sum(Ar.*reshape(B(:,c,:),4,1,K),1);
  end
end

end

% Build the 4x4 left-multiplication rotation matrices for a batch of
% angular steps, one page (4x4) per trajectory and time step.
%   AngSteps is 3 x nTraj x nSteps, R is 4 x 4 x (nTraj*nSteps), with the
%   trajectory index varying fastest within each time step.
function R = rotmatPages(AngSteps)

theta = sqrt(sum(AngSteps.^2,1));
u = AngSteps./theta;
st = sin(theta/2);
a = u.*st;  % 3 x nTraj x nSteps
ct = cos(theta/2);

z = zeros(size(a));
ux = reshape(a(1,:,:)-z(1,:,:),1,1,[]);
uy = reshape(a(2,:,:)-z(2,:,:),1,1,[]);
uz = reshape(a(3,:,:)-z(3,:,:),1,1,[]);
ct = reshape(ct,1,1,[]);

R = cat(1,...
  cat(2,ct, -ux, -uy, -uz),...
  cat(2,ux,  ct,  uz, -uy),...
  cat(2,uy, -uz,  ct,  ux),...
  cat(2,uz,  uy, -ux,  ct));

end

function randAngStep = genRandSteps(Sim)
% generate random angular steps using one of two different MC integrators

% generate Gaussian random deviates
randns = randn(3,Sim.nTraj,Sim.nSteps);

switch Sim.Integrator
  case 'Euler-Maruyama'
    % standard method for integrating a first order SDE
    randAngStep = randns.*sqrt(2*Sim.Diff*Sim.dt);
  case 'Leimkuhler-Matthews'
    % see Ref. [2]
    randAngStep = (randns(:,:,1:end-1)+randns(:,:,2:end))/2 .* sqrt(2*Sim.Diff*Sim.dt);
end

end

