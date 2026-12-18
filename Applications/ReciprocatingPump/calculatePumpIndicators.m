function indicators = calculatePumpIndicators(results,index)
%CALCULATEPUMPINDICATORS Return geometric/kinematic pump indicators only.
%   No pressure, actual flow, losses, or efficiency are predicted.
index=max(1,min(numel(results.time),double(index)));
p=results.params;
theta=sampleSimulationResult(results,'theta',index);
omega=sampleSimulationResult(results,'omega',index);
alpha=sampleSimulationResult(results,'alpha',index);
indicators.sliderPosition_mm=calculatePosition(theta,p.r,p.L);
sliderVelocity=calculateVelocity(theta,omega,p.r,p.L);
sliderAcceleration=calculateAcceleration(theta,omega,alpha,p.r,p.L);
indicators.stroke_mm=results.stroke;
indicators.nominalCycleTime_s=60/results.params.RPM;
indicators.nominalCyclesPerMinute=results.params.RPM;
if sliderVelocity<-1e-10 || (abs(sliderVelocity)<=1e-10 && sliderAcceleration<0)
    indicators.phase='Suction';
    indicators.inletValve='Open';
    indicators.outletValve='Closed';
    indicators.flowDirection='Into chamber';
elseif sliderVelocity>1e-10 || (abs(sliderVelocity)<=1e-10 && sliderAcceleration>0)
    indicators.phase='Delivery';
    indicators.inletValve='Closed';
    indicators.outletValve='Open';
    indicators.flowDirection='Out of chamber';
else
    indicators.phase='Dead center';
    indicators.inletValve='Closed';
    indicators.outletValve='Closed';
    indicators.flowDirection='No instantaneous motion';
end
end
