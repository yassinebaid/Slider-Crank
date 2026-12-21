function indicator = plotMotionGraphs(ax,results,graphIndex)
%PLOTMOTIONGRAPHS Draw one of the thirteen supported motion graphs.
%   Graph index: 1-3 time histories; 4-6 versus crank angle; 7 pin path;
%   8 rod angle; 9-13 crank-pin and rod velocity/acceleration quantities.
legend(ax,'off');
cla(ax);
ax.ColorOrder=[0.10 0.72 0.96;0.98 0.62 0.22;0.25 0.82 0.58];
ax.LineWidth=0.9;
switch graphIndex
    case 1
        plot(ax,results.time,results.position,'LineWidth',1.8); xlabel(ax,'Time (s)'); ylabel(ax,'Slider position (mm)'); title(ax,'Position vs Time');
    case 2
        plot(ax,results.time,results.velocity,'LineWidth',1.8); xlabel(ax,'Time (s)'); ylabel(ax,'Slider velocity (mm/s)'); title(ax,'Velocity vs Time');
    case 3
        plot(ax,results.time,results.acceleration,'LineWidth',1.8); xlabel(ax,'Time (s)'); ylabel(ax,'Slider acceleration (mm/s^2)'); title(ax,'Acceleration vs Time');
    case 4
        plot(ax,rad2deg(results.theta),results.position,'LineWidth',1.8); xlabel(ax,'Crank angle (deg)'); ylabel(ax,'Slider position (mm)'); title(ax,'Position vs Crank Angle');
    case 5
        plot(ax,rad2deg(results.theta),results.velocity,'LineWidth',1.8); xlabel(ax,'Crank angle (deg)'); ylabel(ax,'Slider velocity (mm/s)'); title(ax,'Velocity vs Crank Angle');
    case 6
        plot(ax,rad2deg(results.theta),results.acceleration,'LineWidth',1.8); xlabel(ax,'Crank angle (deg)'); ylabel(ax,'Slider acceleration (mm/s^2)'); title(ax,'Acceleration vs Crank Angle');
    case 7
        plot(ax,results.crankPinX,results.crankPinY,'LineWidth',1.8); hold(ax,'on'); plot(ax,0,0,'ko','MarkerFaceColor',[0.95 0.65 0.12]); hold(ax,'off'); axis(ax,'equal'); xlabel(ax,'X (mm)'); ylabel(ax,'Y (mm)'); title(ax,'Crank Pin Trajectory');
    case 8
        plot(ax,results.time,rad2deg(results.rodAngle),'LineWidth',1.8); xlabel(ax,'Time (s)'); ylabel(ax,'Rod angle (deg)'); title(ax,'Connecting Rod Angle vs Time');
    case 9
        plot(ax,results.time,results.crankPinVelocityX,'LineWidth',1.7); hold(ax,'on');
        plot(ax,results.time,results.crankPinVelocityY,'LineWidth',1.7); hold(ax,'off');
        xlabel(ax,'Time (s)'); ylabel(ax,'Velocity (mm/s)'); title(ax,'Crank Pin Velocity Components');
        legend(ax,{'Vx','Vy'},'Location','best','Color',StudioTheme.Panel,'TextColor',StudioTheme.Text);
    case 10
        plot(ax,results.time,results.crankPinSpeed,'LineWidth',1.8);
        xlabel(ax,'Time (s)'); ylabel(ax,'Speed (mm/s)'); title(ax,'Crank Pin Speed');
    case 11
        plot(ax,results.time,results.crankPinAccelerationX,'LineWidth',1.7); hold(ax,'on');
        plot(ax,results.time,results.crankPinAccelerationY,'LineWidth',1.7); hold(ax,'off');
        xlabel(ax,'Time (s)'); ylabel(ax,'Acceleration (mm/s^2)'); title(ax,'Crank Pin Acceleration Components');
        legend(ax,{'Ax','Ay'},'Location','best','Color',StudioTheme.Panel,'TextColor',StudioTheme.Text);
    case 12
        plot(ax,results.time,results.rodAngularVelocity,'LineWidth',1.8);
        xlabel(ax,'Time (s)'); ylabel(ax,'Angular velocity (rad/s)'); title(ax,'Connecting Rod Angular Velocity');
    case 13
        plot(ax,results.time,results.rodCenterSpeed,'LineWidth',1.8);
        xlabel(ax,'Time (s)'); ylabel(ax,'Speed (mm/s)'); title(ax,'Connecting Rod Center Speed');
    otherwise
        error('SliderCrank:InvalidGraphIndex','graphIndex must be an integer from 1 to 13.');
end
grid(ax,'on');
limits=ylim(ax);
scale=max(1,max(abs(limits)));
if diff(limits)<=1e-6*scale
    center=mean(limits);
    pad=max(0.05*abs(center),1);
    ylim(ax,[center-pad center+pad]);
end
indicator=initializeMotionGraphIndicator(ax,results,graphIndex);
end
