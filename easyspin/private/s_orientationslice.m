% s_orientationslice   Simulate a contiguous slice of orientations in saffron
%
%   [timeAxis,rawSignals,minWeight,minOverlap] = ...
%       s_orientationslice(Sys,Orients,work)
%
%   Loops s_orientationwork over a slice of orientations. Used by saffron
%   for parallel propagation (Opt.nCPU): orientations are split into
%   contiguous slices, one slice per worker, to keep the number of parallel
%   jobs low.
%
%   Inputs:
%     Sys      spin system (molecular frame)
%     Orients  nSlice x 3 array of Euler angles, molecular -> lab frame
%     work     struct, see s_orientationwork
%
%   Outputs:
%     timeAxis    time axis (from the first orientation in the slice)
%     rawSignals  1 x nSlice cell array with the raw signals
%     minWeight   1 x nSlice smallest mS manifold weights
%     minOverlap  1 x nSlice smallest eigenstate overlaps

function [timeAxis,rawSignals,minWeight,minOverlap] = s_orientationslice(Sys,Orients,work)

nSlice = size(Orients,1);
rawSignals = cell(1,nSlice);
minWeight = ones(1,nSlice);
minOverlap = ones(1,nSlice);

for k = 1:nSlice
  [timeAxis,rawSignals{k},minWeight(k),minOverlap(k)] = s_orientationwork(Sys,Orients(k,:),work);
end

end
