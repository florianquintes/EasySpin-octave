function gen_blochsteady
% Reference cases for blochsteady (steady-state Bloch equations).

% 1: on resonance, frequency-domain method
Opt = struct('nPoints',256);
runandstore('blochsteady','onresonance',...
  {2.0055,1,0.1,0,0.005,0.1,100,Opt},4);

% 2: off resonance
Opt = struct('nPoints',256);
runandstore('blochsteady','offresonance',...
  {2.0055,1,0.1,0.02,0.005,0.1,100,Opt},4);

% 3: time-domain method
Opt = struct('nPoints',256,'Method','td');
runandstore('blochsteady','timeDomain',...
  {2.0055,1,0.1,0.01,0.005,0.1,100,Opt},4);

end
