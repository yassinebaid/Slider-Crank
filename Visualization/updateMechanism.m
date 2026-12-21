function handles = updateMechanism(handles,results,index,options)
%UPDATEMECHANISM Update existing mechanism graphics without recreating them.
if nargin < 4 || isempty(options)
    options = struct('trail',true,'overlay',false);
end
index = max(1,min(numel(results.time),double(index)));
p=results.params;
theta=sampleSimulationResult(results,'theta',index);
omega=sampleSimulationResult(results,'omega',index);
alpha=sampleSimulationResult(results,'alpha',index);
[xA,yA]=calculateCrankPin(theta,p.r);
xB=calculatePosition(theta,p.r,p.L); yB=0;
v=calculateVelocity(theta,omega,p.r,p.L);
a=calculateAcceleration(theta,omega,alpha,p.r,p.L);
set(handles.crank,'XData',[0 xA],'YData',[0 yA]);
set(handles.rod,'XData',[xA xB],'YData',[yA yB]);
set(handles.center,'XData',0,'YData',0);
set(handles.crankPin,'XData',xA,'YData',yA);
set(handles.sliderPin,'XData',xB,'YData',yB);
w=0.34*results.params.r; h=0.24*results.params.r;
set(handles.slider,'XData',[xB-w xB+w xB+w xB-w],'YData',[-h -h h h]);
direction=sign(v);
if direction==0, direction=sign(a); end
set(handles.motionArrow,'XData',xB,'YData',0,'UData',direction*0.55*results.params.r,'VData',0);
thetaArc=mod(theta,2*pi);
a=linspace(0,thetaArc,max(2,ceil(24*thetaArc/(2*pi))+1));
set(handles.angleArc,'XData',0.55*results.params.r*cos(a),'YData',0.55*results.params.r*sin(a));
set(handles.crankLabel,'Position',[0.5*xA,0.5*yA+0.15*results.params.r,0], ...
    'String',sprintf('r = %.1f mm',results.params.r));
set(handles.rodLabel,'Position',[0.5*(xA+xB),0.5*(yA+yB)+0.12*results.params.r,0], ...
    'String',sprintf('L = %.1f mm',results.params.L));
set(handles.angleLabel,'Position',[0.06*results.params.L,0.8*results.params.r,0], ...
    'String',sprintf('\\theta = %.1f deg',mod(rad2deg(theta),360)));
if options.trail
    lastWhole=floor(index);
    trailX=results.crankPinX(1:lastWhole); trailY=results.crankPinY(1:lastWhole);
    if index>lastWhole
        [trailEndX,trailEndY]=calculateCrankPin(theta,p.r);
        trailX(end+1)=trailEndX; trailY(end+1)=trailEndY;
    end
    set(handles.trail,'XData',trailX,'YData',trailY,'Visible','on');
else
    set(handles.trail,'XData',nan,'YData',nan,'Visible','off');
end
for k=1:4
    if options.overlay
        theta=results.theta(1)+((k-1)*pi/2);
        [xo,yo]=calculateCrankPin(theta,results.params.r);
        xb=calculatePosition(theta,results.params.r,results.params.L);
        set(handles.overlayCrank(k),'XData',[0 xo],'YData',[0 yo],'Visible','on');
        set(handles.overlayRod(k),'XData',[xo xb],'YData',[yo 0],'Visible','on');
    else
        set(handles.overlayCrank(k),'Visible','off');
        set(handles.overlayRod(k),'Visible','off');
    end
end
end
