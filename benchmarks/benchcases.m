function cases = benchcases(pattern)
% benchcases  Benchmark case registry for EasySpin
%
%   cases = benchcases
%   cases = benchcases(pattern)
%
%   Returns a struct array of benchmark cases, one row per case, with
%   fields:
%     name  unique case name '<function>_<scenario>'
%     func  name of the EasySpin function to benchmark (character array)
%     args  cell array with the input arguments for that call
%
%   pattern is an optional glob pattern. '*' matches any sequence of
%   characters, e.g. benchcases('pepper*') returns all pepper cases.
%
%   Cases are deterministic (no random input except where seeded), and are
%   sized so that a full run over all cases takes a few minutes. They are
%   meant to be run with benchrun and compared across engines (MATLAB vs
%   Octave) or across code versions with benchcompare.
%
%   Functions that are simple constants (hbar, planck, bmagn, ...) or thin
%   wrappers are not included: their runtime is dominated by call overhead
%   and is not meaningful for engine comparison.

if nargin<1, pattern = '*'; end

C = struct('name',{},'func',{},'args',{},'nout',{});


% ======================================================================
% cw EPR spectra
% ======================================================================

Sys = struct('g',2.0055,'Nucs','14N','A',45);
Exp = struct('mwFreq',9.5,'Range',[325 355],'nPoints',1000);
C(end+1) = mk('pepper_iso_gA','pepper',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.009 2.006 2.002],'Nucs','14N,1H','A',[10 10 90; 2 2 10]);
Exp = struct('mwFreq',9.5,'Range',[318 358],'nPoints',1500);
C(end+1) = mk('pepper_rhombic_2nuclei','pepper',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.006 2.005 2.002],'Nucs','14N','A',[10 10 90],'lwpp',[0.3 0.2]);
Sys.StrainPars = {'g(1,1)','g(1,2)','g(1,3)'};
Sys.StrainFWHM = [0.004 0.004 0.004];
Exp = struct('mwFreq',9.5,'Range',[322 352],'nPoints',1000);
C(end+1) = mk('pepper_strain','pepper',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[322 352],'nPoints',1000,'Harmonic',1,'ModAmp',0.2);
C(end+1) = mk('pepper_modulation','pepper',{Sys,Exp}); %#ok<AGROW>

Sys = struct('S',5/2,'g',2.00,'D',300,'E',50);
Exp = struct('mwFreq',9.5,'Range',[50 400],'nPoints',1000,'mwMode','parallel');
C(end+1) = mk('pepper_parallel_mode','pepper',{Sys,Exp}); %#ok<AGROW>

Sys1 = struct('g',[2.005 2.004 2.002],'Nucs','14N','A',[30 30 380],'weight',0.65);
Sys2 = struct('g',[2.009 2.006 2.002],'Nucs','14N','A',[10 10 100],'weight',0.35);
Exp = struct('mwFreq',9.5,'Range',[315 360],'nPoints',1500);
C(end+1) = mk('pepper_multicomponent','pepper',{{Sys1,Sys2},Exp}); %#ok<AGROW>

Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('Field',340,'mwRange',[9.3 9.7],'nPoints',800);
C(end+1) = mk('pepper_frequency_sweep','pepper',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.009 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[322 352],'nPoints',1000,'Temperature',80);
C(end+1) = mk('pepper_temperature','pepper',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000);
C(end+1) = mk('garlic_single_orientation','garlic',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90]);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000,...
  'SampleFrame',[0 0 0; pi/2 0 0; pi/2 pi/2 0]);
C(end+1) = mk('garlic_three_orientations','garlic',{Sys,Exp}); %#ok<AGROW>

Sys = struct('g',[2.008 2.006 2.002],'Nucs','14N','A',[10 10 90],'logtcorr',-9);
Exp = struct('mwFreq',9.5,'Range',[325 350],'nPoints',1000);
C(end+1) = mk('garlic_fastmotion','garlic',{Sys,Exp}); %#ok<AGROW>

Sys0 = struct('g',[2.0093 2.0061 2.0027],'Nucs','14N','A',[14 14 91]);
Sys = Sys0; Sys.logtcorr = -7;
Exp = struct('mwFreq',9.5,'Range',[320 350],'nPoints',800);
C(end+1) = mk('chili_tcorr_1e-7','chili',{Sys,Exp}); %#ok<AGROW>

Sys = Sys0; Sys.logtcorr = -8.5; Sys.Exchange = 20;
Exp = struct('mwFreq',9.5,'Range',[325 345],'nPoints',800);
C(end+1) = mk('chili_exchange','chili',{Sys,Exp}); %#ok<AGROW>

