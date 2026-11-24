function gen_endorfrq
% Reference cases for endorfrq (ENDOR frequencies).

% 1: 14N ENDOR
Sys = struct('S',1/2,'g',[2.005 2.005 2.002],'Nucs','14N','A',[15 15 90]);
Exp = struct('mwFreq',9.5,'Field',340);
runandstore('endorfrq','14N',{Sys,Exp},3);

% 2: 1H ENDOR
Sys = struct('S',1/2,'g',2.005,'Nucs','1H','A',[1 1 5]);
Exp = struct('mwFreq',9.5,'Field',340);
runandstore('endorfrq','1H',{Sys,Exp},3);

% 3: two nuclei
Sys = struct('S',1/2,'g',[2.005 2.005 2.002],'Nucs','14N,1H',...
  'A',[15 15 90; 1 1 5]);
Exp = struct('mwFreq',9.5,'Field',340);
runandstore('endorfrq','two_nuclei',{Sys,Exp},3);

% 4: two orientations
Sys = struct('S',1/2,'g',[2.005 2.005 2.002],'Nucs','14N','A',[15 15 90]);
Exp = struct('mwFreq',9.5,'Field',340,'SampleFrame',[0 0 0; pi/2 0 0]);
runandstore('endorfrq','two_orientations',{Sys,Exp},3);

end
