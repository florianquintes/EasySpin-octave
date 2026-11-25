% uialert  Octave shim for MATLAB uialert
%
%   uialert(fig,message,title)
%
% Shows a nonblocking error dialog.

function uialert(fig, message, title, varargin) %#ok<INUSD>

if nargin<2, message = ''; end
if nargin<3 || isempty(title), title = 'Alert'; end

errordlg(message, title);

end
