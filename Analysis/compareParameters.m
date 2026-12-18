function comparison = compareParameters(baseParams,parameterName,changedValue)
%COMPAREPARAMETERS Compare a baseline with one changed simulation parameter.
%   PARAMETERNAME is 'r', 'L', or 'RPM'; CHANGEDVALUE uses mm or RPM.
baseParams = validateInputs(baseParams);
if isstring(parameterName) && isscalar(parameterName)
    parameterName = char(parameterName);
end
if ~ischar(parameterName) || ~any(strcmp(parameterName,{'r','L','RPM'}))
    error('SliderCrank:InvalidComparisonParameter','Compare r, L, or RPM.');
end
validateattributes(changedValue,{'numeric'},{'real','finite','positive','scalar'});
changedParams = baseParams;
changedParams.(parameterName) = changedValue;
changedParams = validateInputs(changedParams);
comparison = struct();
comparison.parameterName = parameterName;
comparison.baseParams = baseParams;
comparison.changedParams = changedParams;
comparison.baseline = calculateSimulation(baseParams);
comparison.changed = calculateSimulation(changedParams);
s1 = comparison.baseline.summary;
s2 = comparison.changed.summary;
comparison.summaryTable = table( ...
    [s1.maxPosition;s2.maxPosition], ...
    [s1.sampledStroke;s2.sampledStroke], ...
    [s1.maxAbsoluteVelocity;s2.maxAbsoluteVelocity], ...
    [s1.maxAbsoluteAcceleration;s2.maxAbsoluteAcceleration], ...
    'VariableNames',{'MaxPosition_mm','SampledStroke_mm','MaxAbsVelocity_mm_s','MaxAbsAcceleration_mm_s2'}, ...
    'RowNames',{'Baseline','Changed'});
end
