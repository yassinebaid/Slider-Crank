function handles = updatePumpApplication(handles,results,index)
%UPDATEPUMPAPPLICATION Synchronize qualitative pump state to slider motion.
index=max(1,min(numel(results.time),double(index)));
p=results.params; r=p.r; L=p.L;
theta=sampleSimulationResult(results,'theta',index);
xB=calculatePosition(theta,r,L);
xMax=L+r; xHead=xMax+0.55*L; xLeft=L-r-0.55*L; y=0.35*r; width=0.12*r;
[xA,yA]=calculateCrankPin(theta,r);
set(handles.crank,'XData',[0 xA],'YData',[0 yA]);
set(handles.rod,'XData',[xA xB],'YData',[yA 0]);
set(handles.center,'XData',0,'YData',0);
set(handles.crankPin,'XData',xA,'YData',yA);
set(handles.sliderPin,'XData',xB,'YData',0);
set(handles.chamber,'XData',[xB xHead xHead xB],'YData',[-y -y y y]);
set(handles.piston,'XData',[xB-width xB+width xB+width xB-width], ...
    'YData',[-1.2*y -1.2*y 1.2*y 1.2*y]);
ind=calculatePumpIndicators(results,index);
if strcmp(ind.phase,'Suction')
    handles.chamber.FaceColor=[0.08 0.55 0.92];
    handles.inletValve.FaceColor=[0.22 0.92 0.52]; handles.outletValve.FaceColor=[0.48 0.50 0.55];
    set(handles.inletArrow,'XData',xHead-0.25*L,'YData',2.15*y,'UData',0,'VData',-0.5*y,'Visible','on');
    set(handles.outletArrow,'Visible','off');
elseif strcmp(ind.phase,'Delivery')
    handles.chamber.FaceColor=[0.93 0.55 0.20];
    handles.inletValve.FaceColor=[0.48 0.50 0.55]; handles.outletValve.FaceColor=[0.22 0.92 0.52];
    set(handles.outletArrow,'XData',xHead-0.05*L,'YData',-1.8*y,'UData',0,'VData',-0.55*y,'Visible','on');
    set(handles.inletArrow,'Visible','off');
else
    handles.chamber.FaceColor=[0.50 0.58 0.68];
    handles.inletValve.FaceColor=[0.48 0.50 0.55];
    handles.outletValve.FaceColor=[0.48 0.50 0.55];
    set(handles.inletArrow,'Visible','off');
    set(handles.outletArrow,'Visible','off');
end
set(handles.pumpText,'String',sprintf('%s stroke | inlet %s | outlet %s\nSlider %.2f mm | Stroke %.2f mm', ...
    ind.phase,lower(ind.inletValve),lower(ind.outletValve),ind.sliderPosition_mm,ind.stroke_mm));
end
