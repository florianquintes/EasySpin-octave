function gen_pepper
% Reference cases for pepper (cw powder spectra).

% 1: isotropic g and one 14N with isotropic hfs
Sys = struct('g',2.0055,'Nucs','14N','A',45);
Exp = struct('mwFreq',9.5,'Range',[325 355],'nPoints',1000);
runandstore('pepper','iso_gA',{Sys,Exp},2);

% 2: rhombic g, one 14N and two 1H
Sys = struct('g',[2.009 2.006 2.002],'Nucs','14N,1H','A',[10 10 90; 2 2 10]);
Exp = struct('mwFreq',9.5,'Range',[318 358],'nPoints',1500);
runandstore('pepper','rhombic_2nuclei',{Sys,Exp},2);

% 3: g strain and peak-to-peak linewidths
Sys = struct('g',[2.006 2.005 2.002],'Nucs','14N','A',[10 10 90],...
  'lwpp',[0.3 0.2]);
Sys.StrainPars = {'g(1,1)','g(1,2)','g(1,3)'};
Sys.StrainFWHM = [0.004 0.004 0.004];
Exp = struct('mwFreq',9.5,'Range',[322 352],'nPoints',1000);
runandstore('pepper','strain',{Sys,Exp},2);

% 4: first-harmonic detection with field modulation
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[322 352],'nPoints',1000,...
  'Harmonic',1,'ModAmp',0.2);
runandstore('pepper','modulation',{Sys,Exp},2);

% 5: parallel-mode excitation
Sys = struct('S',5/2,'g',2.00,'D',300,'E',50);
Exp = struct('mwFreq',9.5,'Range',[50 400],'nPoints',1000,'mwMode','parallel');
runandstore('pepper','parallel_mode',{Sys,Exp},2);

% 6: two components with relative weights
Sys1 = struct('g',[2.005 2.004 2.002],'Nucs','14N','A',[30 30 380],'weight',0.65);
Sys2 = struct('g',[2.009 2.006 2.002],'Nucs','14N','A',[10 10 100],'weight',0.35);
Exp = struct('mwFreq',9.5,'Range',[315 360],'nPoints',1500);
runandstore('pepper','multicomponent',{{Sys1,Sys2},Exp},2);

% 7: frequency sweep at fixed field
Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('Field',340,'mwRange',[9.3 9.7],'nPoints',800);
runandstore('pepper','frequency_sweep',{Sys,Exp},2);

% 8: finite temperature polarization
Sys = struct('g',[2.009 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[322 352],'nPoints',1000,'Temperature',80);
runandstore('pepper','temperature',{Sys,Exp},2);

end
