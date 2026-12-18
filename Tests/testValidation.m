function tests=testValidation
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Validation'));
end
function testDefaultsAccepted(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',0,'alpha',0,'duration',0.2,'sampleRate',100);
verifyEqual(testCase,validateInputs(p),p);
end
function testRodMustExceedCrank(testCase)
p=struct('r',50,'L',50,'RPM',300,'initialAngle',0,'alpha',0,'duration',0.2,'sampleRate',100);
verifyError(testCase,@()validateInputs(p),'SliderCrank:InvalidRodLength');
end
function testSpeedMustBePositive(testCase)
p=struct('r',50,'L',150,'RPM',0,'initialAngle',0,'alpha',0,'duration',0.2,'sampleRate',100);
verifyError(testCase,@()validateInputs(p),'SliderCrank:InvalidRPM');
end
function testDurationMustBePositive(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',0,'alpha',0,'duration',0,'sampleRate',100);
verifyError(testCase,@()validateInputs(p),'SliderCrank:InvalidDuration');
end
function testSampleBudget(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',0,'alpha',0,'duration',2,'sampleRate',1e6);
verifyError(testCase,@()validateInputs(p),'SliderCrank:TooManySamples');
end
function testAngularAccelerationMustBeFinite(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',0,'alpha',NaN,'duration',0.2,'sampleRate',100);
verifyError(testCase,@()validateInputs(p),'SliderCrank:InvalidParameterValue');
end
function testInitialAngleMustBeFinite(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',Inf,'alpha',0,'duration',0.2,'sampleRate',100);
verifyError(testCase,@()validateInputs(p),'SliderCrank:InvalidParameterValue');
end
