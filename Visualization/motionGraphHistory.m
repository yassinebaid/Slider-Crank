function [x,y] = motionGraphHistory(results,graphIndex)
%MOTIONGRAPHHISTORY Return plotted sample histories; Y columns are series.
t=results.time;
switch graphIndex
    case 1, x=t; y=results.position(:);
    case 2, x=t; y=results.velocity(:);
    case 3, x=t; y=results.acceleration(:);
    case 4, x=rad2deg(results.theta); y=results.position(:);
    case 5, x=rad2deg(results.theta); y=results.velocity(:);
    case 6, x=rad2deg(results.theta); y=results.acceleration(:);
    case 7, x=results.crankPinX; y=results.crankPinY(:);
    case 8, x=t; y=rad2deg(results.rodAngle(:));
    case 9, x=t; y=[results.crankPinVelocityX(:),results.crankPinVelocityY(:)];
    case 10, x=t; y=results.crankPinSpeed(:);
    case 11, x=t; y=[results.crankPinAccelerationX(:),results.crankPinAccelerationY(:)];
    case 12, x=t; y=results.rodAngularVelocity(:);
    case 13, x=t; y=results.rodCenterSpeed(:);
    otherwise
        error('SliderCrank:InvalidGraphIndex','graphIndex must be an integer from 1 to 13.');
end
x=x(:);
end
