function checkEmeraldStudio
%CHECKEMERALDSTUDIO Smoke check navigation, Sculta view and live readouts.
app=launchMotionStudio;
cleanup=onCleanup(@()closeStudio(app)); %#ok<NASGU>
press('02  ANALYSIS DASHBOARD');
press('COMPARE PARAMETERS');
press('01  SIMULATION');
press('Open Sculta 3D View');
f=findall(groot,'Type','figure','Name','Slider-Crank | Sculta 3D');
assert(numel(f)==1,'Expected one Sculta figure.');
press('Step +');
controls=findall(f,'Style','text');
assert(~isempty(controls),'Expected a 3D telemetry control.');
strings=get(controls,'String');
assert(any(contains(string(strings),'Sampling')),'Expected updated 3D telemetry.');
label=findall(groot,'Text','Crank radius (mm)');
assert(numel(label)==1,'Expected the crank radius label.');
fields=findall(label.Parent);
radius=[];
for k=1:numel(fields)
    if isprop(fields(k),'Value') && isequal(fields(k).Value,50)
        radius=fields(k); break
    end
end
assert(~isempty(radius),'Expected the crank radius field.');
radius.Value=60;
press('Apply Parameters');
press('RUN SIMULATION');
press('Pause');
f=findall(groot,'Type','figure','Name','Slider-Crank | Sculta 3D');
assert(numel(f)==1,'Expected rebuilt 3D figure.');
controls=findall(f,'Style','text');
assert(any(contains(string(get(controls,'String')),'r 60.00 mm')),'Expected updated radius in 3D.');
disp('EMERALD_NAV_3D_OK');
end

function press(label)
b=findall(groot,'Text',label);
assert(numel(b)==1,'Expected one button named %s, found %d.',label,numel(b));
cb=b.ButtonPushedFcn;
cb(b,[]);
end

function closeStudio(app)
if ~isempty(app) && isvalid(app), delete(app); end
end
