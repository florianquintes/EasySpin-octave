function gen_saffron
% Reference cases for saffron (pulse EPR spectra).

% 1: two-pulse ESEEM, 14N in cancellation regime
Sys = struct('S',1/2,'Nucs','14N','A',2*larmorfrq('14N',325.07),...
  'Q',0.4);
Exp = struct('Field',325.07,'Sequence','2pESEEM','tau',0.150,...
  'dt',0.010,'nPoints',301);
Opt = struct('GridSize',61);
runandstore('saffron','2pESEEM_14N',{Sys,Exp,Opt},2);

% 2: two-pulse ESEEM, weakly coupled 1H
Sys = struct('S',1/2,'Nucs','1H','A',[2 2 8]);
Exp = struct('Field',340,'Sequence','2pESEEM','tau',0.150,...
  'dt',0.010,'nPoints',301);
Opt = struct('GridSize',61);
runandstore('saffron','2pESEEM_1H',{Sys,Exp,Opt},2);

% 3: three-pulse ESEEM
Sys = struct('S',1/2,'Nucs','1H','A',[2 2 8]);
Exp = struct('Field',340,'Sequence','3pESEEM','tau',0.150,...
  'dt',0.020,'nPoints',251);
Opt = struct('GridSize',31);
runandstore('saffron','3pESEEM',{Sys,Exp,Opt},2);

% 4: four-pulse ESEEM
Sys = struct('S',1/2,'Nucs','1H','A',[2 2 8]);
Exp = struct('Field',340,'Sequence','4pESEEM','tau',0.100,...
  'dt',0.010,'nPoints',201);
Opt = struct('GridSize',31);
runandstore('saffron','4pESEEM',{Sys,Exp,Opt},2);

% 5: HYSCORE
Sys = struct('S',1/2,'Nucs','14N','A',[5 5 40],'Q',0.8);
Exp = struct('Field',330,'Sequence','HYSCORE','tau',0.080,...
  'dt',0.120,'nPoints',48);
Opt = struct('GridSize',31);
runandstore('saffron','HYSCORE',{Sys,Exp,Opt},2);

% 6: Mims ENDOR
Sys = struct('S',1/2,'Nucs','1H','A',[1 1 5],'lwEndor',0.1);
Exp = struct('Field',325,'Sequence','MimsENDOR','tau',0.100,...
  'Range',larmorfrq('1H',325)+[-10 10],'nPoints',201);
Opt = struct('GridSize',31);
runandstore('saffron','MimsENDOR',{Sys,Exp,Opt},2);

% 7: custom two-pulse echo with shaped pulses
Sys = struct('S',1/2,'g',[2.009 2.006 2.002],'Nucs','14N',...
  'A',[11 11 95],'lwpp',5);
p90.Type = 'quartersin/linear';
p90.tp = 0.200;
p90.Flip = pi/2;
p90.Frequency = [-120 120];
p90.trise = 0.030;
p180 = p90;
p180.tp = 0.100;
p180.Flip = pi;
tau = 0.200;
Exp = struct('Field',324.9,'mwFreq',9.1,...
  'Sequence',{{p90 tau p180 tau+p180.tp}},...
  'DetWindow',[-0.15 0.15],'DetPhase',pi);
Opt = struct('GridSize',21);
runandstore('saffron','custom_2p_echo',{Sys,Exp,Opt},2);

end
