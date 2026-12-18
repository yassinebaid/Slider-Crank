function [xA,yA] = calculateCrankPin(theta,r)
%CALCULATECRANKPIN Crank pin A coordinates in millimetres.
%   THETA is in radians; R is crank radius in mm.
validateattributes(theta,{'numeric'},{'real','finite'});
validateattributes(r,{'numeric'},{'real','finite','positive','scalar'});
xA = r .* cos(theta);
yA = r .* sin(theta);
end
