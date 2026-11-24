function [pfit,resnorm,residual,exitflag,output] = lsqnonlin_(residualfun,p0,lb,ub)
%lsqnonlin_ Octave stand-in for MATLAB's lsqnonlin (Optimization Toolbox).
%
%   [pfit,resnorm,residual,exitflag,output] = lsqnonlin_(fun,p0,lb,ub)
%
%   Minimizes the sum of squares of the vector-valued function
%   residualfun(p) subject to the bounds lb <= p <= ub, using
%   nonlin_residmin from the Octave Forge optim package (Levenberg-
%   Marquardt backend). The interface mirrors the subset of MATLAB's
%   lsqnonlin that esfit uses: the first output is the parameter vector,
%   the last is an output struct with iteration information.
%
%   Called by esfit under Octave only; MATLAB uses its own lsqnonlin.

if exist('nonlin_residmin')~=2
  pkg load optim;
end

p0 = p0(:);
lb = lb(:);
ub = ub(:);
settings = optimset('lbound',lb,'ubound',ub,'MaxIter',400,'TolFun',1e-10,'TolX',1e-10);

[pfit,residual,cvg,outp] = nonlin_residmin(residualfun,p0,settings);
pfit = pfit(:);
residual = residual(:);
resnorm = sum(residual.^2);
exitflag = cvg;
output = struct('iterations',0,'funcCount',0,'message','');
if isfield(outp,'niter'), output.iterations = outp.niter; end
if isfield(outp,'nobjf'), output.funcCount = outp.nobjf; end
output.message = sprintf('Iterations: %d, Function evaluations: %d',output.iterations,output.funcCount);