Sys = struct('S',1/2,'g',2.005,'Nucs','1H','A',[1 1 5]);
Exp = struct('mwFreq',9.5,'Field',340,'Range',larmorfrq('1H',340)+[-1.5 1.5],'nPoints',800);
C(end+1) = mk('salt_1H','salt',{Sys,Exp}); %#ok<AGROW>

Sys = struct('S',1/2,'g',2.005,'Nucs','1H,19F','A',[1 1 5; 2 2 8]);
Exp = struct('mwFreq',9.5,'Field',340,'Range',[12.5 15.5],'nPoints',1000);
C(end+1) = mk('salt_two_nuclei','salt',{Sys,Exp}); %#ok<AGROW>

Sys = struct('S',[1/2 1/2],'g',[2 2],'ee',-240e3);
Exp = struct('Temperature',1,'Field',linspace(0,17,200)*1e3);
Opt = struct('Output','muBM');
C(end+1) = mk('curry_magnetization','curry',{Sys,Exp,Opt}); %#ok<AGROW>

% ======================================================================
% pulse EPR
% ======================================================================

Sys = struct('S',1/2,'Nucs','14N','A',2*larmorfrq('14N',325.07),'Q',0.4);
Exp = struct('Field',325.07,'Sequence','2pESEEM','tau',0.150,'dt',0.010,'nPoints',301);
Opt = struct('GridSize',61);
C(end+1) = mk('saffron_2pESEEM_14N','saffron',{Sys,Exp,Opt}); %#ok<AGROW>

Sys = struct('S',1/2,'Nucs','1H','A',[2 2 8]);
Exp = struct('Field',340,'Sequence','2pESEEM','tau',0.150,'dt',0.010,'nPoints',301);
Opt = struct('GridSize',61);
C(end+1) = mk('saffron_2pESEEM_1H','saffron',{Sys,Exp,Opt}); %#ok<AGROW>

Sys = struct('S',1/2,'Nucs','14N','A',[5 5 40],'Q',0.8);
Exp = struct('Field',330,'Sequence','HYSCORE','tau',0.080,'dt',0.120,'nPoints',48);
Opt = struct('GridSize',31);
C(end+1) = mk('saffron_HYSCORE','saffron',{Sys,Exp,Opt}); %#ok<AGROW>

Sys = struct('S',1/2,'Nucs','1H','A',[1 1 5],'lwEndor',0.1);
Exp = struct('Field',325,'Sequence','MimsENDOR','tau',0.100,...
  'Range',larmorfrq('1H',325)+[-10 10],'nPoints',201);
Opt = struct('GridSize',31);
C(end+1) = mk('saffron_MimsENDOR','saffron',{Sys,Exp,Opt}); %#ok<AGROW>

Par = struct('tp',0.500,'Type','WURST/linear','Frequency',[-250 250]+100,...
  'nwurst',15,'Amplitude',15);
C(end+1) = mk('pulse_WURST','pulse',{Par},2); %#ok<AGROW>

Par = struct('tp',0.100,'Flip',pi,'Type','gaussian','tFWHM',0.050,'Frequency',0);
[tPulse,IQ] = pulse(Par);
C(end+1) = mk('resonator_simulate','resonator',{tPulse,IQ,9.50,9.50,500,'simulate'}); %#ok<AGROW>

% ======================================================================
% resonance fields and frequencies
% ======================================================================

SysRes = struct('g',[2.008 2.006 2.002],'Nucs','14N,1H','A',[10 10 90; 2 2 10]);
ExpRes = struct('mwFreq',9.5,'Range',[300 400]);
C(end+1) = mk('resfields_rhombic','resfields',{SysRes,ExpRes}); %#ok<AGROW>
C(end+1) = mk('resfreqs_matrix_rhombic','resfreqs_matrix',{SysRes,ExpRes}); %#ok<AGROW>
C(end+1) = mk('resfields_eig_rhombic','resfields_eig',{SysRes,ExpRes}); %#ok<AGROW>
C(end+1) = mk('resfields_perturb_rhombic','resfields_perturb',{SysRes,ExpRes}); %#ok<AGROW>
ExpResF = struct('mwFreq',9.5,'Field',340,'Range',[300 400]);
C(end+1) = mk('resfreqs_perturb_rhombic','resfreqs_perturb',{SysRes,ExpResF}); %#ok<AGROW>

Sys = struct('S',1/2,'g',[2.005 2.005 2.002],'Nucs','14N,1H','A',[15 15 90; 1 1 5]);
Exp = struct('mwFreq',9.5,'Field',340);
C(end+1) = mk('endorfrq_two_nuclei','endorfrq',{Sys,Exp}); %#ok<AGROW>
C(end+1) = mk('endorfrq_perturb_two_nuclei','endorfrq_perturb',{Sys,Exp}); %#ok<AGROW>

