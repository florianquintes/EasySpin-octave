% p_interpn3linear  Fast linear interpolation on a 3D regular grid
%
%   Vq = p_interpn3linear(xg,yg,zg,V,xq,yq,zq)
%
%   V is size numel(xg)*numel(yg)*numel(zg), as from ndgrid. Query points
%   outside the grid are linearly extrapolated, like griddedInterpolant
%   with its default extrapolation method. Replaces interpn for repeated
%   single-point evaluations, which is slow in Octave.

function Vq = p_interpn3linear(xg,yg,zg,V,xq,yq,zq)

nx = numel(xg);
ny = numel(yg);
nz = numel(zg);

xq = xq(:); yq = yq(:); zq = zq(:);

% Location in units of grid spacing, per dimension
tx = (xq - xg(1))/(xg(2) - xg(1));
ty = (yq - yg(1))/(yg(2) - yg(1));
tz = (zq - zg(1))/(zg(2) - zg(1));

% Grid indices and fractional positions (outside points extrapolate
% linearly, since the fraction goes below 0 or above 1)
ix = min(max(floor(tx)+1,1),nx-1);
iy = min(max(floor(ty)+1,1),ny-1);
iz = min(max(floor(tz)+1,1),nz-1);
fx = tx - (ix-1);
fy = ty - (iy-1);
fz = tz - (iz-1);

% Trilinear interpolation, vectorized over all query points
lin = @(i,j,k) sub2ind([nx ny nz],i,j,k);
i0 = ix; i1 = ix+1;
j0 = iy; j1 = iy+1;
k0 = iz; k1 = iz+1;

c000 = V(lin(i0,j0,k0)); c100 = V(lin(i1,j0,k0));
c010 = V(lin(i0,j1,k0)); c110 = V(lin(i1,j1,k0));
c001 = V(lin(i0,j0,k1)); c101 = V(lin(i1,j0,k1));
c011 = V(lin(i0,j1,k1)); c111 = V(lin(i1,j1,k1));

c00 = c000.*(1-fx) + c100.*fx;
c10 = c010.*(1-fx) + c110.*fx;
c01 = c001.*(1-fx) + c101.*fx;
c11 = c011.*(1-fx) + c111.*fx;
c0 = c00.*(1-fy) + c10.*fy;
c1 = c01.*(1-fy) + c11.*fy;
Vq = c0.*(1-fz) + c1.*fz;

end
