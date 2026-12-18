function value = sampleSimulationResult(results,field,index)
%SAMPLESIMULATIONRESULT Linearly sample a history at a fractional frame index.
%   INDEX may lie between 1 and numel(results.time). Scalar output is used
%   by real-time rendering to interpolate the precomputed simulation.
if ~isfield(results,field)
    error('SliderCrank:MissingResultField','results has no field named %s.',field);
end
n=numel(results.time);
index=max(1,min(n,double(index)));
value=interp1(1:n,results.(field),index,'linear');
end
