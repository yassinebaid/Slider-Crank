function handles = drawPumpApplication(ax,results,index)
%DRAWPUMPAPPLICATION Draw a conceptual reciprocating-pump schematic.
%   The pump view is synchronized to slider kinematics; fluid behavior is
%   qualitative and does not model pressure or actual volumetric flow.
p=results.params;
xMin=p.L-p.r; xMax=p.L+p.r; xHead=xMax+0.55*p.L; xLeft=xMin-0.55*p.L;
y=0.35*p.r;
cla(ax); hold(ax,'on');
handles.ax=ax;
handles.cylinderTop=line(ax,[xLeft xHead],[y y],'Color',[0.78 0.84 0.92],'LineWidth',5);
handles.cylinderBottom=line(ax,[xLeft xHead],[-y -y],'Color',[0.78 0.84 0.92],'LineWidth',5);
handles.head=line(ax,[xHead xHead],[-y y],'Color',[0.78 0.84 0.92],'LineWidth',6);
handles.crank=line(ax,[0 0],[0 0],'Color',[0.12 0.72 0.95],'LineWidth',5);
handles.rod=line(ax,[0 0],[0 0],'Color',[0.98 0.64 0.20],'LineWidth',6);
handles.center=plot(ax,0,0,'o','MarkerSize',10,'MarkerFaceColor',[0.95 0.75 0.16],'MarkerEdgeColor','w');
handles.crankPin=plot(ax,0,0,'o','MarkerSize',8,'MarkerFaceColor',[0.94 0.34 0.32],'MarkerEdgeColor','w');
handles.chamber=patch(ax,[xMin xHead xHead xMin],[-y -y y y],[0.12 0.48 0.83], ...
    'FaceAlpha',0.33,'EdgeColor','none');
handles.piston=patch(ax,nan,nan,[0.63 0.72 0.82],'EdgeColor','w','LineWidth',1.5);
handles.sliderPin=plot(ax,0,0,'o','MarkerSize',8,'MarkerFaceColor',[0.94 0.34 0.32],'MarkerEdgeColor','w');
handles.inletPipe=line(ax,[xHead-0.25*p.L xHead-0.25*p.L],[1.2*y 2.5*y],'Color',[0.25 0.70 0.95],'LineWidth',5);
handles.outletPipe=line(ax,[xHead-0.05*p.L xHead-0.05*p.L],[-1.2*y -2.5*y],'Color',[0.25 0.70 0.95],'LineWidth',5);
inletX=xHead-0.25*p.L; outletX=xHead-0.05*p.L;
handles.inletValve=patch(ax,[inletX-0.08*p.L inletX+0.08*p.L inletX], ...
    [1.55*y 1.55*y 1.3*y],[0.25 0.85 0.48],'EdgeColor','w');
handles.outletValve=patch(ax,[outletX-0.08*p.L outletX+0.08*p.L outletX], ...
    [-1.55*y -1.55*y -1.3*y],[0.92 0.38 0.34],'EdgeColor','w');
handles.inletArrow=quiver(ax,0,2.15*y,0,-0.5*y,0,'Color',[0.15 0.95 0.75],'LineWidth',2,'MaxHeadSize',2);
handles.outletArrow=quiver(ax,0,-1.8*y,0,-0.55*y,0,'Color',[0.15 0.95 0.75],'LineWidth',2,'MaxHeadSize',2);
handles.pumpText=text(ax,xLeft,3.1*y,'','Color','w','FontWeight','bold');
handles.labels=text(ax,xHead-0.32*p.L,2.7*y,'INLET','Color','w','HorizontalAlignment','center');
text(ax,xHead-0.1*p.L,-2.9*y,'OUTLET','Color','w','HorizontalAlignment','center');
text(ax,xLeft,1.45*y,'Cylinder / chamber','Color',[0.85 0.89 0.94]);
text(ax,0.05*p.L,0.78*y,'Crank','Color',[0.48 0.83 0.98]);
text(ax,0.55*p.L,1.02*y,'Connecting rod','Color',[1.00 0.72 0.35]);
xlim(ax,[xLeft-0.15*p.L xHead+0.2*p.L]); ylim(ax,[-3.2*y 3.6*y]);
axis(ax,'equal'); grid(ax,'on'); ax.Color=StudioTheme.Axes; ax.XColor=StudioTheme.Text; ax.YColor=ax.XColor;
ax.GridColor=StudioTheme.Grid; ax.GridAlpha=0.35;
xlabel(ax,'Conceptual pump axis (mm)'); ylabel(ax,'Schematic height (mm)');
title(ax,'Kinematic Reciprocating Pump Demonstration','Color','w');
hold(ax,'off');
handles=updatePumpApplication(handles,results,index);
end
