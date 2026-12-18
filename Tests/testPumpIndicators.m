function tests=testPumpIndicators
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'Backend','Kinematics'), ...
    fullfile(root,'Backend','Geometry'),fullfile(root,'Backend','Validation'), ...
    fullfile(root,'Analysis'),fullfile(root,'Applications','ReciprocatingPump'));
end

function testSuctionAndDeliveryDeadCenters(testCase)
p=struct('r',50,'L',150,'RPM',300,'initialAngle',0,'alpha',0,'duration',0.2,'sampleRate',100);
results=calculateSimulation(p);
suction=calculatePumpIndicators(results,1);
delivery=calculatePumpIndicators(results,11);
verifyEqual(testCase,suction.phase,'Suction');
verifyEqual(testCase,suction.inletValve,'Open');
verifyEqual(testCase,suction.outletValve,'Closed');
verifyEqual(testCase,delivery.phase,'Delivery');
verifyEqual(testCase,delivery.inletValve,'Closed');
verifyEqual(testCase,delivery.outletValve,'Open');
end
