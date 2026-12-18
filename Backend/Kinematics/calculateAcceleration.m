function acceleration = calculateAcceleration(theta,omega,alpha,r,L)
%CALCULATEACCELERATION Slider acceleration in mm/s^2.
%   THETA is in radians; OMEGA in rad/s; ALPHA in rad/s^2; lengths in mm.
%   Scalar expansion or matching array sizes are supported.
validateattributes(theta,{'numeric'},{'real','finite'});
validateattributes(omega,{'numeric'},{'real','finite'});
validateattributes(alpha,{'numeric'},{'real','finite'});
validateattributes(r,{'numeric'},{'real','finite','positive','scalar'});
validateattributes(L,{'numeric'},{'real','finite','scalar'});
if L <= r
    error('SliderCrank:InvalidRodLength','Connecting rod length L must be greater than crank radius r.');
end
if isvector(theta) && isvector(omega) && numel(theta)==numel(omega) && ~isscalar(theta) && ~isscalar(omega)
    omega=reshape(omega,size(theta));
end
if isvector(theta) && isvector(alpha) && numel(theta)==numel(alpha) && ~isscalar(theta) && ~isscalar(alpha)
    alpha=reshape(alpha,size(theta));
end
if isscalar(theta) && isvector(omega) && isvector(alpha) && numel(omega)==numel(alpha) ...
        && ~isscalar(omega) && ~isscalar(alpha) && ~isequal(size(omega),size(alpha))
    alpha=reshape(alpha,size(omega));
end
if ~compatibleSizes(theta,omega) || ~compatibleSizes(theta,alpha) || ~compatibleSizes(omega,alpha)
    error('SliderCrank:SizeMismatch','theta, omega, and alpha must be scalar or have matching sizes.');
end
s = sin(theta); c = cos(theta);
q = sqrt(L.^2 - r.^2 .* s.^2);
dx_dtheta = -r .* s - (r.^2 .* s .* c) ./ q;
d2x_dtheta2 = -r .* c - (r.^2 .* (c.^2 - s.^2)) ./ q ...
    - (r.^4 .* s.^2 .* c.^2) ./ q.^3;
acceleration = omega.^2 .* d2x_dtheta2 + alpha .* dx_dtheta;
end

function tf = compatibleSizes(a,b)
tf = isscalar(a) || isscalar(b) || isequal(size(a),size(b));
end
