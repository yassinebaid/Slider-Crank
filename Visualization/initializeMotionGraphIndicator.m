function indicator = initializeMotionGraphIndicator(ax,results,graphIndex)
%INITIALIZEMOTIONGRAPHINDICATOR Add a moving cursor and data point(s).
[x,y]=motionGraphSample(results,1,graphIndex);
held=ishold(ax);
hold(ax,'on');
indicator=struct('Cursor',[],'Points',gobjects(1,numel(y)));
if graphIndex~=7
    limits=ylim(ax);
    indicator.Cursor=line(ax,[x x],limits,'Color',[1.00 0.35 0.34], ...
        'LineStyle','--','LineWidth',1.1,'HitTest','off','Clipping','on');
    hideFromLegend(indicator.Cursor);
end
colors=[1.00 0.35 0.34;0.98 0.72 0.25];
for j=1:numel(y)
    indicator.Points(j)=line(ax,x,y(j),'LineStyle','none','Marker','o', ...
        'MarkerSize',7,'MarkerFaceColor',colors(j,:),'MarkerEdgeColor','w', ...
        'HitTest','off','Clipping','on');
    hideFromLegend(indicator.Points(j));
end
indicator.Trace=gobjects(1,numel(y));
traceColors=[0.23 0.92 0.67;1.00 0.72 0.27];
for j=1:numel(y)
    indicator.Trace(j)=line(ax,nan,nan,'Color',traceColors(j,:), ...
        'LineWidth',2.6,'HitTest','off','Clipping','on');
    hideFromLegend(indicator.Trace(j));
end
if ~held, hold(ax,'off'); end
end

function hideFromLegend(h)
% Keep moving cursors/markers out of a plotted series legend.
try
    h.Annotation.LegendInformation.IconDisplayStyle='off';
catch
    h.HandleVisibility='off';
end
end
