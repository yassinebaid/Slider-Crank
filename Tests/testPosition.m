function tests=testPosition
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Kinematics'),fullfile(root,'Backend','Geometry'));
end
function testBaselineDeadCenterPositions(testCase)
theta=deg2rad([0 90 180 270 360]);
actual=calculatePosition(theta,50,150);
expected=[200 sqrt(20000) 100 sqrt(20000) 200];
verifyEqual(testCase,actual,expected,'AbsTol',1e-9);
end
function testScalarAndVectorInputs(testCase)
verifyEqual(testCase,calculatePosition(0,50,150),200,'AbsTol',1e-12);
v=calculatePosition([0 pi],50,150);
verifySize(testCase,v,[1 2]);
end
function testInvalidGeometryRejected(testCase)
verifyError(testCase,@()calculatePosition(0,50,50),'SliderCrank:InvalidRodLength');
end