Sys = struct('S',5/2,'g',2,'D',300,'E',50);
C(end+1) = mk('levels_zfs_sweep','levels',{Sys,'z',0:1:600}); %#ok<AGROW>

% ======================================================================
% fitting
% ======================================================================

SysFit.g = [2 2.1];
SysFit.lw = 10;
ExpFit.Field = 350;
ExpFit.mwRange = [9.5 10.5];
spcFit = pepper(SysFit,ExpFit);
Vary.g = [0.02 0.02];
FitOpt = struct('Verbosity',0);
FitOpt.Method = 'levmar fcn';
C(end+1) = mk('esfit_levmar','esfit',{spcFit,@pepper,{SysFit,ExpFit},{Vary},FitOpt}); %#ok<AGROW>
FitOpt.Method = 'simplex fcn';
C(end+1) = mk('esfit_simplex','esfit',{spcFit,@pepper,{SysFit,ExpFit},{Vary},FitOpt}); %#ok<AGROW>

% ======================================================================
% MD analysis and stochastic dynamics
% ======================================================================

C(end+1) = mk('dipkernel_pairwise','dipkernel',{linspace(-1,2,300),linspace(2,5,30)}); %#ok<AGROW>
C(end+1) = mk('dipbackground_homogeneous','dipbackground',{linspace(0,5,500),100,0.5}); %#ok<AGROW>

rng(0);
dihedrals = zeros(2,2,3000);
centers = [0 70 170 -90]*pi/180;
for kD = 1:2
  for kT = 1:2
    for kS = 1:3000
      c = centers(1+floor(rand()*4));
      dihedrals(kD,kT,kS) = mod(c + 0.15*randn + pi,2*pi) - pi;
    end
  end
end
Opt = struct('Verbosity',0);
C(end+1) = mk('mdhmm_kmeans4','mdhmm',{dihedrals,0.002,4,10,Opt}); %#ok<AGROW>

Sys = struct('tcorr',5e-9);
Par = struct('dt',0.1e-9,'nSteps',20000,'nTraj',4);
C(end+1) = mk('stochtraj_diffusion_iso','stochtraj_diffusion',{Sys,Par},2); %#ok<AGROW>

Sys = struct('TransRates',[-1 1 0; 1 -2 1; 0 1 -1],...
  'Orientations',[0 0 0; pi/2 0 0; pi/2 pi/2 0]);
Par = struct('dt',0.1e-9,'nSteps',20000,'nTraj',4);
C(end+1) = mk('stochtraj_jump_3site','stochtraj_jump',{Sys,Par},2); %#ok<AGROW>

Opt = struct('nPoints',1217);
C(end+1) = mk('blochsteady_cw','blochsteady',{gfree,20,1,0.1,0.02,0.5,50,Opt},4); %#ok<AGROW>

% ======================================================================
% spin dynamics primitives
% ======================================================================

N = 200; dt = .01;
sys2 = [.5 .5];
A = 7; B = 2; nuN = 14.9;
[Sx,Sy,Sz] = sop(sys2,'x1','y1','z1');
[Ix,Iz] = sop(sys2,'x2','z2');
H = A*Sz*Iz + B*Sz*Ix + nuN*Iz;
Detector = Sx+1i*Sy;
P90 = expm(-1i*pi/2*Sy);
P180 = P90*P90;
prepDens = P90*(-Sz)*P90';
C(end+1) = mk('evolve_2pESEEM','evolve',{prepDens,Detector,H,N,dt,[1 1],P180}); %#ok<AGROW>

S = 1/2;
[Sz2,Sy2] = sop(S,'z','y');
nu0 = 10e3; nu_mw = 10e3; tp = 0.010;
nu1 = pi/tp;
H0 = nu0*Sz2;
H1 = nu1*Sy2;
Opt = struct('Method','RK4','n',800);
C(end+1) = mk('propint_RK4','propint',{H0,H1,tp,nu_mw,0,Opt}); %#ok<AGROW>

SysDimer = struct('S',[1/2 1/2],'g',[2 2],'ee',-240e3);
C(end+1) = mk('sigeq_dimer','sigeq',{ham(SysDimer,[340 0 0]),4.2}); %#ok<AGROW>

Sys = struct('S',[1/2 1/2],'g',[2 2],'J',-240e3);
C(end+1) = mk('spinladder_dimer','spinladder',{Sys}); %#ok<AGROW>
C(end+1) = mk('hamsymm_dimer','hamsymm',{struct('S',[1/2 1/2],'g',[2 2],'J',-240e3)}); %#ok<AGROW>

