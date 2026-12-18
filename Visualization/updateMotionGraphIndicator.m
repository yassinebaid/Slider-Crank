function indicator = updateMotionGraphIndicator(ax,results,index,graphIndex,indicator)
%UPDATEMOTIONGRAPHINDICATOR Move graph cursor and markers with animation.
[x,y]=motionGraphSample(results,index,graphIndex);
if graphIndex~=7 && isgraphics(indicator.Cursor)
    set(indicator.Cursor,'XData',[x x],'YData',ylim(ax));
end
for j=1:numel(indicator.Points)
    set(indicator.Points(j),'XData',x,'YData',y(j));
end
[historyX,historyY]=motionGraphHistory(results,graphIndex);
lastWhole=floor(index);
if lastWhole>1500
    sampleIndex=unique(round(linspace(1,lastWhole,1499)));
else
    sampleIndex=1:lastWhole;
end
traceX=historyX(sampleIndex);
traceY=historyY(sampleIndex,:);
if index>lastWhole
    traceX(end+1,1)=x;
    traceY(end+1,:)=y;
end
for j=1:numel(indicator.Trace)
    set(indicator.Trace(j),'XData',traceX,'YData',traceY(:,j));
end
end
