% esfit_montecarlo   Monte Carlo algorithm for least-squares fitting
%
%    x = esfit_montecarlo(fcn,lb,ub,FitOpt)
%
%    fcn ...  scalar function to minimize, f(x), where x is an array
%    lb   ... lower bounds for x
%    ub   ... upper bounds for x
%    FitOpt ... options
%       nTrials       number of trials
%       maxTime       maximum time to run, in minutes
%       nCPU          number of CPU cores for parallel trial evaluation
%                     (0 = all available, 1 = serial)
%       Verbosity    1, if progress information should be printed
%       TolFun        error threshold below which fitting stops
%
% If FitOpt.nCPU is larger than 1, trials are evaluated in batches of
% nCPU in parallel workers. Stopping criteria (time limit, user stop,
% error threshold) are then applied per batch instead of per trial, and
% up to nCPU-1 additional trials beyond the stopping point are evaluated.

function [bestx,info] = esfit_montecarlo(fcn,lb,ub,FitOpt)

if nargin==0, help(mfilename); return; end
if nargin<3
  error('At least 3 inputs expected (function, lb, ub).');
end
if nargin==3, FitOpt = struct; end

% Set options
DefOpt = esfit_algdefaults('Monte Carlo');
FitOpt = adddefaults(FitOpt,DefOpt);

lb = lb(:);
ub = ub(:);
if numel(lb)~=numel(ub)
  error('Arrays for lower and upper bound must have the same number of elements.');
end
if any(lb>ub)
  error('Lower bounds must not be greater than upper bounds.');
end
nParams = numel(lb);

[nCPU,FitOpt] = p_ncpu(FitOpt);

% Probe whether fcn can be evaluated in a parallel worker. Residual
% functions that rely on global variables or on non-serializable function
% handles (e.g. EasySpin's internal fitting residuals) cannot be
% transmitted to workers. Fall back to serial evaluation in that case.
if nCPU>1
  try
    parapply(fcn,{lb,lb},nCPU,1);
  catch
    nCPU = 1;
    warning('esfit:montecarloSerial',['Parallel trial evaluation is not ',...
      'possible for this residual function (it likely relies on global ',...
      'variables). Running serially. Use Opt.nCPU inside the model ',...
      'function arguments to parallelize the simulations instead.']);
  end
end

Fmin = Inf;
bestx = zeros(nParams,1);
startTime = tic;
elapsedTime = 0;

stopCode = 0;
iTrial = 0;
Xbatch = zeros(nParams,0);
Fbatch = cell(1,0);
ibatch = 0;
while stopCode==0 && iTrial<FitOpt.nTrials

  % Evaluate the next batch of trials (in parallel, if requested)
  if ibatch==numel(Fbatch)
    nb = min(nCPU,FitOpt.nTrials-iTrial);
    Xbatch = lb + (ub-lb).*rand(nParams,nb);
    items = cell(1,nb);
    for k = 1:nb
      items{k} = {Xbatch(:,k)};
    end
    res = parapply(fcn,items,nCPU,1);
    Fbatch = cell(1,nb);
    for k = 1:nb
      Fbatch{k} = res{k}{1};
    end
    ibatch = 0;
  end
  ibatch = ibatch+1;
  iTrial = iTrial+1;

  X = Xbatch(:,ibatch);
  F = Fbatch{ibatch};

  newbest = F<Fmin;
  if newbest
    Fmin = F;
    bestx = X;
    if FitOpt.Verbosity
      str = sprintf('%d:   error %0.5e  best so far',iTrial,F);
      FitOpt.IterationPrintFunction(str);
    end
  end

  info.bestx = bestx;
  info.minF = Fmin;
  info.nEvals = iTrial;
  info.iter = iTrial;
  info.newbest = newbest;
  if ~isempty(FitOpt.IterFcn)
    UserStop = FitOpt.IterFcn(info);
  else
    UserStop = false;
  end
  if UserStop, stopCode = 2; end

  elapsedTime = toc(startTime)/60;
  if elapsedTime>FitOpt.maxTime, stopCode = 1; end
  if F<FitOpt.TolFun, stopCode = 3; end

end

if FitOpt.Verbosity>0
  switch stopCode
    case 0, msg = 'Terminated: maximum number of trials reached.';
    case 1, msg = sprintf('Terminated: Time limit of %f minutes reached.',FitOpt.maxTime);
    case 2, msg = 'Terminated: Stopped by user.';
    case 3, msg = sprintf('Terminated: Found a parameter set with error less than %g.',FitOpt.TolFun);
  end
  FitOpt.InfoPrintFunction(msg);
end

info.nTrials = iTrial;
info.elapsedTime = elapsedTime;

end
