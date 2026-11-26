% s_spinrotation   Spin rotation operator for a mol->lab frame transformation
%
%   U = s_spinrotation(Spins,angles_M2L)
%
%   Spin rotation operator for the mol->lab frame transformation, such that
%   H_L = U'*H_M*U and rho_L = U'*rho_M*U, consistent with s_rotatesystem.

function U = s_spinrotation(Spins,angles_M2L)

U = 1;
for S = Spins
  U = kron(U,wignerd(S,angles_M2L(1),angles_M2L(2),angles_M2L(3)));
end

end
