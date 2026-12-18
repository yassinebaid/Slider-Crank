function results = calculateSimulation(params)
%CALCULATESIMULATION Calculate the complete inline slider-crank history.
%   PARAMS is validated by validateInputs. RESULTS contains row vectors and
%   a summary, with positions in mm, time in s, and angles in radians.
params = validateInputs(params);
nSegments = max(1,ceil(params.duration * params.sampleRate));
time = linspace(0,params.duration,nSegments+1);
[theta,omega,alpha] = generateCrankMotion(time,params);
position = calculatePosition(theta,params.r,params.L);
velocity = calculateVelocity(theta,omega,params.r,params.L);
acceleration = calculateAcceleration(theta,omega,alpha,params.r,params.L);
[xA,yA] = calculateCrankPin(theta,params.r);
phi = calculateRodAngle(theta,params.r,params.L);
q = sqrt(params.L.^2-params.r.^2.*sin(theta).^2);
crankPinVX = -params.r.*omega.*sin(theta);
crankPinVY =  params.r.*omega.*cos(theta);
crankPinAX = -params.r.*(alpha.*sin(theta)+omega.^2.*cos(theta));
crankPinAY =  params.r.*(alpha.*cos(theta)-omega.^2.*sin(theta));
rodAngularVelocity = -params.r.*omega.*cos(theta)./q;
results = struct();
results.time = time;
results.theta = theta;
results.omega = omega;
results.alpha = alpha;
results.position = position;
results.velocity = velocity;
results.acceleration = acceleration;
results.crankPinX = xA;
results.crankPinY = yA;
results.crankPinVelocityX = crankPinVX;
results.crankPinVelocityY = crankPinVY;
results.crankPinSpeed = hypot(crankPinVX,crankPinVY);
results.crankPinAccelerationX = crankPinAX;
results.crankPinAccelerationY = crankPinAY;
results.crankPinAcceleration = hypot(crankPinAX,crankPinAY);
results.sliderX = position;
results.sliderY = zeros(size(position));
results.rodAngle = phi;
results.rodAngularVelocity = rodAngularVelocity;
results.rodCenterSpeed = hypot((crankPinVX+velocity)./2,crankPinVY./2);
results.stroke = calculateStroke(params.r);
results.sampleRate = nSegments / params.duration;
results.params = params;
results.summary = calculateMotionSummary(results);
end
