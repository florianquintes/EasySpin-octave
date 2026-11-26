% Provides a centralized loop over components and isotopologues that all
% simulation functions (pepper/garlic/chili/salt/saffron) need.
%
% Inputs:
%   simfcn                single-isotopologue simulation function
%                         (@pepper_single, @garlic_single, etc), called as
%                         [x,spec,info] = simfcn(Sys,Exp,Opt)
%   Sys                   spin system(s)
%   Exp                   experimental parameters (parsed)
%   Opt                   simulation options (parsed)
%   autoRange             whether the sweep range should be determined automatically
%   thirdOutput           whether the third output argument has been requested
%   separateComponents    whether to return components/isotopologues separately
%   topfcn                name of the top-level simulation function (e.g.
%                         'pepper'). Used for parallel simulation of multiple
%                         components/isotopologues (Opt.nCPU), default ''
%   includeInverseDomain  whether to accumulate info.fd and return the
%                         pulse EPR info fields (saffron), default false
%   raw                   cell array {ExpRaw,OptRaw} with the unparsed
%                         input structures of the top-level function, used
%                         when simulating in parallel (Opt.nCPU>1), default {}
%
% Outputs:
%   x      abscissa
%   spec   simulated spectrum or time trace
%   info   structure with additional information

function [x,spec,info] = compisoloop(simfcn,Sys,Exp,Opt,autoRange,thirdOutput,separateSpectra,topfcn,includeInverseDomain,raw)

if nargin<8, topfcn = ''; end
if nargin<9, includeInverseDomain = false; end
if nargin<10, raw = {}; end

info = struct;

if ~iscell(Sys), Sys = {Sys}; end

nComponents = numel(Sys);
logmsg(1,'  number of component spin systems: %d',nComponents);

% Determine isotopologues for each component
for c = 1:nComponents
  SysList{c} = isotopologues(Sys{c},Opt.IsoCutoff);  %#ok
  nIsotopologues(c) = numel(SysList{c});  %#ok
  logmsg(1,'    component %d: %d isotopologues',c,nIsotopologues(c));
end
nTotalComponents = sum(nIsotopologues);

if autoRange
  if nTotalComponents>1
    if isfield(Exp,'FrequencySweep') && Exp.FrequencySweep
      str = 'Exp.mwRange or Exp.mwCenterSweep';
    else
      str = 'Exp.Range or Exp.CenterSweep';
    end
    error('For multiple components, EasySpin cannot automatically determine a sweep range.\n Please specify sweep range manually using %s.',str);
  end
end

% Assemble the list of single-isotopologue spin systems
itemSys = cell(1,nTotalComponents);
idx = 0;
for c = 1:nComponents
  for iIsotopologue = 1:nIsotopologues(c)
    idx = idx + 1;
    Sys_ = SysList{c}(iIsotopologue);
    % Remove strain fields emptied by isotopologues (no strains left)
    if isfield(Sys_,'StrainPars') && isempty(Sys_.StrainPars) && ...
        isfield(Sys_,'StrainModes') && isempty(Sys_.StrainModes)
      Sys_ = rmfield(Sys_,{'StrainPars','StrainModes'});
    end
    itemSys{idx} = Sys_;
  end
end

% Simulate all isotopologues
[nCPU] = p_ncpu(Opt);
useParallel = nCPU>1 && nTotalComponents>1 && ~isempty(raw) && ~isempty(topfcn);
if useParallel
  % Run the top-level simulation function for each isotopologue in parallel
  % workers, using the unparsed input structures. The workers get a copy of
  % the raw options with nCPU and Verbosity set to 1 and 0, to avoid nested
  % parallelization and worker log output.
  OptWorker = raw{2};
  OptWorker.nCPU = 1;
  OptWorker.Verbosity = 0;
  items = cell(1,nTotalComponents);
  for i = 1:nTotalComponents
    items{i} = {topfcn,itemSys{i},raw{1},OptWorker};
  end
  logmsg(1,'  simulating %d components/isotopologues in parallel on %d cores',nTotalComponents,nCPU);
  res = parapply(@feval,items,nCPU,3);
  % The workers run the top-level function, which applies the isotopologue
  % weights again internally. Correct for that, so that the accumulation
  % below applies each weight exactly once.
  wcorr = ones(1,nTotalComponents);
  for i = 1:nTotalComponents
    isoTmp = isotopologues(itemSys{i},Opt.IsoCutoff);
    wcorr(i) = 1/isoTmp(1).weight;
  end
