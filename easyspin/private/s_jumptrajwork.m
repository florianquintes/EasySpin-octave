% s_jumptrajwork   Generate one kinetic Monte Carlo jump trajectory
%
%   [stateTraj,qTraj] = s_jumptrajwork(u,start,cumulTPM,qStates,statesOnly)
%
%   Generates a single trajectory of a Markov jump process with transition
%   probability matrix cumulTPM (cumulative along the state dimension).
%   This function is called through parapply (see Opt.nCPU) once per
%   trajectory by stochtraj_jump. It must be a separate file (not a
%   subfunction), so that it can be passed to the parallel workers.
%
%   Inputs:
%     u         1xnSteps vector of random numbers in (0,1)
%     start     initial state index
%     cumulTPM  nStates x nStates cumulative transition probability matrix
%     qStates   4 x nStates quaternions for the states ([] if statesOnly)
%     statesOnly whether rotation trajectories are needed
%
%   Outputs:
%     stateTraj  nSteps x 1 trajectory of state indices
%     qTraj      4 x nSteps quaternion trajectory ([] if statesOnly)

function [stateTraj,qTraj] = s_jumptrajwork(u,start,cumulTPM,qStates,statesOnly)

nSteps = numel(u);
stateTraj = zeros(nSteps,1);
stateTraj(1) = start;
if ~statesOnly
  qTraj = zeros(4,nSteps);
  qTraj(:,1) = qStates(:,start);
else
  qTraj = [];
end

state = start;
for iStep = 2:nSteps
  state = find(cumulTPM(state,:)>u(iStep-1),1);
  stateTraj(iStep) = state;
  if ~statesOnly
    qTraj(:,iStep) = qStates(:,state);
  end
end

end
