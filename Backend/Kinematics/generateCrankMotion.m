function [theta,omega,alpha] = generateCrankMotion(time,params)
%GENERATECRANKMOTION Generate crank state over a time vector.
%   TIME is in seconds; params.initialAngle is in degrees; angular units
%   returned are radians, rad/s, and rad/s^2.
validateattributes(time,{'numeric'},{'real','finite','vector'});
validateattributes(params.RPM,{'numeric'},{'real','finite','positive','scalar'});
validateattributes(params.initialAngle,{'numeric'},{'real','finite','scalar'});
validateattributes(params.alpha,{'numeric'},{'real','finite','scalar'});
time = reshape(time,1,[]);
omega0 = calculateAngularVelocity(params.RPM);
theta0 = deg2rad(params.initialAngle);
theta = theta0 + omega0 .* time + 0.5 .* params.alpha .* time.^2;
omega = omega0 + params.alpha .* time;
alpha = repmat(params.alpha,size(time));
end
