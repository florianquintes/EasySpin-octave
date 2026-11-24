function gen_evolve
% Reference cases for evolve (density matrix evolution).
% Inputs are built from sop and ham, so these cases also cover those.

Sz = sop(1/2,'z');
Sy = sop(1/2,'y');
Sx = sop(1/2,'x');

% 1: free precession with detuning
Ham0 = 2*Sz;
runandstore('evolve','free_precession',{Sx,Sy,Ham0,300,0.005},1);

% 2: two-pulse echo transient
Ham0 = 1.5*Sz;
Pulse = expm(-1i*(pi/2)*Sx);
TauEvol = expm(-2i*pi*0.4*Ham0);
U = Pulse^2*TauEvol*Pulse;
runandstore('evolve','twopecho',{U*Sz*U',Sy,Ham0,300,0.005},1);

% 3: Rabi oscillation under resonant irradiation
HamRabi = 10*Sx;
runandstore('evolve','rabi',{-Sz,Sy,HamRabi,300,0.005},1);

% 4: free precession of an electron coupled to a 14N nucleus
Sys = struct('S',1/2,'g',2.005,'Nucs','14N','A',[10 10 40]);
Ham = ham(Sys,[0 0 340]);
Sig = sop(Sys,'x1');
Det = sop(Sys,'y1');
runandstore('evolve','multispin_fid',{Sig,Det,Ham,300,0.005},1);

% 5: evolution with an incrementation scheme and mixing propagators
Ham0 = 1.5*Sz;
Mix = {expm(-1i*pi*Sx)};
runandstore('evolve','incscheme_echo',{Sz,Sy,Ham0,200,0.005,[1 -1],Mix},1);

end
