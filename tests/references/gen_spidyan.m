function gen_spidyan
% Reference cases for spidyan (spin dynamics of pulse experiments).

% 1: Rabi oscillation of a single spin
Sys = struct('ZeemanFreq',9.500);
Pulse.Type = 'rectangular';
Pulse.tp = 0.001;
Pulse.Amplitude = 30;
Exp.Sequence = {Pulse};
Exp.mwFreq = 9.5;
Exp.DetWindow = 0;
Exp.DetOperator = {'z1'};
Exp.nPoints = 99;
Exp.Dim1 = {'p1.tp' 0.001};
runandstore('spidyan','rabi',{Sys,Exp},2);

% 2: spin echo with rectangular pulses
Sys = struct('S',1/2,'g',2.005,'Nucs','14N','A',[10 10 40]);
p90 = struct('Type','rectangular','tp',0.020,'Amplitude',50,'Flip',pi/2);
p180 = struct('Type','rectangular','tp',0.020,'Amplitude',50,'Flip',pi);
Exp = struct('Field',340,'mwFreq',9.5,...
  'Sequence',{{p90 0.300 p180 0.300}},...
  'DetWindow',[0 1.0],'dt',0.005);
runandstore('spidyan','spinecho',{Sys,Exp},2);

% 3: spin echo with relaxation
Sys = struct('S',1/2,'g',2.005,'Nucs','14N','A',[10 10 40],...
  'T1',2,'T2',0.5);
Exp = struct('Field',340,'mwFreq',9.5,...
  'Sequence',{{p90 0.300 p180 0.300}},...
  'DetWindow',[0 1.0],'dt',0.005);
Opt = struct('Relaxation',true);
runandstore('spidyan','spinecho_relaxation',{Sys,Exp,Opt},2);

% 4: population after an inversion pulse
Sys = struct('ZeemanFreq',9.500);
Pulse = struct('Type','rectangular','tp',0.001,'Amplitude',30,'Flip',pi);
Exp = struct('Sequence',{{Pulse}},'mwFreq',9.5,'DetWindow',0,...
  'DetOperator',{{'z1'}},'nPoints',41,'Dim1',{{'p1.tp' 0.001}});
runandstore('spidyan','inversion',{Sys,Exp},2);

% 5: population transfer by a second pulse with incremented flip angle
Sys = struct('ZeemanFreq',9.500);
Pulse1 = struct('Type','rectangular','tp',0.001,'Amplitude',30,'Flip',pi/2);
Pulse2 = Pulse1;
Exp = struct('Sequence',{{Pulse1 0.001 Pulse2}},'mwFreq',9.5,'DetWindow',0,...
  'DetOperator',{{'z1'}},'nPoints',41,'Dim1',{{'p2.tp' 0.001}});
runandstore('spidyan','population_transfer',{Sys,Exp},2);

end
