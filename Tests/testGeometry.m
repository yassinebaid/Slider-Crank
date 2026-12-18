function tests=testGeometry
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Geometry'),fullfile(root,'Backend','Kinematics'));
end
function testCrankPinRadius(testCase)
theta=linspace(0,2*pi,91);
[x,y]=calculateCrankPin(theta,50);
verifyEqual(testCase,hypot(x,y),50*ones(size(theta)),'AbsTol',1e-12);
end
function testConnectingRodLength(testCase)
theta=linspace(0,2*pi,91); r=50; L=150;
[xA,yA]=calculateCrankPin(theta,r);
xB=calculatePosition(theta,r,L);
verifyEqual(testCase,hypot(xB-xA,-yA),L*ones(size(theta)),'AbsTol',1e-10);
end
function testStroke(testCase)
verifyEqual(testCase,calculateStroke(50),100,'AbsTol',eps);
end
