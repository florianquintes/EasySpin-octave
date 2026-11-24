function gen_resfreqs_matrix
% Reference cases for resfreqs_matrix (resonance frequencies).

% 1: axial g and 14N at fixed field
Sys = struct('S',1/2,'g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('Field',340,'Range',[9 10]);
runandstore('resfreqs_matrix','axial_14N',{Sys,Exp},2);

% 2: high spin with zero-field splitting
Sys = struct('S',5/2,'g',2.00,'D',300,'E',50);
Exp = struct('Field',340,'Range',[8 11]);
runandstore('resfreqs_matrix','high_spin',{Sys,Exp},2);

% 3: finite temperature polarization
Sys = struct('S',1/2,'g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('Field',340,'Range',[9 10],'Temperature',100);
runandstore('resfreqs_matrix','temperature',{Sys,Exp},2);

end
