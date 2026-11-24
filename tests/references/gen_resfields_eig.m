function gen_resfields_eig
% Reference cases for resfields_eig (resonance fields, eigenvector method).

% 1: axial g and 14N
Sys = struct('S',1/2,'g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[320 360]);
runandstore('resfields_eig','axial_14N',{Sys,Exp},2);

% 2: rhombic g
Sys = struct('S',1/2,'g',[2.009 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[318 362]);
runandstore('resfields_eig','rhombic',{Sys,Exp},2);

% 3: high spin with zero-field splitting
Sys = struct('S',5/2,'g',2.00,'D',300,'E',50);
Exp = struct('mwFreq',9.5);
runandstore('resfields_eig','high_spin',{Sys,Exp},2);

end