else
  wcorr = ones(1,nTotalComponents);
  res = cell(1,nTotalComponents);
  for i = 1:nTotalComponents
    res{i} = cell(1,3);
    [res{i}{:}] = simfcn(itemSys{i},Exp,Opt);
  end
end

if separateSpectra
  spec = [];
  if includeInverseDomain
    data_invdomain = [];
  end
else
  spec = 0;
  if includeInverseDomain
    data_invdomain = 0;
  end
end

% Initialize output structure
if thirdOutput
  info = struct;
  info.Component = [];
  info.Isotopologue = [];
  if any(nIsotopologues>1)
    info.Nucs = {};
  end
  info.Transitions = {};
  idx = 0;
end

% Loop over all components and isotopologues
idx = 0;
for iComponent = 1:nComponents

  for iIsotopologue = 1:nIsotopologues(iComponent)

    idx = idx + 1;
    Sys_ = itemSys{idx};

    [x,spec_,info_] = res{idx}{:};
    spec_ = spec_*wcorr(idx);
    fdProvided = isfield(info_,'fd');
    if fdProvided
      info_.fd = info_.fd*wcorr(idx);
    end

    % Accumulate or append spectra
    if separateSpectra
      %if isvector(spec_), catdim = 1; else, catdim = ndims(spec_)+1; end
      catdim = 1;
      spec = cat(catdim,spec,spec_*Sys_.weight);
      if includeInverseDomain && fdProvided
        data_invdomain = cat(catdim,data_invdomain,info_.fd*Sys_.weight);
      end
    else
      spec = spec + spec_*Sys_.weight;
      if includeInverseDomain && fdProvided
        data_invdomain = data_invdomain + info_.fd*Sys_.weight;
      end
    end

    if thirdOutput
      info.Component = [info.Component iComponent];
      info.Isotopologue = [info.Isotopologue iIsotopologue];
      if any(nIsotopologues>1)
        if isfield(Sys_,'Nucs')
          info.Nucs{idx} = Sys_.Nucs;
        else
          info.Nucs{idx} = '';
        end
      end
      if isfield(info_,'Transitions')
        info.Transitions{idx} = info_.Transitions;
        info.nTransitions(idx) = size(info_.Transitions,1);
      end
      if isfield(info_,'nSites')
        info.nSites(idx) = info_.nSites;
      end
      if isfield(info_,'nOrientations')
        info.nOrientations(idx) = info_.nOrientations;
      end
      if isfield(info_,'resfields')
        info.resfields{idx} = info_.resfields;
      end
    end

  end
end

if thirdOutput
  if numel(info.Transitions)==1
    info.Transitions = info.Transitions{1};
  end
  if isempty(info.Transitions)
    info = rmfield(info,'Transitions');
  end
  if isfield(info,'resfields') && numel(info.resfields)==1
    info.resfields = info.resfields{1};
  end
  if includeInverseDomain % for saffron
    if isfield(info_,'SinglePointDetection') % SimulationMode = 'thyme'
      info.SinglePointDetection = info_.SinglePointDetection;
    else  % SimulationMode = 'fast'
      if ~isempty(info_.td)
        info_.td = spec;
      end
      if fdProvided
        info_.fd = data_invdomain;
      end
      info_fields = fieldnames(info_);
      for i = 1:numel(info_fields)
        info.(info_fields{i}) = info_.(info_fields{i});
      end
    end
  end
end

end
