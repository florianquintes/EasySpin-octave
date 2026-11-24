function gen_resfields
% Reference cases for resfields (resonance fields, matrix method).

% 1: axial g and 14N, over a powder-like range
Sys = struct('S',1/2,'g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[320 360]);
runandstore('resfields','axial_14N',{Sys,Exp},2);

% 2: all lines of a single orientation
Sys = struct('S',1/2,'g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[310 370]);
runandstore('resfields','single_orientation',{Sys,Exp},2);

% 3: high spin with zero-field splitting
Sys = struct('S',5/2,'g',2.00,'D',300,'E',50);
Exp = struct('mwFreq',9.5,'Range',[0 700]);
runandstore('resfields','high_spin',{Sys,Exp},2);

% 4: finite temperature polarization
Sys = struct('S',1/2,'g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[320 360],'Temperature',100);
runandstore('resfields','temperature',{Sys,Exp},2);

end