% ======================================================================
% spin system utilities and tensor math
% ======================================================================

C(end+1) = mk('isotopologues_C60','isotopologues',{'C',60,[],0}); %#ok<AGROW>
C(end+1) = mk('isotopologues_multinuc','isotopologues',{struct('S',1/2,'Nucs','13C,1H,14N')}); %#ok<AGROW>
C(end+1) = mk('equivcouple_spinhalf10','equivcouple',{1/2,10}); %#ok<AGROW>
C(end+1) = mk('cgmatrix_half_one','cgmatrix',{1/2,1}); %#ok<AGROW>
C(end+1) = mk('wignerd_J3half','wignerd',{[3/2 3/2 -3/2],linspace(0,pi,361)}); %#ok<AGROW>
[TH,PH] = meshgrid(linspace(0,pi,141),linspace(0,2*pi,141));
C(end+1) = mk('spherharm_L8','spherharm',{8,3,TH,PH}); %#ok<AGROW>
C(end+1) = mk('sop_3spins','sop',{struct('S',1,'Nucs','1H,1H','A',[10 10 20; 5 5 10]),'x1','y2','z3'},3); %#ok<AGROW>
C(end+1) = mk('plegendre_L50','plegendre',{50,0,linspace(-1,1,100000)}); %#ok<AGROW>
C(end+1) = mk('ham_highspin_nucleus','ham',{struct('S',5/2,'g',[2 2 2],'D',300,'E',50,...
  'Nucs','14N','A',[10 10 90]),[340 0 0]}); %#ok<AGROW>
C(end+1) = mk('sphgrid_C1','sphgrid',{'C1',12}); %#ok<AGROW>

% ======================================================================
% data processing
% ======================================================================

rng(1);
data2d = rand(100,2000)>0.999;
C(end+1) = mk('convspec_2d','convspec',{data2d,2,[0 5]}); %#ok<AGROW>
C(end+1) = mk('ctafft_columns','ctafft',{rand(2048,4),1:5}); %#ok<AGROW>

t = linspace(0,10,1024);
spec = zeros(1,1024);
for k = 1:5
  amp = 1+rand; ph = 2*pi*rand; frq = 10+50*rand; dmp = 0.2*rand;
  spec = spec + amp*exp(1i*ph)*exp(t*(1i*2*pi*frq-dmp));
end
C(end+1) = mk('lpsvd_ss','lpsvd',{spec,t,'ss',6}); %#ok<AGROW>

x = linspace(0,10,3000);
y = 2*exp(-0.7*x) + 0.05*randn(size(x));
C(end+1) = mk('exponfit_noisy','exponfit',{x,y}); %#ok<AGROW>

x = linspace(-10,10,50000);
C(end+1) = mk('voigtian_vector','voigtian',{x,0,[3 1]}); %#ok<AGROW>
y = rand(1,20000);
C(end+1) = mk('datasmooth_savgol','datasmooth',{y,25,'savgol',3,1}); %#ok<AGROW>
C(end+1) = mk('rcfilt_signal','rcfilt',{y,0.01,0.05}); %#ok<AGROW>
C(end+1) = mk('hilberttrans_signal','hilberttrans',{randn(1,50000)}); %#ok<AGROW>
C(end+1) = mk('basecorr_poly2','basecorr',{rand(200,2000),1,2}); %#ok<AGROW>

t = linspace(0,3,5000);
V = cos(2*pi*2.445*t) + 0.1*randn(size(t));
C(end+1) = mk('phasecorr_signal','phasecorr',{V*exp(1i*0.3)}); %#ok<AGROW>

pos = 300+100*rand(1,3000);
amp = rand(1,3000);
C(end+1) = mk('makespec_sticks','makespec',{[295 405],8000,pos,amp}); %#ok<AGROW>

Sys = struct('g',[2.009 2.006 2.002],'Nucs','14N,1H','A',[15 15 90; 1 1 5]);
C(end+1) = mk('fastmotion_nitroxide','fastmotion',{Sys,340,1e-9}); %#ok<AGROW>

nu = linspace(9.3,9.7,4000);
C(end+1) = mk('resonatorprofile_tf','resonatorprofile',{nu,9.5,500,1,'transferfunction'}); %#ok<AGROW>

tsig = linspace(0,1,50000);
sig = exp(1i*2*pi*100*tsig);
Ain = linspace(0,1,100);
Aout = Ain.^1.5;
C(end+1) = mk('transmitter_simulate','transmitter',{sig,Ain,Aout,'simulate'}); %#ok<AGROW>

