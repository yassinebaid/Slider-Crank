function [x,y] = motionGraphSample(results,index,graphIndex)
%MOTIONGRAPHSAMPLE Get the current physical graph coordinates at a fractional frame.
t=sampleSimulationResult(results,'time',index);
theta=sampleSimulationResult(results,'theta',index);
switch graphIndex
    case 1, x=t; y=sampleSimulationResult(results,'position',index);
    case 2, x=t; y=sampleSimulationResult(results,'velocity',index);
    case 3, x=t; y=sampleSimulationResult(results,'acceleration',index);
    case 4, x=rad2deg(theta); y=calculatePosition(theta,results.params.r,results.params.L);
    case 5, x=rad2deg(theta); y=calculateVelocity(theta, ...
            sampleSimulationResult(results,'omega',index),results.params.r,results.params.L);
    case 6, x=rad2deg(theta); y=calculateAcceleration(theta, ...
            sampleSimulationResult(results,'omega',index),sampleSimulationResult(results,'alpha',index), ...
            results.params.r,results.params.L);
    case 7, [x,y]=calculateCrankPin(theta,results.params.r);
    case 8, x=t; y=rad2deg(calculateRodAngle(theta,results.params.r,results.params.L));
    case 9
        x=t; y=[sampleSimulationResult(results,'crankPinVelocityX',index), ...
            sampleSimulationResult(results,'crankPinVelocityY',index)];
    case 10, x=t; y=sampleSimulationResult(results,'crankPinSpeed',index);
    case 11
        x=t; y=[sampleSimulationResult(results,'crankPinAccelerationX',index), ...
            sampleSimulationResult(results,'crankPinAccelerationY',index)];
    case 12, x=t; y=sampleSimulationResult(results,'rodAngularVelocity',index);
    case 13, x=t; y=sampleSimulationResult(results,'rodCenterSpeed',index);
    otherwise
        error('SliderCrank:InvalidGraphIndex','graphIndex must be an integer from 1 to 13.');
end
end
