function ok = test()

% Self-consistency check for resonator() 'simulate' and 'compensate' options
%--------------------------------------------------------------------------

% Rectangular pulse at resonant frequency
%--------------------------------------------------------------------------
Par.tp = 0.200; % µs
Par.Flip = pi;
Par.Type = 'rectangular';
[tpulse,IQ] = pulse(Par);

% Transfer function
mwFreq = 9.50; % GHz
ResonatorFrequency = 9.50; % GHz
ResonatorQL = 500;

% Resonator compensation
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate');

% Simulate effect of resonator on compensated pulse shape
[ttest,IQtest] = resonator(tcomp,IQcomp,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Reposition
splineinterp = @(x) interp1(ttest+x,IQtest,tpulse,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x)-IQ).^2)/numel(IQ));
x0 = 0;
x = bestfit(fitfunc,x0);
IQtest = interp1(ttest+x,IQtest,tpulse,'spline',0);

ok(1) = areequal(IQtest(2:end-1),IQ(2:end-1),0.01*max(IQ),'abs');


% Rectangular pulse shifted from resonator center
%--------------------------------------------------------------------------
clear Par Opt
Par.tp = 0.200; % µs
Par.Flip = pi;
Par.Type = 'rectangular';
[tpulse,IQ] = pulse(Par);

% Transfer function
mwFreq = 15.00; % GHz
ResonatorFrequency = 15.50; % GHz
ResonatorQL = 500;

% Resonator compensation
Opt.TimeStep = 0.00025;
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate',Opt);

% Simulate effect of resonator on compensated pulse shape
[ttest,IQtest] = resonator(tcomp,IQcomp,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Reposition
splineinterp = @(x) interp1(ttest+x,IQtest,tpulse,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x)-IQ).^2)/numel(IQ));
x0 = 0;
x = bestfit(fitfunc,x0);
IQtest = interp1(ttest+x,IQtest,tpulse,'spline',0);

ok(2) = areequal(IQtest(2:end-1),IQ(2:end-1),0.01*max(IQ),'abs');


% Gaussian pulse off resonance
%--------------------------------------------------------------------------
clear Par
Par.tp = 0.200; % µs
Par.Flip = pi;
Par.Type = 'gaussian';
Par.tFWHM = 0.050; % µs
[tpulse,IQ] = pulse(Par);

% Transfer function
mwFreq = 33.750; % GHz
ResonatorFrequency = 33.800; % GHz
ResonatorQL = 800;

% Resonator compensation
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate');

% Simulate effect of resonator on compensated pulse shape
[ttest,IQtest] = resonator(tcomp,IQcomp,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Reposition
splineinterp = @(x) interp1(ttest+x,IQtest,tpulse,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x)-IQ).^2)/numel(IQ));
x0 = 0;
x = bestfit(fitfunc,x0);
IQtest = interp1(ttest+x,IQtest,tpulse,'spline',0);

ok(3) = areequal(IQtest,IQ,0.01*max(IQ),'abs');

% Sech/tanh pulse shifted from resonator frequency
%--------------------------------------------------------------------------
clear Par

Par.tp = 0.200; % µs
Par.Flip = pi;
Par.Type = 'sech/tanh';
Par.beta = 10;
Par.Frequency = [-50 50]; % MHz
[tpulse,IQ] = pulse(Par);

% Transfer function
mwFreq = 9.45; % GHz
ResonatorFrequency = 9.50; % GHz
ResonatorQL = 500;

% Resonator compensation
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate');

% Simulate effect of resonator on compensated pulse shape
[ttest,IQtest] = resonator(tcomp,IQcomp,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Reposition
splineinterp = @(x) interp1(ttest+x,IQtest,tpulse,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x)-IQ).^2)/numel(IQ));
x0 = 0;
x = bestfit(fitfunc,x0);
IQtest = interp1(ttest+x,IQtest,tpulse,'spline',0);

ok(4) = areequal(IQtest,IQ,0.01*max(IQ),'abs');

end


function [x,r] = bestfit(fitfunc,x0)
% fminsearch can get stuck in local minima of the residual ripples; try a
% few starting points and keep the best fit.
% fminsearch can get stuck in local minima of the residual ripples. Do a
% coarse scan of the first parameter around x0 and refine the best scan
% point with fminsearch; also refine from x0 directly and keep the better
% of the two results.
opt = optimset('MaxFunEvals',20000,'MaxIter',20000,'TolX',1e-12,'TolFun',1e-12);
scale = max(abs(x0(1)),1e-4);
grid = x0(1) + linspace(-50,50,201)*scale;
vals = zeros(size(grid));
for k = 1:numel(grid)
  xk = x0;
  xk(1) = grid(k);
  vals(k) = abs(fitfunc(xk));
end
[~,kmin] = min(vals);
xstart = x0;
xstart(1) = grid(kmin);
x1 = fminsearch(fitfunc,xstart,opt);
x2 = fminsearch(fitfunc,x0,opt);
r1 = abs(fitfunc(x1));
r2 = abs(fitfunc(x2));
if r1<r2, x = x1; r = r1; else, x = x2; r = r2; end
end
