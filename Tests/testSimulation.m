function tests=testSimulation
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Kinematics'),fullfile(root,'Backend','Geometry'), ...
    fullfile(root,'Backend','Validation'),fullfile(root,'Analysis'));
end
function testBaselineResults(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',0,'alpha',0,'duration',0.2,'sampleRate',100);
r=calculateSimulation(p);
verifyEqual(testCase,r.omega(1),31.4159265359,'AbsTol',1e-9);
verifyEqual(testCase,r.position([1 6 11 16 21]),[200 sqrt(20000) 100 sqrt(20000) 200],'AbsTol',1e-9);
verifyEqual(testCase,r.stroke,100,'AbsTol',eps);
verifyEqual(testCase,r.summary.nominalCycleDuration,0.2,'AbsTol',1e-12);
verifyTrue(testCase,all(isfinite(r.acceleration)));
end
function testUnifiedResultShape(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',13,'alpha',5,'duration',0.2,'sampleRate',100);
r=calculateSimulation(p);
verifySize(testCase,r.position,size(r.time));
verifySize(testCase,r.crankPinX,size(r.time));
verifyEqual(testCase,r.alpha,5*ones(size(r.time)));
end
