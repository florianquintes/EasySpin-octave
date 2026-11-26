function ok = test(opt)

% Parallel propagation over orientations (Opt.nCPU) in saffron must give
% the same time-domain data as serial propagation.

Sys = struct('S',1/2,'Nucs','1H','A',[2 2 8]);
Exp.Field = 340;
Exp.Sequence = '2pESEEM';
Exp.tau = 0.150;
Exp.dt = 0.010;
Exp.nPoints = 101;

Opt.GridSize = 19;
Opt.Verbosity = 0;

[t1,data1] = saffron(Sys,Exp,Opt);

Opt.nCPU = 2;
[t2,data2] = saffron(Sys,Exp,Opt);
ok(1) = isequal(t1,t2) && max(abs(data1(:)-data2(:)))<1e-10;

Opt.nCPU = 0;
[t3,data3] = saffron(Sys,Exp,Opt);
ok(2) = isequal(t1,t3) && max(abs(data1(:)-data3(:)))<1e-10;

% Relaxation during propagation
Sys.T1 = 2e-6;
Sys.T2 = 0.4e-6;
Opt.nCPU = 1;
[~,data4] = saffron(Sys,Exp,Opt);
Opt.nCPU = 2;
[~,data5] = saffron(Sys,Exp,Opt);
ok(3) = max(abs(data4(:)-data5(:)))<1e-10;

% Parallel simulation of two components
clear Sys.T1 Sys.T2
Sys1 = Sys;
Sys1.A = [2 2 8];
Sys1.weight = 0.6;
Sys2 = Sys;
Sys2.A = 2*larmorfrq('14N',340);
Sys2.Q = 0.4;
Sys2.weight = 0.4;
Opt.nCPU = 1;
[t6,data6] = saffron({Sys1,Sys2},Exp,Opt);
Opt.nCPU = 2;
[t7,data7] = saffron({Sys1,Sys2},Exp,Opt);
ok(4) = isequal(t6,t7) && max(abs(data6(:)-data7(:)))<1e-10;

ok = all(ok);

if opt.Display
  plot(t1,data1,t2,data2,'--');
  legend('serial','nCPU = 2');
end

end
