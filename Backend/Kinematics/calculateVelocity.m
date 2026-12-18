function velocity = calculateVelocity(theta,omega,r,L)
%CALCULATEVELOCITY Slider velocity in mm/s.
%   THETA is in radians and OMEGA in rad/s. Each may be scalar or have the
%   same size as the other. R and L are lengths in mm with L > R.
validateattributes(theta,{'numeric'},{'real','finite'});
validateattributes(omega,{'numeric'},{'real','finite'});
validateattributes(r,{'numeric'},{'real','finite','positive','scalar'});
validateattributes(L,{'numeric'},{'real','finite','scalar'});
if L <= r
    error('SliderCrank:InvalidRodLength','Connecting rod length L must be greater than crank radius r.');
end
if isvector(theta) && isvector(omega) && numel(theta)==numel(omega) && ~isscalar(theta) && ~isscalar(omega)
    omega=reshape(omega,size(theta));
end
if ~(isscalar(theta) || isscalar(omega) || isequal(size(theta),size(omega)))
    error('SliderCrank:SizeMismatch','theta and omega must be scalar or have matching sizes.');
end
q = sqrt(L.^2 - r.^2 .* sin(theta).^2);
dx_dtheta = -r .* sin(theta) - (r.^2 .* sin(theta) .* cos(theta)) ./ q;
velocity = omega .* dx_dtheta;
end
