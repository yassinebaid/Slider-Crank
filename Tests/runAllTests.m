function results=runAllTests()
%RUNALLTESTS Run the project test suite in MATLAB.
root=fileparts(fileparts(mfilename('fullpath')));
folders={fullfile(root,'Backend','Kinematics'),fullfile(root,'Backend','Geometry'), ...
    fullfile(root,'Backend','Validation'),fullfile(root,'Analysis')};
for k=1:numel(folders), addpath(folders{k}); end
results=runtests(fullfile(root,'Tests'));
fprintf('Executed %d test cases. Review the returned TestResult array for failures.\n',numel(results));
end
