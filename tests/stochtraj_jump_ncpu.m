function ok = test(opt)

% Parallel generation of kinetic Monte Carlo jump trajectories
% (Opt.nCPU) must give the same trajectories as serial generation, given
% the same random number seed.

Sys.TransRates = [-1 1; 1 -1]*2e6;
Sys.Orientations = [0 0 0; 0.3 0.2 0.1].';

Par.dt = 1e-7;
Par.nSteps = 3000;
Par.nTraj = 40;

Opt.statesOnly = false;
Opt.Verbosity = 0;

reseed(42);
[stateTraj1,qTraj1] = stochtraj_jump(Sys,Par,Opt);

Opt.nCPU = 4;
reseed(42);
[stateTraj2,qTraj2] = stochtraj_jump(Sys,Par,Opt);
ok(1) = isequal(stateTraj1,stateTraj2) && isequal(qTraj1,qTraj2);

% States only (no rotation trajectories)
Opt.statesOnly = true;
Opt.nCPU = 1;
reseed(42);
[stateTraj3,~] = stochtraj_jump(Sys,Par,Opt);
Opt.nCPU = 0;
reseed(42);
[stateTraj4,~] = stochtraj_jump(Sys,Par,Opt);
ok(2) = isequal(stateTraj3,stateTraj4);

ok = all(ok);

if opt.Display
  t = (0:Par.nSteps-1)*Par.dt;
  plot(t,stateTraj1(:,1),t,stateTraj2(:,1),'--');
  legend('serial','nCPU = 4');
  xlabel('time (s)');
  ylabel('state');
end

end

function reseed(k)
% Seed the random number generator without switching MATLAB to its legacy
% generator (which would break rng() calls in subsequently run tests)
if exist('OCTAVE_VERSION','builtin')>0
  rand('seed',k);
else
  rng(k);
end
end
