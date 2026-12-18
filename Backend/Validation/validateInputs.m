function params = validateInputs(params)
%VALIDATEINPUTS Validate slider-crank simulation parameters.
%   PARAMS requires r, L, RPM, initialAngle (degrees), alpha (rad/s^2),
%   duration (s), and sampleRate (samples/s). Lengths are in mm.
required = {'r','L','RPM','initialAngle','alpha','duration','sampleRate'};
if ~isstruct(params) || ~isscalar(params)
    error('SliderCrank:InvalidParameters','params must be a scalar structure.');
end
for k = 1:numel(required)
    if ~isfield(params,required{k})
        error('SliderCrank:MissingParameter','Missing params.%s.',required{k});
    end
end
for k = 1:numel(required)
    name = required{k};
    value = params.(name);
    if ~isnumeric(value) || ~isreal(value) || ~isscalar(value) || ~all(isfinite(value(:)))
        error('SliderCrank:InvalidParameterValue', ...
            'params.%s must be a finite real numeric scalar.',name);
    end
end
for k = 1:numel(required)
    params.(required{k}) = double(params.(required{k}));
end
if params.r <= 0
    error('SliderCrank:InvalidCrankRadius','Crank radius r must be positive.');
end
if params.L <= params.r
    error('SliderCrank:InvalidRodLength', ...
        ['Invalid geometry: L = %.4g mm must be greater than r = %.4g mm. ' ...
         'Enter both length values before pressing Run; for example, r = 80 mm and L = 200 mm.'], ...
        params.L,params.r);
end
if params.RPM <= 0
    error('SliderCrank:InvalidRPM','RPM must be positive.');
end
if params.duration <= 0
    error('SliderCrank:InvalidDuration','Simulation duration must be positive.');
end
if params.sampleRate <= 0
    error('SliderCrank:InvalidSampleRate','Sample rate must be positive.');
end
if params.duration * params.sampleRate > 1e6
    error('SliderCrank:TooManySamples','Duration times sample rate must not exceed 1,000,000 samples.');
end
end