tsig = linspace(0,1,50000);
sig = cos(2*pi*100*tsig);
Opt = struct('dt',2e-5);
C(end+1) = mk('rfmixer_dsb','rfmixer',{tsig,sig,9.5e3,'DSB',Opt},2); %#ok<AGROW>

% ======================================================================
% parallel simulation (Opt.nCPU)
% ======================================================================

Sys1 = struct('g',[2.005 2.004 2.002],'Nucs','14N','A',[30 30 380],'weight',0.65);
Sys2 = struct('g',[2.009 2.006 2.002],'Nucs','14N','A',[10 10 100],'weight',0.35);
Exp = struct('mwFreq',9.5,'Range',[315 360],'nPoints',1500);
C(end+1) = mk('pepper_multicomponent_n4','pepper',{{Sys1,Sys2},Exp,struct('nCPU',4)}); %#ok<AGROW>

Sys = struct('g',[2.009 2.006 2.002],'Nucs','13C,13C','A',[100 100 300; 30 30 80]);
Exp = struct('mwFreq',9.5,'Range',[310 370],'nPoints',1000);
C(end+1) = mk('pepper_isotopologues','pepper',{Sys,Exp}); %#ok<AGROW>
C(end+1) = mk('pepper_isotopologues_n4','pepper',{Sys,Exp,struct('nCPU',4)}); %#ok<AGROW>

Sys = struct('S',1/2,'Nucs','14N,1H','A',[20 20 90; 2 2 8],'Q',[1.5 0]);
Exp = struct('Field',340,'Sequence','2pESEEM','tau',0.150,'dt',0.010,'nPoints',301);
C(end+1) = mk('saffron_2pESEEM_14N1H','saffron',{Sys,Exp,struct('GridSize',121)}); %#ok<AGROW>
C(end+1) = mk('saffron_2pESEEM_14N1H_n4','saffron',{Sys,Exp,struct('GridSize',121,'nCPU',4)}); %#ok<AGROW>

Sys = struct('S',1/2,'Nucs','14N,1H,1H,1H','A',[20 20 90; 3 3 10; 2 2 8; 1 1 5],'Q',[1.5 0 0 0]);
Exp = struct('Field',340,'Sequence','2pESEEM','tau',0.150,'dt',0.010,'nPoints',3001);
C(end+1) = mk('saffron_2pESEEM_4nuclei','saffron',{Sys,Exp,struct('GridSize',61)}); %#ok<AGROW>
C(end+1) = mk('saffron_2pESEEM_4nuclei_n4','saffron',{Sys,Exp,struct('GridSize',61,'nCPU',4)}); %#ok<AGROW>

Sys = struct('TransRates',[-2 1 1; 1 -2 1; 1 1 -2]*2e6,'Orientations',[0 0 0; 0.3 0.2 0.1; pi/2 0 0].');
Par = struct('dt',1e-7,'nSteps',20000,'nTraj',40);
C(end+1) = mk('stochtraj_jump_40traj','stochtraj_jump',{Sys,Par,struct('statesOnly',true)},2); %#ok<AGROW>
C(end+1) = mk('stochtraj_jump_40traj_n4','stochtraj_jump',{Sys,Par,struct('statesOnly',true,'nCPU',4)},2); %#ok<AGROW>

SysFit.g = [2 2.1];
SysFit.lw = 10;
ExpFit.Field = 350;
ExpFit.mwRange = [9.5 10.5];
spcFit = pepper(SysFit,ExpFit);
Vary.g = [0.02 0.02];
FitOpt = struct('Verbosity',0,'Method','montecarlo fcn','nTrials',200);
C(end+1) = mk('esfit_montecarlo200','esfit',{spcFit,@pepper,{SysFit,ExpFit},{Vary},FitOpt}); %#ok<AGROW>
FitOpt.nCPU = 4;
C(end+1) = mk('esfit_montecarlo200_n4','esfit',{spcFit,@pepper,{SysFit,ExpFit},{Vary},FitOpt}); %#ok<AGROW>

% ======================================================================

cases = struct('name',{},'func',{},'args',{},'nout',{});
for k = 1:numel(C)
  if ~isempty(regexpi(C(k).name,['^' strrep(pattern,'*','.*') '$'],'once'))
    cases(end+1) = struct('name',C(k).name,'func',C(k).func,'args',{C(k).args},'nout',C(k).nout); %#ok<AGROW>
  end
end

end

function s = mk(name,func,args,nout)
if nargin<4, nout = 1; end
s = struct('name',name,'func',func,'args',{args},'nout',nout);
end
