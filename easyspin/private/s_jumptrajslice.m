% s_jumptrajslice   Generate a contiguous slice of Monte Carlo jump trajectories
%
%   [stateTraj,qTraj] = s_jumptrajslice(U,starts,cumulTPM,qStates,statesOnly)
%
%   Loops s_jumptrajwork over a slice of trajectories. Used by
%   stochtraj_jump for parallel trajectory generation (Opt.nCPU):
%   trajectories are split into contiguous slices, one slice per worker,
%   to keep the number of parallel jobs (and thus the communication
%   overhead) low.
%
%   Inputs:
%     U         nSteps x nSlice matrix of random numbers, one column per
%               trajectory
%     starts    1 x nSlice vector of initial state indices
%     cumulTPM  nStates x nStates cumulative transition probability matrix
%     qStates   4 x nStates quaternions for the states ([] if statesOnly)
%     statesOnly whether rotation trajectories are needed
%
%   Outputs:
%     stateTraj  nSteps x nSlice trajectories of state indices
%     qTraj      4 x nSteps x nSlice quaternion trajectories ([] if statesOnly)

function [stateTraj,qTraj] = s_jumptrajslice(U,starts,cumulTPM,qStates,statesOnly)

nSteps = size(U,1);
nSlice = size(U,2);
stateTraj = zeros(nSteps,nSlice);
if ~statesOnly
  qTraj = zeros(4,nSteps,nSlice);
else
  qTraj = [];
end

for k = 1:nSlice
  [stateTraj(:,k),qTraj_k] = s_jumptrajwork(U(:,k).',starts(k),cumulTPM,qStates,statesOnly);
  if ~statesOnly
    qTraj(:,:,k) = qTraj_k;
  end
end

end
