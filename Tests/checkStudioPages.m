function checkStudioPages
%CHECKSTUDIOPAGES Verify visible pages and export screenshots for review.
app=launchMotionStudio;
cleanup=onCleanup(@()delete(app)); %#ok<NASGU>
fig=findall(groot,'Name','Smart Slider-Crank Motion Studio');
assert(numel(fig)==1,'Expected one studio window.');
pages={'StudioSimulationPage','StudioAnalysisPage','StudioApplicationPage'};
press('02  ANALYSIS DASHBOARD');
drawnow; pause(0.5); drawnow
checkVisible(pages,2);
exportapp(fig,fullfile(pwd,'Exports','navigation-analysis.png'));
press('COMPARE PARAMETERS');
drawnow; pause(0.5); drawnow
checkVisible({'StudioAnalysisSection1','StudioAnalysisSection2'},2);
exportapp(fig,fullfile(pwd,'Exports','navigation-compare.png'));
press('03  ENGINEERING APPLICATION');
drawnow; pause(0.5); drawnow
checkVisible(pages,3);
exportapp(fig,fullfile(pwd,'Exports','navigation-application.png'));
press('01  SIMULATION');
drawnow; pause(0.5); drawnow
checkVisible(pages,1);
press('Open Sculta 3D View');
view=findall(groot,'Type','figure','Name','Slider-Crank | Sculta 3D');
assert(numel(view)==1,'The 3D view did not open.');
assert(strcmp(view.Visible,'on'),'The 3D view is hidden.');
disp('STUDIO_PAGES_OK');
end

function checkVisible(tags,index)
for k=1:numel(tags)
    page=findall(groot,'Tag',tags{k});
    assert(numel(page)==1,'Expected page %s.',tags{k});
    expected='off';
    if k==index, expected='on'; end
    assert(strcmp(page.Visible,expected),'Unexpected visibility for %s.',tags{k});
end
end

function press(label)
b=findall(groot,'Text',label);
assert(numel(b)==1,'Expected button %s.',label);
cb=b.ButtonPushedFcn;
cb(b,[]);
end
