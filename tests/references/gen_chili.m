function gen_chili
% Reference cases for chili (slow-motion cw spectra).

Sys0 = struct('g',[2.0093 2.0061 2.0027],'Nucs','14N','A',[14 14 91]);

% 1: slow tumbling, logtcorr = -7
Sys = Sys0;
Sys.logtcorr = -7;
Exp = struct('mwFreq',9.5,'Range',[320 350],'nPoints',800);
runandstore('chili','tcorr_1e-7',{Sys,Exp},2);

% 2: faster tumbling, logtcorr = -8
Sys = Sys0;
Sys.logtcorr = -8;
Exp = struct('mwFreq',9.5,'Range',[320 350],'nPoints',800);
runandstore('chili','tcorr_1e-8',{Sys,Exp},2);

% 3: Heisenberg spin exchange
Sys = Sys0;
Sys.logtcorr = -8.5;
Sys.Exchange = 20;
Exp = struct('mwFreq',9.5,'Range',[325 345],'nPoints',800);
runandstore('chili','exchange',{Sys,Exp},2);

% 4: residual linewidths on top of slow motion
Sys = Sys0;
Sys.logtcorr = -8;
Sys.lwpp = [1 2];
Exp = struct('mwFreq',9.5,'Range',[320 350],'nPoints',800);
runandstore('chili','residual_lw',{Sys,Exp},2);

% 5: finite temperature
Sys = Sys0;
Sys.logtcorr = -8;
Exp = struct('mwFreq',9.5,'Range',[320 350],'nPoints',800,'Temperature',150);
runandstore('chili','temperature',{Sys,Exp},2);

end
