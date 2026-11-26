function ok = test(opt)

% Parallel trial evaluation in the Monte Carlo fitting algorithm
% (FitOpt.nCPU) must give the same results as serial evaluation, given
% the same random number seed.

fcn = @(x) sum((x-[1;2;3]).^2);
lb = [-5;-5;-5];
ub = [5;5;5];

FitOpt.nTrials = 500;
FitOpt.Verbosity = 0;

reseed(11);
[x1,info1] = esfit_montecarlo(fcn,lb,ub,FitOpt);

FitOpt.nCPU = 4;
reseed(11);
[x2,info2] = esfit_montecarlo(fcn,lb,ub,FitOpt);
ok(1) = isequal(x1,x2) && info1.minF==info2.minF && info1.nTrials==info2.nTrials;

% All available cores
FitOpt.nCPU = 0;
reseed(11);
[x3,info3] = esfit_montecarlo(fcn,lb,ub,FitOpt);
ok(2) = isequal(x1,x3);

% Grid search with parallel point evaluation
FitOpt = struct('GridSize',9,'randGrid',false,'Verbosity',0);
reseed(5);
[x4,info4] = esfit_grid(fcn,lb,ub,FitOpt);
FitOpt.nCPU = 4;
reseed(5);
[x5,info5] = esfit_grid(fcn,lb,ub,FitOpt);
ok(3) = isequal(x4,x5) && info4.minF==info5.minF;

ok = all(ok);

if opt.Display
  disp(x1);
  disp(x2);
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
