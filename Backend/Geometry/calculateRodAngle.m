function phi = calculateRodAngle(theta,r,L)
%CALCULATERODANGLE Connecting-rod angle from +X to A-to-B, in radians.
%   For the right-hand inline slider, the rod vector B-A is [q, -r*sin(theta)].
validateattributes(theta,{'numeric'},{'real','finite'});
validateattributes(r,{'numeric'},{'real','finite','positive','scalar'});
validateattributes(L,{'numeric'},{'real','finite','scalar'});
if L <= r
    error('SliderCrank:InvalidRodLength','Connecting rod length L must be greater than crank radius r.');
end
q = sqrt(L.^2 - r.^2 .* sin(theta).^2);
phi = atan2(-r .* sin(theta),q);
end
