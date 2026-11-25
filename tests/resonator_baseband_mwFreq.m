function ok = test()

% Check for agreement using resonator() with pulses at baseband or with 
% pulses already at the microwave frequency
%--------------------------------------------------------------------------

% Gaussian pulse at resonant frequency
%--------------------------------------------------------------------------
% Transfer function
ResonatorFrequency = 9.50; % GHz
ResonatorQL = 500;

% Pulse at baseband
%--------------------------------------------------------------------------
Par.tp = 0.100; % µs
Par.Flip = pi;
Par.Type = 'gaussian';
Par.tFWHM = 0.050; % µs
Par.Frequency = 0;
[tpulse,IQ] = pulse(Par);

mwFreq = 9.50;

% Simulate effect of resonator
[tsim,IQsim] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Resonator compensation
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate');

% Pulse at the microwave frequency
%--------------------------------------------------------------------------
Par.Frequency = Par.Frequency+mwFreq*1e3;
[tpulsemw,IQmw] = pulse(Par);

% Simulate effect of resonator
[tsimmw,IQsimmw] = resonator(tpulsemw,real(IQmw),0,ResonatorFrequency,ResonatorQL,'simulate');

% Resonator compensation
[tcompmw,IQcompmw] = resonator(tpulsemw,real(IQmw),0,ResonatorFrequency,ResonatorQL,'compensate');

% Downconvert data at mwFreq
[tsimmw_,IQsimmw_] = rfmixer(tsimmw,IQsimmw,mwFreq,'IQdemod');

% Reposition and phase
splineinterp = @(dt) interp1(tsimmw_+dt,IQsimmw_,tsim,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x(1))*exp(-1i*x(2))-IQsim).^2)/numel(IQsim));
x0 = [0 mean(angle(IQsimmw_))];
x = bestfit(fitfunc,x0);
IQsimmw_interp = splineinterp(x(1))*exp(-1i*x(2));

ok(1) = areequal(IQsim,IQsimmw_interp,0.05*max(IQsim),'abs');

% Downconvert data at mwFreq
[tcompmw_,IQcompmw_] = rfmixer(tcompmw,IQcompmw,mwFreq,'IQdemod');

% Reposition and phase
splineinterp = @(dt) interp1(tcompmw_+dt,IQcompmw_,tcomp,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x(1))*exp(-1i*x(2))-IQcomp).^2)/numel(IQcomp));
x0 = [-0.0005 mean(angle(IQcompmw_))];
x = bestfit(fitfunc,x0);
IQcompmw_interp = splineinterp(x(1))*exp(-1i*x(2));

ok(2) = areequal(IQcomp,IQcompmw_interp,0.1,'rel');

% Sech/tanh at resonant frequency
%--------------------------------------------------------------------------
% Transfer function
ResonatorFrequency = 9.50; % GHz
ResonatorQL = 500;

% Pulse at baseband
%--------------------------------------------------------------------------
Par.tp = 0.100; % µs
Par.Type = 'sech/tanh';
Par.beta = 10;
Par.Frequency = [-50 50];
[tpulse,IQ] = pulse(Par);

mwFreq = 9.50;

% Simulate effect of resonator
[tsim,IQsim] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Resonator compensation
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate');

% Pulse at the microwave frequency
%--------------------------------------------------------------------------
Par.Frequency = Par.Frequency+mwFreq*1e3;
[tpulsemw,IQmw] = pulse(Par);

% Simulate effect of resonator
[tsimmw,IQsimmw] = resonator(tpulsemw,real(IQmw),0,ResonatorFrequency,ResonatorQL,'simulate');

% Resonator compensation
[tcompmw,IQcompmw] = resonator(tpulsemw,real(IQmw),0,ResonatorFrequency,ResonatorQL,'compensate');

% Downconvert data at mwFreq
[tsimmw_,IQsimmw_] = rfmixer(tsimmw,IQsimmw,mwFreq,'IQdemod');

% Reposition and phase
splineinterp = @(dt) interp1(tsimmw_+dt,IQsimmw_,tsim,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x(1))*exp(-1i*x(2))-IQsim).^2)/numel(IQsim));
x0 = [0 0.1];
x = bestfit(fitfunc,x0);
IQsimmw_interp = splineinterp(x(1))*exp(-1i*x(2));

ok(3) = areequal(IQsim,IQsimmw_interp,0.05*max(IQsim),'abs');

% Downconvert data at mwFreq
[tcompmw_,IQcompmw_] = rfmixer(tcompmw,IQcompmw,mwFreq,'IQdemod');

% Reposition and phase
splineinterp = @(dt) interp1(tcompmw_+dt,IQcompmw_,tcomp,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x(1))*exp(-1i*x(2))-IQcomp).^2)/numel(IQcomp));
x0 = [0 -0.96];
x = bestfit(fitfunc,x0);
IQcompmw_interp = splineinterp(x(1))*exp(-1i*x(2));

ok(4) = areequal(IQcomp,IQcompmw_interp,0.1*max(IQcomp),'abs');

% Quartersin off-resonance
%--------------------------------------------------------------------------
% Transfer function
ResonatorFrequency = 9.45; % GHz
ResonatorQL = 500;

% Pulse at baseband
%--------------------------------------------------------------------------
Par.tp = 0.100; % µs
Par.Type = 'quartersin';
Par.trise = 0.010;
Par.Frequency = 0;
[tpulse,IQ] = pulse(Par);

mwFreq = 9.50;

% Simulate effect of resonator
[tsim,IQsim] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'simulate');

% Resonator compensation
[tcomp,IQcomp] = resonator(tpulse,IQ,mwFreq,ResonatorFrequency,ResonatorQL,'compensate');

% Pulse at the microwave frequency
%--------------------------------------------------------------------------
Par.Frequency = Par.Frequency+mwFreq*1e3;
[tpulsemw,IQmw] = pulse(Par);

% Simulate effect of resonator
[tsimmw,IQsimmw] = resonator(tpulsemw,real(IQmw),0,ResonatorFrequency,ResonatorQL,'simulate');

% Resonator compensation
[tcompmw,IQcompmw] = resonator(tpulsemw,real(IQmw),0,ResonatorFrequency,ResonatorQL,'compensate');

% Downconvert data at mwFreq
[tsimmw_,IQsimmw_] = rfmixer(tsimmw,IQsimmw,mwFreq,'IQdemod');

% Reposition and phase
splineinterp = @(dt) interp1(tsimmw_+dt,IQsimmw_,tsim,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x(1))*exp(-1i*x(2))-IQsim).^2)/numel(IQsim));
x0 = [0.005 0];
x = bestfit(fitfunc,x0);
IQsimmw_interp = splineinterp(x(1))*exp(-1i*x(2));

ok(5) = areequal(IQsim,IQsimmw_interp,0.05*max(abs(IQsim)),'abs');

% Downconvert data at mwFreq
[tcompmw_,IQcompmw_] = rfmixer(tcompmw,IQcompmw,mwFreq,'IQdemod');

% Reposition and phase
splineinterp = @(dt) interp1(tcompmw_+dt,IQcompmw_,tcomp,'spline',0);
fitfunc = @(x) sqrt(sum(abs(splineinterp(x(1))*exp(-1i*x(2))-IQcomp).^2)/numel(IQcomp));
x0 = [0 0];
x = bestfit(fitfunc,x0);
IQcompmw_interp = splineinterp(x(1))*exp(-1i*x(2));

ok(6) = areequal(IQcomp,IQcompmw_interp,0.1*max(abs(IQcomp)),'abs');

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
