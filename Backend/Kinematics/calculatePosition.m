function position = calculatePosition(theta,r,L)
%CALCULATEPOSITION Inline slider position xB in millimetres.
%   THETA is in radians; R and L are lengths in mm. Inputs may be scalars
%   or arrays of matching size. The slider uses the positive X branch.
validateattributes(theta,{'numeric'},{'real','finite'});
validateattributes(r,{'numeric'},{'real','finite','positive','scalar'});
validateattributes(L,{'numeric'},{'real','finite','scalar'});
if L <= r
    error('SliderCrank:InvalidRodLength','Connecting rod length L must be greater than crank radius r.');
end
q = sqrt(L.^2 - r.^2 .* sin(theta).^2);
position = r .* cos(theta) + q;
end
