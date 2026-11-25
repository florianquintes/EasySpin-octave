% uipanel  Octave shim accepting shim parents (uigridlayout, uitabgroup)
%
%   p = uipanel(parent,'Name',value,...)

function p = uipanel(parent, varargin)

[parent, styleword, varargin] = ui_parseargs(parent, varargin, {}); %#ok<ASGLU>

% strip any Parent name/value pairs
k = 1;
extra = {};
while k<=numel(varargin)
  if ischar(varargin{k}) && strcmpi(varargin{k},'Parent') && k+1<=numel(varargin)
    parent = varargin{k+1};
    varargin(k:k+1) = [];
  else
    extra{end+1} = varargin{k}; %#ok<AGROW>
    extra{end+1} = varargin{k+1}; %#ok<AGROW>
    k = k+2;
  end
end

p = __go_uipanel__(parent, extra{:});

end
