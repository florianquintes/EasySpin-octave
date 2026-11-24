function gen_curry
% Reference cases for curry (magnetometry).

% 1: Curie-law behavior of an S = 5/2 spin
Sys = struct('S',5/2,'g',2.003);
Exp = struct('Field',linspace(0,1000,21),'Temperature',linspace(2,300,15));
runandstore('curry','curie',{Sys,Exp},2);

% 2: zero-field susceptibility with zero-field splitting
Sys = struct('S',1,'g',2.0,'D',500);
Exp = struct('Field',0,'Temperature',linspace(2,100,10));
runandstore('curry','zerofield_zfs',{Sys,Exp},2);

% 3: anisotropic g tensor
Sys = struct('S',1/2,'g',[2.1 2.05 2.0]);
Exp = struct('Field',linspace(0,1500,16),'Temperature',[4 10 50 300]);
runandstore('curry','anisotropic_g',{Sys,Exp},2);

end
