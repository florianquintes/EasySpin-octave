% uishims_startup  Make Octave-compatible uifigure-family shims available
%
%   uishims_startup
%
% Adds the folder with uigridlayout/uilabel/uibutton/... shims to the
% Octave path. Only called from easyspin GUI functions under Octave; the
% shims never shadow MATLAB's native uifigure components.

function uishims_startup

dir = fullfile(fileparts(mfilename('fullpath')),'uishims');
p = path;
if ~contains_(p, dir)
  addpath(dir);
end

end

function tf = contains_(p, dir)
tf = ~isempty(strfind(p, [dir pathsep])) || ~isempty(strfind(p, [pathsep dir pathsep])) || strncmp(p, dir, numel(dir));
end
