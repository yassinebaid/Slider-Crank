function tests=testAcceleration
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Kinematics'));
end
function testAccelerationAgainstVelocityDerivative(testCase)
r=50; L=150; omega=31.4159265359; alpha=0;
theta=linspace(0,2*pi,41); h=1e-5;
numeric=omega.*(calculateVelocity(theta+h,omega,r,L)-calculateVelocity(theta-h,omega,r,L))./(2*h);
analytic=calculateAcceleration(theta,omega,alpha,r,L);
verifyEqual(testCase,analytic,numeric,'RelTol',2e-7,'AbsTol',3e-4);
end
function testAngularAccelerationTerm(testCase)
r=50; L=150; theta=0.7; omega=18; alpha=4; h=1e-5;
thetaPlus=theta+omega*h+0.5*alpha*h^2;
thetaMinus=theta-omega*h+0.5*alpha*h^2;
wPlus=omega+alpha*h; wMinus=omega-alpha*h;
numeric=(calculateVelocity(thetaPlus,wPlus,r,L)-calculateVelocity(thetaMinus,wMinus,r,L))/(2*h);
analytic=calculateAcceleration(theta,omega,alpha,r,L);
verifyEqual(testCase,analytic,numeric,'RelTol',2e-7,'AbsTol',3e-4);
end
function testVectorOrientationIsPreserved(testCase)
theta=linspace(0,pi,7)';
omega=20*ones(1,7);
alpha=2*ones(1,7);
a=calculateAcceleration(theta,omega,alpha,50,150);
verifySize(testCase,a,[7 1]);
end
