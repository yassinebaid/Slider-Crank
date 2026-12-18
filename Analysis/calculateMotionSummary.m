function summary = calculateMotionSummary(results)
%CALCULATEMOTIONSUMMARY Summarize sampled slider kinematics.
%   Sample extrema describe only the requested simulation window. Exact
%   theoretical dead-center coordinates are included separately.
required = {'position','velocity','acceleration','theta','time','params'};
for k = 1:numel(required)
    if ~isfield(results,required{k})
        error('SliderCrank:InvalidResults','results is missing %s.',required{k});
    end
end
[summary.maxPosition,summary.maxPositionIndex] = max(results.position);
[summary.minPosition,summary.minPositionIndex] = min(results.position);
summary.sampledStroke = summary.maxPosition - summary.minPosition;
positive = find(results.velocity >= 0);
negative = find(results.velocity <= 0);
if isempty(positive)
    summary.maxPositiveVelocity=0; summary.maxPositiveVelocityIndex=1;
else
    [summary.maxPositiveVelocity,k]=max(results.velocity(positive));
    summary.maxPositiveVelocityIndex=positive(k);
end
if isempty(negative)
    summary.maxNegativeVelocity=0; summary.maxNegativeVelocityIndex=1;
else
    [summary.maxNegativeVelocity,k]=min(results.velocity(negative));
    summary.maxNegativeVelocityIndex=negative(k);
end
summary.maxAbsoluteVelocity = max(abs(results.velocity));
positive = find(results.acceleration >= 0);
negative = find(results.acceleration <= 0);
if isempty(positive)
    summary.maxPositiveAcceleration=0; summary.maxPositiveAccelerationIndex=1;
else
    [summary.maxPositiveAcceleration,k]=max(results.acceleration(positive));
    summary.maxPositiveAccelerationIndex=positive(k);
end
if isempty(negative)
    summary.maxNegativeAcceleration=0; summary.maxNegativeAccelerationIndex=1;
else
    [summary.maxNegativeAcceleration,k]=min(results.acceleration(negative));
    summary.maxNegativeAccelerationIndex=negative(k);
end
summary.maxAbsoluteAcceleration = max(abs(results.acceleration));
summary.maxPositionAngleDegrees = mod(rad2deg(results.theta(summary.maxPositionIndex)),360);
summary.minPositionAngleDegrees = mod(rad2deg(results.theta(summary.minPositionIndex)),360);
summary.maxPositiveVelocityAngleDegrees = mod(rad2deg(results.theta(summary.maxPositiveVelocityIndex)),360);
summary.maxNegativeVelocityAngleDegrees = mod(rad2deg(results.theta(summary.maxNegativeVelocityIndex)),360);
summary.maxPositiveAccelerationAngleDegrees = mod(rad2deg(results.theta(summary.maxPositiveAccelerationIndex)),360);
summary.maxNegativeAccelerationAngleDegrees = mod(rad2deg(results.theta(summary.maxNegativeAccelerationIndex)),360);
summary.maxVelocityTime = results.time(summary.maxPositiveVelocityIndex);
summary.minVelocityTime = results.time(summary.maxNegativeVelocityIndex);
summary.maxAccelerationTime = results.time(summary.maxPositiveAccelerationIndex);
summary.minAccelerationTime = results.time(summary.maxNegativeAccelerationIndex);
r = results.params.r;
L = results.params.L;
summary.theoreticalStroke = 2*r;
summary.deadCenterPositions = [L+r,L-r];
summary.deadCenterAnglesDegrees = [0,180];
summary.nominalCycleDuration = 60/results.params.RPM;
summary.nominalCyclesPerMinute = results.params.RPM;
summary.velocityIsZeroAtDeadCenters = true;
summary.accelerationGenerallyNonzeroAtDeadCenters = true;
summary.windowDuration = results.time(end)-results.time(1);
summary.constantSpeedCycleTimeIsExact = results.params.alpha == 0;
end
