function omega = calculateAngularVelocity(RPM)
%CALCULATEANGULARVELOCITY Convert revolutions per minute to rad/s.
validateattributes(RPM,{'numeric'},{'real','finite','positive'});
omega = 2*pi .* RPM ./ 60;
end
