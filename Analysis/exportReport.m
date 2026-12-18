function exportReport(results,filePath)
%EXPORTREPORT Write a concise Markdown motion-analysis report.
%   Existing report files are never replaced.
if ~(ischar(filePath) || (isstring(filePath) && isscalar(filePath)))
    error('SliderCrank:InvalidReportPath','filePath must be a text scalar.');
end
filePath = char(filePath);
[~,~,ext] = fileparts(filePath);
if ~strcmpi(ext,'.md') && ~strcmpi(ext,'.txt')
    error('SliderCrank:InvalidReportPath','Report path must end in .md or .txt.');
end
if isfile(filePath)
    error('SliderCrank:ExportExists','The report already exists; choose another name.');
end
p = results.params;
s = results.summary;
fid = fopen(filePath,'w','n','UTF-8');
if fid < 0
    error('SliderCrank:ReportWriteFailed','Could not open the report destination.');
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid,'# Smart Slider-Crank Motion Studio Report\n\n');
fprintf(fid,'Generated: %s\n\n',char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid,'## Parameters\n\n- Crank radius: %.6g mm\n- Connecting rod: %.6g mm\n',p.r,p.L);
fprintf(fid,'- Initial speed: %.6g RPM\n- Initial angle: %.6g deg\n',p.RPM,p.initialAngle);
fprintf(fid,'- Angular acceleration: %.6g rad/s^2\n- Duration: %.6g s\n- Requested sample rate: %.6g Hz\n\n',p.alpha,p.duration,p.sampleRate);
fprintf(fid,'## Results\n\n- Theoretical stroke: %.6g mm\n- Sampled stroke: %.6g mm\n',s.theoreticalStroke,s.sampledStroke);
fprintf(fid,'- Sampled position range: %.6g to %.6g mm\n',s.minPosition,s.maxPosition);
fprintf(fid,'- Maximum absolute slider velocity: %.6g mm/s\n',s.maxAbsoluteVelocity);
fprintf(fid,'- Maximum absolute slider acceleration: %.6g mm/s^2\n',s.maxAbsoluteAcceleration);
fprintf(fid,'- Maximum positive/negative slider velocity: %.6g / %.6g mm/s at %.6g / %.6g deg\n', ...
    s.maxPositiveVelocity,s.maxNegativeVelocity,s.maxPositiveVelocityAngleDegrees,s.maxNegativeVelocityAngleDegrees);
fprintf(fid,'- Maximum positive/negative slider acceleration: %.6g / %.6g mm/s^2 at %.6g / %.6g deg\n', ...
    s.maxPositiveAcceleration,s.maxNegativeAcceleration, ...
    s.maxPositiveAccelerationAngleDegrees,s.maxNegativeAccelerationAngleDegrees);
fprintf(fid,'- Nominal cycle duration at initial RPM: %.6g s\n',s.nominalCycleDuration);
fprintf(fid,'\nCycle duration is exact only for constant RPM. This is a kinematic model; it does not predict forces, pressure, flow losses, or pump efficiency.\n');
clear cleanup
end
