function ok = test(opt)

% Parallel simulation of multiple components and isotopologues
% (Opt.nCPU) must give the same spectra as serial simulation.

Sys1 = struct('g',2.005,'Nucs','14N','A',45,'weight',0.65);
Sys2 = struct('g',2.008,'Nucs','14N','A',30,'weight',0.35);
Exp.mwFreq = 9.5;
Exp.Range = [320 350];
Exp.nPoints = 800;

Opt.Verbosity = 0;

% Two components, serial vs parallel
[x1,y1] = pepper({Sys1,Sys2},Exp,Opt);
Opt.nCPU = 2;
[x2,y2] = pepper({Sys1,Sys2},Exp,Opt);
ok(1) = isequal(x1,x2) && max(abs(y1(:)-y2(:)))<1e-8;

% All available cores (nCPU = 0)
Opt.nCPU = 0;
[x3,y3] = pepper({Sys1,Sys2},Exp,Opt);
ok(2) = isequal(x1,x3) && max(abs(y1(:)-y3(:)))<1e-8;

% Single component with several isotopologues (natural-abundance 13C)
SysC = struct('g',2.005,'Nucs','13C','A',120);
ExpC = Exp;
ExpC.Range = [330 350];
[x4,y4] = pepper(SysC,ExpC,Opt);
Opt.nCPU = 1;
[x5,y5] = pepper(SysC,ExpC,Opt);
ok(3) = isequal(x4,x5) && max(abs(y4(:)-y5(:)))<1e-8;

% Separate component spectra must match as well
Opt.nCPU = 1;
Opt.separate = 'components';
[~,y6] = pepper({Sys1,Sys2},Exp,Opt);
Opt.nCPU = 2;
[~,y7] = pepper({Sys1,Sys2},Exp,Opt);
ok(4) = max(abs(y6(:)-y7(:)))<1e-8;

% Invalid nCPU values must be rejected
Opt.nCPU = -1;
try
  pepper(Sys1,Exp,Opt);
  ok(5) = false;
catch
  ok(5) = true;
end

ok = all(ok);

if opt.Display
  plot(x1,y1,x2,y2,'--');
  legend('serial','nCPU = 2');
end

end
