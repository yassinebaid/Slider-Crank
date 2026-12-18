function stroke = calculateStroke(r)
%CALCULATESTROKE Theoretical dead-center-to-dead-center stroke in mm.
validateattributes(r,{'numeric'},{'real','finite','positive','scalar'});
stroke = 2 .* r;
end
