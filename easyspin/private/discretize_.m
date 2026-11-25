function bin = discretize_(x,edges)
%discretize_ Octave stand-in for MATLAB's discretize.
%
%   bin = discretize_(x,edges)
%
%   Returns the bin index (1 to numel(edges)-1) for each element of x,
%   with lower edges included in the bin and the uppermost edge included
%   in the last bin. Values outside the edge range give NaN.

[~,bin] = histc(x(:),edges);
bin(bin==0) = NaN;
bin = reshape(bin,size(x));

end
