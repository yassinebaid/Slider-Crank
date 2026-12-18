function handles = drawMechanism(ax,params,results,index,options)
%DRAWMECHANISM Create persistent graphics for an inline slider-crank.
%   Graphics use millimetres. OPTIONS fields: trail and overlay (logical).
if nargin < 5 || isempty(options)
    options = struct('trail',true,'overlay',false);
end
index = max(1,min(numel(results.time),round(index)));
% Keep all components in the axes; otherwise a later line/plot call may
% replace and delete graphics objects created earlier on this UIAxes.
cla(ax);
hold(ax,'on');
handles = struct();
handles.ax = ax;
handles.guide = line(ax,[0 1],[0 0],'Color',[0.50 0.58 0.68],'LineWidth',5);
handles.guideEdge = line(ax,[0 1],[0 0],'Color',[0.14 0.18 0.23],'LineWidth',1.2);
handles.crank = line(ax,[0 0],[0 0],'Color',[0.12 0.72 0.95],'LineWidth',6);
handles.rod = line(ax,[0 0],[0 0],'Color',[0.98 0.64 0.20],'LineWidth',7);
handles.center = plot(ax,0,0,'o','MarkerSize',12,'MarkerFaceColor',[0.95 0.75 0.16],'MarkerEdgeColor','w');
handles.crankPin = plot(ax,0,0,'o','MarkerSize',10,'MarkerFaceColor',[0.94 0.34 0.32],'MarkerEdgeColor','w');
handles.sliderPin = plot(ax,0,0,'o','MarkerSize',9,'MarkerFaceColor',[0.94 0.34 0.32],'MarkerEdgeColor','w');
handles.slider = patch(ax,nan,nan,[0.45 0.72 0.95],'EdgeColor','w','LineWidth',1.2);
handles.motionArrow = quiver(ax,0,0,1,0,0,'Color',[0.36 0.88 0.56],'LineWidth',2,'MaxHeadSize',1.6);
handles.angleArc = line(ax,nan,nan,'Color',[0.82 0.45 0.95],'LineWidth',2);
handles.trail = line(ax,nan,nan,'Color',[0.45 0.87 0.93],'LineStyle',':','LineWidth',1.4);
handles.crankLabel = text(ax,0,0,'','Color','w','FontWeight','bold','HorizontalAlignment','center');
handles.rodLabel = text(ax,0,0,'','Color','w','FontWeight','bold','HorizontalAlignment','center');
handles.angleLabel = text(ax,0,0,'','Color','w','FontWeight','bold');
handles.overlayCrank = gobjects(1,4);
handles.overlayRod = gobjects(1,4);
for k = 1:4
    handles.overlayCrank(k) = line(ax,nan,nan,'Color',[0.58 0.63 0.71],'LineStyle','--','LineWidth',1.1);
    handles.overlayRod(k) = line(ax,nan,nan,'Color',[0.58 0.63 0.71],'LineStyle',':','LineWidth',1.1);
end
r = params.r;
xRange = [min([0,results.position])-0.55*params.L, max(results.position)+0.55*r];
yRange = 1.6*r;
handles.guide.XData = xRange; handles.guideEdge.XData = xRange;
handles.guide.YData = [0 0]; handles.guideEdge.YData = [0 0];
xlim(ax,xRange); ylim(ax,[-yRange yRange]); axis(ax,'equal');
grid(ax,'on'); ax.Color = [0.10 0.13 0.18]; ax.XColor=[0.83 0.88 0.94]; ax.YColor=ax.XColor;
ax.GridColor=[0.38 0.45 0.54]; ax.GridAlpha=0.25;
xlabel(ax,'X (mm)'); ylabel(ax,'Y (mm)'); title(ax,'Inline Slider-Crank Mechanism','Color','w');
if options.trail, handles.trail.Visible='on'; else, handles.trail.Visible='off'; end
for k = 1:4
    if options.overlay
        handles.overlayCrank(k).Visible='on';
        handles.overlayRod(k).Visible='on';
    else
        handles.overlayCrank(k).Visible='off';
        handles.overlayRod(k).Visible='off';
    end
end
handles = updateMechanism(handles,results,index,options);
hold(ax,'off');
end
