% s_orientationwork   Simulate one orientation in saffron
%
%   [timeAxis,rawSignal,minWeight,minOverlap] = s_orientationwork(Sys,Orient,work)
%
%   Simulates the pulse EPR signal for a single molecular orientation.
%   This function is called through parapply (see Opt.nCPU) once per
%   orientation, and serially from saffron for single-orientation
%   simulations. It must be a separate file (not a subfunction), so that
%   it can be passed to the parallel workers.
%
%   Inputs:
%     Sys      spin system (molecular frame)
%     Orient   1x3 Euler angles, molecular frame -> lab frame
%     work     struct with the fields
%       Field        static magnetic field, mT
%       FrameShift   simulation frame shift, GHz
%       shiftedFrame whether the simulation frame is shifted
%       Sz_total     total electron spin z operator
%       Sigma        initial density matrix (lab frame)
%       userInitState whether Sys.initState was given
%       initStateBasis basis of Sys.initState ('uncoupled','eigen','zerofield')
%       rho_M        initial state in the molecular frame ('uncoupled' basis)
%       keep         logical vector, elements of the initial state to keep
%       Relaxation   relaxation superoperator structure ([] if none)
%       Det          detection operator
%       Events       parsed pulse sequence
%       Vary         structural dynamics specification
%
%   Outputs:
%     timeAxis   time axis
%     rawSignal  raw signal for this orientation
%     minWeight  smallest mS manifold weight (see s_secularham), 1 if n/a
%     minOverlap smallest eigenstate overlap (see s_relaxationsuperoperator), 1 if n/a

function [timeAxis,rawSignal,minWeight,minOverlap] = s_orientationwork(Sys,Orient,work)

% Workers should not emit log output
logmsg(0);

minWeight = 1;
minOverlap = 1;

Sys_L = s_rotatesystem(Sys,Orient); % mol->lab frame

Ham = ham(Sys_L,work.Field*[0 0 1]);  % lab frame
if work.shiftedFrame
  [Ham,mSweights] = s_secularham(Ham,Sys.Spins,Sys.nElectrons);  % high-field approximation
  minWeight = min(mSweights);
end

% Initial state in the lab frame
Sigma_ = work.Sigma;
if work.userInitState
  switch work.initStateBasis
    case 'uncoupled'
      U = s_spinrotation(Sys.Spins,Orient);
      Sigma_ = U'*work.rho_M*U;
    case 'eigen'
      Sigma_ = initstate(Sys_L,Ham);
    case 'zerofield'
      % zero-field states of the rotated spin system are in the lab frame
      Sigma_ = initstate(Sys_L);
  end
  Sigma_(~work.keep) = 0;
end

Ham = Ham - work.FrameShift*1e3*work.Sz_total;  % simulation frame (MHz)

Relaxation_ = work.Relaxation;
if ~isempty(Relaxation_)
  [Relaxation_.Gamma,minOverlap] = s_relaxationsuperoperator(Sys,Ham);
  if isempty(Relaxation_.equilibriumState)
    Relaxation_.equilibriumState = Sigma_;
  end
end

[timeAxis,rawSignal] = s_thyme(Sigma_,Ham,work.Det,work.Events,Relaxation_,work.Vary);

end
