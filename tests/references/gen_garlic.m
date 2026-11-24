function gen_garlic
% Reference cases for garlic (cw single-crystal spectra).

% 1: single orientation along z
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000);
runandstore('garlic','single_orientation',{Sys,Exp},2);

% 2: three orientations
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000,...
  'SampleFrame',[0 0 0; pi/2 0 0; pi/2 pi/2 0]);
runandstore('garlic','three_orientations',{Sys,Exp},2);

% 3: Gaussian and Lorentzian broadening (mT)
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90],...
  'lw',[0.2 0.1]);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000);
runandstore('garlic','broadening',{Sys,Exp},2);

% 4: fast-motion linewidths
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90],...
  'logtcorr',-9);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000);
runandstore('garlic','fastmotion',{Sys,Exp},2);

% 5: finite temperature polarization
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000,...
  'Temperature',100);
runandstore('garlic','temperature',{Sys,Exp},2);

end
