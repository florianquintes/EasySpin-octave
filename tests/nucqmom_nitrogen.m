function ok = test()

% 14N value
% (tolerance for Octave's textscan, which parses the data file entry with
% 1 ulp error; MATLAB matches exactly)

ok = areequal(nucqmom('14N'),0.02044,1e-9,'rel');
