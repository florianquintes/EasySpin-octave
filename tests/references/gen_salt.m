function gen_salt
% Reference cases for salt (fast-motion ENDOR spectra).

% 1: 14N ENDOR
Sys = struct('S',1/2,'g',2.005,'Nucs','14N','A',[0.2 0.2 0.8]);
Exp = struct('mwFreq',9.5,'Field',340,...
  'Range',larmorfrq('14N',340)+[-0.6 0.6],'nPoints',800);
runandstore('salt','14N',{Sys,Exp},2);

% 2: 1H ENDOR
Sys = struct('S',1/2,'g',2.005,'Nucs','1H','A',[1 1 5]);
Exp = struct('mwFreq',9.5,'Field',340,...
  'Range',larmorfrq('1H',340)+[-1.5 1.5],'nPoints',800);
runandstore('salt','1H',{Sys,Exp},2);

% 3: two nuclei in one spectrum (1H and 19F)
Sys = struct('S',1/2,'g',2.005,'Nucs','1H,19F','A',[1 1 5; 2 2 8]);
Exp = struct('mwFreq',9.5,'Field',340,...
  'Range',[12.5 15.5],'nPoints',1000);
runandstore('salt','two_nuclei',{Sys,Exp},2);

% 4: Gaussian and Lorentzian ENDOR broadening
Sys = struct('S',1/2,'g',2.005,'Nucs','1H','A',[1 1 5],...
  'lwEndor',[0.1 0.05]);
Exp = struct('mwFreq',9.5,'Field',340,...
  'Range',larmorfrq('1H',340)+[-4 4],'nPoints',800);
runandstore('salt','broadening',{Sys,Exp},2);

% 5: finite temperature polarization
Sys = struct('S',1/2,'g',2.005,'Nucs','14N','A',[0.2 0.2 0.8]);
Exp = struct('mwFreq',9.5,'Field',340,...
  'Range',larmorfrq('14N',340)+[-0.6 0.6],'nPoints',800,'Temperature',50);
runandstore('salt','temperature',{Sys,Exp},2);

end
