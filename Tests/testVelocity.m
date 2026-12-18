function tests=testVelocity
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Kinematics'));
end
function testVelocityAgainstPositionDerivative(testCase)
r=50; L=150; omega=31.4159265359; theta=linspace(0,2*pi,41); h=1e-6;
numeric=omega.*(calculatePosition(theta+h, r,L)-calculatePosition(theta-h,r,L))./(2*h);
analytic=calculateVelocity(theta,omega,r,L);
verifyEqual(testCase,analytic,numeric,'RelTol',2e-8,'AbsTol',2e-6);
end
function testZeroVelocityAtDeadCenters(testCase)
v=calculateVelocity([0 pi 2*pi],31.4159265359,50,150);
verifyEqual(testCase,v,zeros(size(v)),'AbsTol',1e-12);
end
function testVectorOrientationIsPreserved(testCase)
theta=linspace(0,pi,7)';
omega=20*ones(1,7);
v=calculateVelocity(theta,omega,50,150);
verifySize(testCase,v,[7 1]);
end
