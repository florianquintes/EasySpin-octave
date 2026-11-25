% ui_parseargs  Parse leading constructor arguments of ui shims
%
%   [parent, styleword, rest] = ui_parseargs(parent, args, kinds)
%
% parent is the first constructor argument (may be a container handle, a
% shim object, or a 'Parent'/container string pair). kinds is a list of
% style words ('state', 'numeric', 'text') that may follow the container;
% the first matching word is returned in styleword and removed from rest.

function [parent, styleword, rest] = ui_parseargs(parent, args, kinds)

if ~isempty(parent) && ~isobject(parent) && ~ishghandle(parent) && ~ischar(parent)
  args = [{parent}, args];
  parent = [];
end
if ischar(parent)
  args = [{parent}, args];
  parent = [];
end
if ~isempty(args) && ischar(args{1}) && strcmpi(args{1},'Parent')
  parent = args{2};
  args = args(3:end);
end
if ~isempty(parent) && isobject(parent)
  parent = parent.panel;
end

styleword = '';
while ~isempty(args) && ischar(args{1}) && any(strcmpi(args{1},kinds))
  styleword = lower(args{1});
  args = args(2:end);
end

rest = args;

end
