classdef MotionStudioApp < handle
    %MOTIONSTUDIOAPP Smart Slider-Crank Motion Studio desktop UI.
    %   Run launchMotionStudio to open this MATLAB R2024-compatible app.
    properties (Access=private)
        UIFigure
        Tabs
        SimulationTab
        AnalysisTab
        ApplicationTab
        Params
        Results = []
        Fields = struct()
        Timer = []
        TimerPeriod = 1/60
        CurrentFrame = 1
        PlaybackSpeed = 1
        IsClosing = false
        MainAxes
        PumpAxes
        MainGraphics = struct()
        PumpGraphics = struct()
        Timeline
        SpeedDropDown
        StatusLabel
        SummaryLabel
        AngleLabel
        PositionLabel
        VelocityLabel
        AccelerationLabel
        TimeLabel
        RPMLabel
        PumpStatusLabel
        TrailCheck
        OverlayCheck
        GraphLayout
        GraphAxes
        GraphIndicators = cell(1,13)
        GraphChecks = cell(1,13)
        GraphVisible = [true true true false false false false false false true false true true]
        GraphGroupDropDown
        ComparisonAxes
        ComparisonParameter
        ComparisonValue
        ComparisonDescription
        ComparisonTable
    end

    methods
        function app=MotionStudioApp()
            app.Params=app.defaultParameters();
            app.buildUI();
        end
        function delete(app)
            app.shutdown();
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end
    end

    methods (Access=private)
        function p=defaultParameters(~)
            p=struct('r',50,'L',150,'RPM',300,'initialAngle',0, ...
                'alpha',0,'duration',0.2,'sampleRate',100);
        end

        function buildUI(app)
            app.UIFigure=uifigure('Name','Smart Slider-Crank Motion Studio', ...
                'Position',[60 50 1450 900],'Color',[0.075 0.095 0.13]);
            app.UIFigure.CloseRequestFcn=@app.onClose;
            root=uigridlayout(app.UIFigure,[1 1]);
            root.Padding=[10 10 10 10];
            app.Tabs=uitabgroup(root);
            app.SimulationTab=uitab(app.Tabs,'Title','Simulation');
            app.AnalysisTab=uitab(app.Tabs,'Title','Analysis Dashboard');
            app.ApplicationTab=uitab(app.Tabs,'Title','Engineering Application');
            app.buildSimulation();
            app.buildAnalysis();
            app.buildPump();
            app.initializeDefaultSimulation();
        end

        function buildSimulation(app)
            page=uigridlayout(app.SimulationTab,[2 2]);
            page.RowHeight={50,'1x'}; page.ColumnWidth={350,'1x'};
            page.Padding=[12 10 12 12];
            title=uilabel(page,'Text','SMART SLIDER-CRANK MOTION STUDIO', ...
                'FontSize',19,'FontWeight','bold','FontColor',[0.40 0.82 0.98]);
            title.Layout.Row=1; title.Layout.Column=[1 2];
            panel=uipanel(page,'Title','Simulation Parameters','BackgroundColor',[0.12 0.15 0.20], ...
                'ForegroundColor',[0.86 0.90 0.95]);
            panel.Layout.Row=2; panel.Layout.Column=1;
            g=uigridlayout(panel,[21 2]);
            g.RowHeight=repmat({28},1,21); g.RowHeight{19}=60;
            g.ColumnWidth={'1x',100}; g.Padding=[8 8 8 8];
            keys={'r','L','RPM','initialAngle','alpha','duration','sampleRate'};
            labels={'Crank radius (mm)','Rod length (mm)','Speed (RPM)','Initial angle (deg)', ...
                'Angular accel (rad/s^2)','Duration (s)','Sample rate (Hz)'};
            for k=1:numel(keys)
                l=uilabel(g,'Text',labels{k},'FontColor',[0.86 0.90 0.95]);
                l.Layout.Row=k; l.Layout.Column=1;
                e=uieditfield(g,'numeric','Value',app.Params.(keys{k}), ...
                    'Limits',[-1e9 1e9],'FontColor',[1 1 1], ...
                    'BackgroundColor',[0.19 0.23 0.30]);
                e.Tooltip=sprintf('Enter %s, then press Run Simulation.',labels{k});
                if strcmp(keys{k},'r')
                    e.Tooltip='Crank radius in mm. Must remain smaller than connecting rod length L.';
                elseif strcmp(keys{k},'L')
                    e.Tooltip='Connecting rod length in mm. Must be greater than crank radius r.';
                end
                e.Layout.Row=k; e.Layout.Column=2;
                app.Fields.(keys{k})=e;
            end
            b=uibutton(g,'Text','Apply Parameters','BackgroundColor',[0.20 0.27 0.35], ...
                'FontColor','w','ButtonPushedFcn',@app.onApply);
            b.Layout.Row=8; b.Layout.Column=[1 2];
            b=uibutton(g,'Text','RUN SIMULATION','FontWeight','bold','FontSize',14, ...
                'BackgroundColor',[0.05 0.48 0.72],'FontColor','w','ButtonPushedFcn',@app.onRun);
            b.Layout.Row=9; b.Layout.Column=[1 2];
            b=uibutton(g,'Text','Reset Defaults','BackgroundColor',[0.20 0.27 0.35], ...
                'FontColor','w','ButtonPushedFcn',@app.onDefaults);
            b.Layout.Row=10; b.Layout.Column=[1 2];
            app.AngleLabel=uilabel(g,'Text','Crank angle: --','FontColor','w'); app.AngleLabel.Layout.Row=11; app.AngleLabel.Layout.Column=[1 2];
            app.PositionLabel=uilabel(g,'Text','Slider position: --','FontColor','w'); app.PositionLabel.Layout.Row=12; app.PositionLabel.Layout.Column=[1 2];
            app.VelocityLabel=uilabel(g,'Text','Slider velocity: --','FontColor','w'); app.VelocityLabel.Layout.Row=13; app.VelocityLabel.Layout.Column=[1 2];
            app.AccelerationLabel=uilabel(g,'Text','Slider acceleration: --','FontColor','w'); app.AccelerationLabel.Layout.Row=14; app.AccelerationLabel.Layout.Column=[1 2];
            app.TrailCheck=uicheckbox(g,'Text','Crank-pin motion trail','Value',true, ...
                'FontColor','w','ValueChangedFcn',@app.onVisualOption);
            app.TrailCheck.Layout.Row=15; app.TrailCheck.Layout.Column=[1 2];
            app.OverlayCheck=uicheckbox(g,'Text','Four-position overlay','Value',false, ...
                'FontColor','w','ValueChangedFcn',@app.onVisualOption);
            app.OverlayCheck.Layout.Row=16; app.OverlayCheck.Layout.Column=[1 2];
            app.TimeLabel=uilabel(g,'Text','Time: --','FontColor','w');
            app.TimeLabel.Layout.Row=17; app.TimeLabel.Layout.Column=[1 2];
            app.RPMLabel=uilabel(g,'Text','Input speed: --','FontColor','w');
            app.RPMLabel.Layout.Row=18; app.RPMLabel.Layout.Column=[1 2];
            help=uilabel(g,'Text','Enter both lengths before Run; L must exceed r. Run reads every box. At constant RPM, duration extends to complete turns.', ...
                'FontColor',[0.68 0.78 0.88],'WordWrap','on');
            help.Layout.Row=19; help.Layout.Column=[1 2];
            app.StatusLabel=uilabel(g,'Text','Ready. Press Run Simulation to start.', ...
                'FontColor',[0.45 0.86 0.62],'WordWrap','on');
            app.StatusLabel.Layout.Row=[20 21]; app.StatusLabel.Layout.Column=[1 2];

            right=uigridlayout(page,[2 1]);
            right.RowHeight={'1x',145}; right.Padding=[0 0 0 0];
            right.Layout.Row=2; right.Layout.Column=2;
            app.MainAxes=uiaxes(right); app.MainAxes.Layout.Row=1; app.MainAxes.Layout.Column=1;
            app.styleAxes(app.MainAxes);
            controls=uipanel(right,'Title','Playback','BackgroundColor',[0.12 0.15 0.20], ...
                'ForegroundColor',[0.86 0.90 0.95]);
            controls.Layout.Row=2;
            cg=uigridlayout(controls,[3 4]);
            cg.RowHeight={34,34,34}; cg.ColumnWidth={'1x','1x','1x','1x'}; cg.Padding=[6 5 6 5];
            texts={'Play','Pause','Resume','Stop','Reset','Step -','Step +'};
            funcs={@app.onPlay,@app.onPause,@app.onPlay,@app.onStop,@app.onReset,@app.onStepBack,@app.onStepForward};
            for k=1:numel(texts)
                b=uibutton(cg,'Text',texts{k},'ButtonPushedFcn',funcs{k});
                b.Layout.Row=ceil(k/4); b.Layout.Column=mod(k-1,4)+1;
            end
            app.SpeedDropDown=uidropdown(cg,'Items',{'0.25x','0.5x','1x','2x','4x'}, ...
                'Value','1x','ValueChangedFcn',@app.onSpeed);
            app.SpeedDropDown.Layout.Row=2; app.SpeedDropDown.Layout.Column=4;
            app.Timeline=uislider(cg,'Limits',[0 app.Params.duration],'Value',0, ...
                'Enable','off','ValueChangedFcn',@app.onTimeline);
            app.Timeline.Layout.Row=3; app.Timeline.Layout.Column=[1 4];
        end

        function drawInitialMechanism(app)
            preview=calculateSimulation(app.Params);
            opts=struct('trail',false,'overlay',false);
            app.MainGraphics=drawMechanism(app.MainAxes,app.Params,preview,1,opts);
            app.PumpGraphics=drawPumpApplication(app.PumpAxes,preview,1);
        end

        function initializeDefaultSimulation(app)
            app.Results=calculateSimulation(app.Params);
            app.CurrentFrame=1;
            app.Timeline.Limits=[0 app.Params.duration];
            app.Timeline.Value=0; app.Timeline.Enable='on';
            opts=app.visualOptions();
            app.MainGraphics=initializeAnimation(app.MainAxes,app.Params,app.Results,opts);
            app.PumpGraphics=drawPumpApplication(app.PumpAxes,app.Results,1);
            app.plotAllGraphs();
            app.updateFrame(1);
            app.StatusLabel.Text=sprintf('Default simulation loaded. Stroke %.2f mm.', ...
                app.Results.summary.theoreticalStroke);
        end

        function buildAnalysis(app)
            analysisLayout=uigridlayout(app.AnalysisTab,[1 1]);
            analysisLayout.Padding=[8 8 8 8];
            nested=uitabgroup(analysisLayout);
            nested.Layout.Row=1;
            nested.Layout.Column=1;
            graphs=uitab(nested,'Title','Multi-Graph Dashboard');
            compare=uitab(nested,'Title','Compare Parameters');
            app.buildGraphTab(graphs);
            app.buildCompareTab(compare);
        end

        function buildGraphTab(app,parent)
            app.GraphAxes=gobjects(1,13);
            page=uigridlayout(parent,[1 2]); page.ColumnWidth={245,'1x'}; page.Padding=[8 8 8 8];
            panel=uipanel(page,'Title','Graph Visibility','BackgroundColor',[0.12 0.15 0.20], ...
                'ForegroundColor',[0.86 0.90 0.95]);
            panel.Layout.Column=1;
            g=uigridlayout(panel,[25 1]); g.RowHeight=repmat({20},1,25); g.Padding=[8 8 8 8];
            labels={'Position vs Time','Velocity vs Time','Acceleration vs Time', ...
                'Position vs Crank Angle','Velocity vs Crank Angle','Acceleration vs Crank Angle', ...
                'Crank Pin Trajectory','Rod Angle vs Time','Crank Pin Velocity X/Y', ...
                'Crank Pin Speed','Crank Pin Acceleration X/Y','Rod Angular Velocity', ...
                'Connecting Rod Center Speed'};
            for k=1:13
                app.GraphChecks{k}=uicheckbox(g,'Text',labels{k},'Value',app.GraphVisible(k),'FontColor','w', ...
                    'ValueChangedFcn',@(src,evt)app.onGraphVisibility(k,src.Value));
                app.GraphChecks{k}.Layout.Row=k;
            end
            b=uibutton(g,'Text','Show All','BackgroundColor',[0.05 0.48 0.72], ...
                'FontColor','w','ButtonPushedFcn',@app.onShowAll); b.Layout.Row=14;
            b=uibutton(g,'Text','Hide All','BackgroundColor',[0.20 0.27 0.35], ...
                'FontColor','w','ButtonPushedFcn',@app.onHideAll); b.Layout.Row=15;
            b=uibutton(g,'Text','Export Visible Graphs','ButtonPushedFcn',@app.onExportGraphs); b.Layout.Row=16;
            b=uibutton(g,'Text','Export Simulation CSV','ButtonPushedFcn',@app.onExportCSV); b.Layout.Row=17;
            b=uibutton(g,'Text','Export Summary Report','ButtonPushedFcn',@app.onExportReport); b.Layout.Row=18;
            l=uilabel(g,'Text','Quick select a physics group','FontColor',[0.40 0.82 0.98]);
            l.Layout.Row=19;
            app.GraphGroupDropDown=uidropdown(g, ...
                'Items',{'Custom Selection','Slider Kinematics','Crank-Pin Kinematics', ...
                    'Connecting-Rod Kinematics','All Physical Graphs'}, ...
                'Value','Custom Selection','FontColor','w', ...
                'BackgroundColor',[0.20 0.24 0.31], ...
                'ValueChangedFcn',@app.onGraphGroup);
            app.GraphGroupDropDown.Layout.Row=20;
            app.SummaryLabel=uilabel(g,'Text','Run a simulation to see motion extrema and dead-center results.', ...
                'FontColor',[0.82 0.87 0.93],'WordWrap','on');
            app.SummaryLabel.Layout.Row=[21 25];
            app.GraphLayout=uipanel(page,'BorderType','none','BackgroundColor',[0.075 0.095 0.13]);
            app.GraphLayout.Layout.Column=2;
            for k=1:13
                app.GraphAxes(k)=uiaxes(app.GraphLayout);
                app.GraphAxes(k).Units='normalized';
                app.styleAxes(app.GraphAxes(k));
            end
            app.layoutGraphs();
        end

        function buildCompareTab(app,parent)
            app.ComparisonAxes=gobjects(1,3);
            page=uigridlayout(parent,[1 2]); page.ColumnWidth={280,'1x'}; page.Padding=[8 8 8 8];
            panel=uipanel(page,'Title','Experiment Setup','BackgroundColor',[0.12 0.15 0.20], ...
                'ForegroundColor',[0.86 0.90 0.95]);
            panel.Layout.Column=1;
            g=uigridlayout(panel,[7 1]); g.RowHeight={32,35,30,38,40,58,'1x'}; g.Padding=[8 8 8 8];
            l=uilabel(g,'Text','Change one parameter','FontColor',[0.40 0.82 0.98]); l.Layout.Row=1;
            app.ComparisonParameter=uidropdown(g,'Items',{'Crank radius r (mm)','Rod length L (mm)','Speed RPM'}, ...
                'Value','Crank radius r (mm)');
            app.ComparisonParameter.Layout.Row=2;
            l=uilabel(g,'Text','Changed absolute value','FontColor','w'); l.Layout.Row=3;
            app.ComparisonValue=uieditfield(g,'numeric','Value',75,'Limits',[1e-6 1e9]); app.ComparisonValue.Layout.Row=4;
            b=uibutton(g,'Text','Run Comparison','ButtonPushedFcn',@app.onCompare); b.Layout.Row=5;
            app.ComparisonDescription=uilabel(g,'Text','Only the selected parameter will change.', ...
                'FontColor',[0.82 0.87 0.93],'WordWrap','on');
            app.ComparisonDescription.Layout.Row=6;
            app.ComparisonTable=uitable(g,'Data',zeros(2,4), ...
                'ColumnName',{'Max pos (mm)','Stroke (mm)','Max |v| (mm/s)','Max |a| (mm/s^2)'}, ...
                'RowName',{'Baseline','Changed'});
            app.ComparisonTable.Layout.Row=7;
            plots=uigridlayout(page,[3 1]); plots.RowHeight={'1x','1x','1x'}; plots.Layout.Column=2;
            for k=1:3
                app.ComparisonAxes(k)=uiaxes(plots);
                app.ComparisonAxes(k).Layout.Row=k; app.ComparisonAxes(k).Layout.Column=1;
                app.styleAxes(app.ComparisonAxes(k));
            end
        end

        function buildPump(app)
            page=uigridlayout(app.ApplicationTab,[1 2]); page.ColumnWidth={'1x',300}; page.Padding=[12 12 12 12];
            app.PumpAxes=uiaxes(page); app.PumpAxes.Layout.Column=1; app.styleAxes(app.PumpAxes);
            panel=uipanel(page,'Title','Pump Indicators','BackgroundColor',[0.12 0.15 0.20], ...
                'ForegroundColor',[0.86 0.90 0.95]);
            panel.Layout.Column=2;
            g=uigridlayout(panel,[5 1]); g.RowHeight={42,120,100,110,40}; g.Padding=[12 12 12 12];
            l=uilabel(g,'Text','Kinematic demonstration','FontSize',16,'FontWeight','bold', ...
                'FontColor',[0.40 0.82 0.98]); l.Layout.Row=1;
            app.PumpStatusLabel=uilabel(g,'Text','Run a simulation to synchronize the pump.', ...
                'FontColor','w','WordWrap','on'); app.PumpStatusLabel.Layout.Row=2;
            l=uilabel(g,'Text',sprintf(['Suction: piston moves away from the head; inlet opens.\n' ...
                'Delivery: piston moves toward the head; outlet opens.']), ...
                'FontColor',[0.82 0.87 0.93],'WordWrap','on'); l.Layout.Row=3;
            l=uilabel(g,'Text','Conceptual valves and fluid only. No pressure, actual flow, losses, or efficiency are calculated.', ...
                'FontColor',[0.92 0.70 0.46],'WordWrap','on'); l.Layout.Row=4;
            b=uibutton(g,'Text','Run / Restart Simulation','ButtonPushedFcn',@app.onRun); b.Layout.Row=5;
        end

        function styleAxes(~,ax)
            ax.Color=[0.09 0.12 0.17]; ax.XColor=[0.82 0.87 0.94]; ax.YColor=ax.XColor;
            ax.GridColor=[0.38 0.45 0.54]; ax.GridAlpha=0.25;
            ax.FontSize=10; ax.Box='on'; grid(ax,'on');
        end

        function onApply(app,~,~)
            try
                app.stopTimer();
                app.Params=validateInputs(app.readParameters());
                app.clearResults();
                app.StatusLabel.Text='Parameters valid. Run to calculate results.';
                app.drawInitialMechanism();
            catch ex
                app.showError(ex.message);
            end
        end

        function p=readParameters(app)
            p=struct('r',app.Fields.r.Value,'L',app.Fields.L.Value,'RPM',app.Fields.RPM.Value, ...
                'initialAngle',app.Fields.initialAngle.Value,'alpha',app.Fields.alpha.Value, ...
                'duration',app.Fields.duration.Value,'sampleRate',app.Fields.sampleRate.Value);
        end

        function onDefaults(app,~,~)
            app.Params=app.defaultParameters();
            names=fieldnames(app.Params);
            for k=1:numel(names), app.Fields.(names{k}).Value=app.Params.(names{k}); end
            app.clearResults(); app.drawInitialMechanism();
            app.StatusLabel.Text='Default parameters restored.';
        end

        function onRun(app,~,~)
            try
                app.stopTimer();
                requested=validateInputs(app.readParameters());
                app.Params=requested;
                requestedDuration=requested.duration;
                if requested.alpha==0
                    cycleTime=60/requested.RPM;
                    fullTurns=max(1,ceil(requested.duration/cycleTime-1e-10));
                    alignedDuration=fullTurns*cycleTime;
                    app.Params.duration=alignedDuration;
                    app.Params=validateInputs(app.Params);
                    app.Fields.duration.Value=alignedDuration;
                end
                app.initializeDefaultSimulation();
                app.startTimer();
                if requested.alpha==0 && app.Params.duration>requestedDuration+eps(requestedDuration)
                    app.StatusLabel.Text=sprintf('Playing smoothly; duration set to %.3g s for %d complete turn(s).', ...
                        app.Params.duration,fullTurns);
                else
                    app.StatusLabel.Text='Playing; selected duration repeats until paused or stopped.';
                end
            catch ex
                app.showError(ex.message);
            end
        end

        function onPlay(app,~,~)
            if isempty(app.Results), return; end
            if app.CurrentFrame>=numel(app.Results.time)
                app.updateFrame(1);
            end
            app.startTimer();
            app.StatusLabel.Text='Playing; selected duration repeats until paused or stopped.';
        end

        function onPause(app,~,~)
            app.stopTimer();
            if ~isempty(app.Results), app.StatusLabel.Text='Paused at current frame.'; end
        end

        function onStop(app,~,~)
            app.stopTimer();
            if ~isempty(app.Results), app.StatusLabel.Text='Stopped. Reset returns to the start.'; end
        end

        function onReset(app,~,~)
            if isempty(app.Results), return; end
            app.stopTimer(); app.updateFrame(1);
        end

        function onStepBack(app,~,~)
            if isempty(app.Results), return; end
            app.stopTimer(); app.updateFrame(app.CurrentFrame-1);
        end

        function onStepForward(app,~,~)
            if isempty(app.Results), return; end
            app.stopTimer(); app.updateFrame(app.CurrentFrame+1);
        end

        function onTimeline(app,src,~)
            if isempty(app.Results), return; end
            app.stopTimer();
            k=src.Value/app.Results.time(end)*(numel(app.Results.time)-1)+1;
            app.updateFrame(k);
        end

        function onSpeed(app,src,~)
            app.PlaybackSpeed=str2double(erase(src.Value,'x'));
        end

        function startTimer(app)
            if isempty(app.Results) || app.IsClosing, return; end
            if isempty(app.Timer) || ~isvalid(app.Timer)
                app.Timer=timer('ExecutionMode','fixedRate','BusyMode','drop', ...
                    'Period',app.TimerPeriod,'TimerFcn',@app.onTimer);
            end
            if strcmp(app.Timer.Running,'off'), start(app.Timer); end
        end

        function onTimer(app,~,~)
            if app.IsClosing || isempty(app.Results) || ~isvalid(app.UIFigure), app.stopTimer(); return; end
            try
                step=app.TimerPeriod*app.Results.sampleRate*app.PlaybackSpeed;
                k=app.CurrentFrame+step;
                frameCount=numel(app.Results.time);
                if k>frameCount
                    % Repeat the requested time window. At constant RPM,
                    % Run aligns this window to complete crank revolutions.
                    k=mod(k-1,frameCount-1)+1;
                    app.StatusLabel.Text='Playing; the selected duration repeats until paused or stopped.';
                end
                app.updateFrame(k);
            catch ex
                app.stopTimer();
                app.showError(['Animation stopped: ' ex.message]);
            end
        end

        function stopTimer(app)
            if ~isempty(app.Timer) && isvalid(app.Timer) && strcmp(app.Timer.Running,'on')
                try, stop(app.Timer); catch, end
            end
        end

        function shutdown(app)
            app.IsClosing=true;
            if ~isempty(app.Timer) && isvalid(app.Timer)
                try, stop(app.Timer); catch, end
                try, delete(app.Timer); catch, end
            end
            app.Timer=[];
        end

        function onClose(app,src,~)
            app.shutdown(); delete(src);
        end

        function updateFrame(app,k)
            if isempty(app.Results), return; end
            k=max(1,min(numel(app.Results.time),double(k))); app.CurrentFrame=k;
            opts=app.visualOptions();
            app.MainGraphics=animateMechanism(app.MainGraphics,app.Results,k,opts);
            app.PumpGraphics=updatePumpApplication(app.PumpGraphics,app.Results,k);
            app.updateGraphIndicators(k);
            t=sampleSimulationResult(app.Results,'time',k);
            theta=sampleSimulationResult(app.Results,'theta',k);
            omega=sampleSimulationResult(app.Results,'omega',k);
            position=calculatePosition(theta,app.Params.r,app.Params.L);
            velocity=calculateVelocity(theta,omega,app.Params.r,app.Params.L);
            acceleration=calculateAcceleration(theta,omega, ...
                sampleSimulationResult(app.Results,'alpha',k),app.Params.r,app.Params.L);
            app.Timeline.Value=t;
            app.AngleLabel.Text=sprintf('Crank angle: %.2f deg',mod(rad2deg(theta),360));
            app.PositionLabel.Text=sprintf('Slider position: %.3f mm',position);
            app.VelocityLabel.Text=sprintf('Slider velocity: %.3f mm/s',velocity);
            app.AccelerationLabel.Text=sprintf('Slider acceleration: %.3f mm/s^2',acceleration);
            app.TimeLabel.Text=sprintf('Time: %.3f / %.3f s',t,app.Results.time(end));
            app.RPMLabel.Text=sprintf('Input speed: %.2f RPM',omega*60/(2*pi));
            ind=calculatePumpIndicators(app.Results,k);
            app.PumpStatusLabel.Text=sprintf(['%s | inlet %s | outlet %s\nPosition %.2f mm | stroke %.2f mm\n' ...
                'Nominal cycle %.3f s | %.1f cycles/min'],ind.phase,lower(ind.inletValve), ...
                lower(ind.outletValve),ind.sliderPosition_mm,ind.stroke_mm, ...
                ind.nominalCycleTime_s,ind.nominalCyclesPerMinute);
            drawnow
        end

        function opts=visualOptions(app)
            opts=struct('trail',app.TrailCheck.Value,'overlay',app.OverlayCheck.Value);
        end

        function onVisualOption(app,~,~)
            if isempty(app.Results), return; end
            app.MainGraphics=updateMechanism(app.MainGraphics,app.Results,app.CurrentFrame,app.visualOptions());
        end

        function onGraphVisibility(app,k,value)
            app.GraphVisible(k)=logical(value);
            app.GraphGroupDropDown.Value='Custom Selection';
            if ~isempty(app.Results)
                app.GraphIndicators{k}=plotMotionGraphs(app.GraphAxes(k),app.Results,k);
                app.applyAxisTheme(app.GraphAxes(k));
                updateMotionGraphIndicator(app.GraphAxes(k),app.Results,app.CurrentFrame,k,app.GraphIndicators{k});
            end
            app.layoutGraphs();
        end

        function onGraphGroup(app,src,~)
            switch src.Value
                case 'Slider Kinematics'
                    selected=1:6;
                case 'Crank-Pin Kinematics'
                    selected=[7 9 10 11];
                case 'Connecting-Rod Kinematics'
                    selected=[8 12 13];
                case 'All Physical Graphs'
                    selected=1:13;
                otherwise
                    return
            end
            app.GraphVisible(:)=false;
            app.GraphVisible(selected)=true;
            for j=1:13, app.GraphChecks{j}.Value=app.GraphVisible(j); end
            app.layoutGraphs();
            if ~isempty(app.Results), app.plotAllGraphs(); end
        end

        function onShowAll(app,~,~)
            app.GraphVisible(:)=true;
            for k=1:13, app.GraphChecks{k}.Value=true; end
            app.GraphGroupDropDown.Value='All Physical Graphs';
            app.layoutGraphs();
            if ~isempty(app.Results), app.plotAllGraphs(); end
        end

        function onHideAll(app,~,~)
            app.GraphVisible(:)=false;
            for k=1:13, app.GraphChecks{k}.Value=false; end
            app.GraphGroupDropDown.Value='Custom Selection';
            app.layoutGraphs();
        end

        function layoutGraphs(app)
            active=find(app.GraphVisible);
            columns=2;
            if numel(active)==1, columns=1; end
            rows=max(1,ceil(numel(active)/columns));
            for k=1:13
                if app.GraphVisible(k)
                    n=find(active==k,1);
                    row=ceil(n/columns); column=mod(n-1,columns)+1;
                    cellWidth=1/columns; x=(column-1)*cellWidth; y=1-row/rows;
                    app.GraphAxes(k).Position=[x+0.012,y+0.02,cellWidth-0.024,1/rows-0.04];
                    app.GraphAxes(k).Visible='on';
                    childVisibility='on';
                else
                    app.GraphAxes(k).Visible='off';
                    childVisibility='off';
                end
                children=app.GraphAxes(k).Children;
                for j=1:numel(children)
                    if isprop(children(j),'Visible')
                        children(j).Visible=childVisibility;
                    end
                end
                legends=findall(app.GraphAxes(k),'Type','Legend');
                for j=1:numel(legends)
                    legends(j).Visible=childVisibility;
                end
            end
        end

        function plotAllGraphs(app)
            for k=1:13
                app.GraphIndicators{k}=plotMotionGraphs(app.GraphAxes(k),app.Results,k);
                app.applyAxisTheme(app.GraphAxes(k));
            end
            app.layoutGraphs();
            app.updateGraphIndicators(app.CurrentFrame);
            s=app.Results.summary;
            app.SummaryLabel.Text=sprintf(['Sampled position: %.2f to %.2f mm (sampled stroke %.2f mm)\n' ...
                'Theoretical stroke: %.2f mm; dead centers at 0 and 180 deg\n' ...
                'Max +v %.2f mm/s at %.1f deg; max -v %.2f mm/s at %.1f deg\n' ...
                'Max +a %.2f mm/s^2 at %.1f deg; max -a %.2f mm/s^2 at %.1f deg\n' ...
                'Max |a| %.2f mm/s^2; nominal cycle %.3f s'], ...
                s.minPosition,s.maxPosition,s.sampledStroke,s.theoreticalStroke, ...
                s.maxPositiveVelocity,s.maxPositiveVelocityAngleDegrees, ...
                s.maxNegativeVelocity,s.maxNegativeVelocityAngleDegrees, ...
                s.maxPositiveAcceleration,s.maxPositiveAccelerationAngleDegrees, ...
                s.maxNegativeAcceleration,s.maxNegativeAccelerationAngleDegrees, ...
                s.maxAbsoluteAcceleration,s.nominalCycleDuration);
        end

        function updateGraphIndicators(app,index)
            if isempty(app.Results), return; end
            for k=1:13
                if app.GraphVisible(k) && ~isempty(app.GraphIndicators{k})
                    app.GraphIndicators{k}=updateMotionGraphIndicator( ...
                        app.GraphAxes(k),app.Results,index,k,app.GraphIndicators{k});
                end
            end
        end

        function applyAxisTheme(app,ax)
            app.styleAxes(ax);
            ax.Title.Color=[0.92 0.95 0.98];
            ax.XLabel.Color=[0.82 0.87 0.94];
            ax.YLabel.Color=[0.82 0.87 0.94];
            ax.ColorOrder=[0.12 0.72 0.95;0.98 0.64 0.20;0.36 0.88 0.56];
        end

        function onCompare(app,~,~)
            try
                if isempty(app.Results), error('Run a simulation before comparing parameters.'); end
                opts={'r','L','RPM'};
                k=find(strcmp(app.ComparisonParameter.Value,app.ComparisonParameter.Items),1);
                c=compareParameters(app.Params,opts{k},app.ComparisonValue.Value);
                units={'mm','mm','RPM'};
                baseValue=app.Params.(opts{k});
                app.ComparisonDescription.Text=sprintf('%s changes from %.4g to %.4g %s; other parameters are held constant.', ...
                    opts{k},baseValue,app.ComparisonValue.Value,units{k});
                app.comparisonPlot(app.ComparisonAxes(1),c.baseline.time,c.baseline.position,c.changed.time,c.changed.position,'Position (mm)');
                app.comparisonPlot(app.ComparisonAxes(2),c.baseline.time,c.baseline.velocity,c.changed.time,c.changed.velocity,'Velocity (mm/s)');
                app.comparisonPlot(app.ComparisonAxes(3),c.baseline.time,c.baseline.acceleration,c.changed.time,c.changed.acceleration,'Acceleration (mm/s^2)');
                a=c.baseline.summary; b=c.changed.summary;
                app.ComparisonTable.Data=[a.maxPosition,a.sampledStroke,a.maxAbsoluteVelocity,a.maxAbsoluteAcceleration; ...
                    b.maxPosition,b.sampledStroke,b.maxAbsoluteVelocity,b.maxAbsoluteAcceleration];
            catch ex
                app.showError(ex.message);
            end
        end

        function comparisonPlot(app,ax,t1,y1,t2,y2,labelText)
            cla(ax); plot(ax,t1,y1,'LineWidth',1.7,'Color',[0.12 0.72 0.95]);
            hold(ax,'on'); plot(ax,t2,y2,'--','LineWidth',1.7,'Color',[0.98 0.64 0.20]); hold(ax,'off');
            xlabel(ax,'Time (s)'); ylabel(ax,labelText); title(ax,[labelText ' comparison']);
            legend(ax,{'Baseline','Changed'},'Location','best','TextColor',[0.88 0.92 0.97]);
            app.applyAxisTheme(ax);
        end

        function onExportCSV(app,~,~)
            if isempty(app.Results), app.showError('Run a simulation before exporting.'); return; end
            [f,p]=uiputfile('*.csv','Export simulation CSV','slider_crank_results.csv');
            if isequal(f,0), return; end
            dest=fullfile(p,f);
            if isfile(dest), app.showError('That file exists. Choose a new name; existing exports are never replaced.'); return; end
            try, exportResults(app.Results,dest); app.StatusLabel.Text=['CSV exported: ' dest]; catch ex, app.showError(ex.message); end
        end

        function onExportReport(app,~,~)
            if isempty(app.Results), app.showError('Run a simulation before exporting.'); return; end
            [f,p]=uiputfile({'*.md','Markdown report';'*.txt','Text report'},'Export report','slider_crank_report.md');
            if isequal(f,0), return; end
            dest=fullfile(p,f);
            if isfile(dest), app.showError('That file exists. Choose a new name; existing exports are never replaced.'); return; end
            try, exportReport(app.Results,dest); app.StatusLabel.Text=['Report exported: ' dest]; catch ex, app.showError(ex.message); end
        end

        function onExportGraphs(app,~,~)
            if isempty(app.Results), app.showError('Run a simulation before exporting graphs.'); return; end
            folder=uigetdir(pwd,'Choose graph export folder');
            if isequal(folder,0), return; end
            active=find(app.GraphVisible); files=cell(size(active));
            for n=1:numel(active)
                files{n}=fullfile(folder,sprintf('slider_crank_graph_%02d.png',active(n)));
                if isfile(files{n}), app.showError(['File exists; choose another folder: ' files{n}]); return; end
            end
            try
                for n=1:numel(active), exportgraphics(app.GraphAxes(active(n)),files{n},'Resolution',180); end
                app.StatusLabel.Text=sprintf('Exported %d graph image(s).',numel(active));
            catch ex, app.showError(ex.message); end
        end

        function showError(app,message)
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                uialert(app.UIFigure,message,'Slider-Crank Motion Studio');
            end
        end

        function clearResults(app)
            app.stopTimer(); app.Results=[]; app.CurrentFrame=1;
            app.Timeline.Enable='off'; app.Timeline.Value=0;
            cla(app.MainAxes); cla(app.PumpAxes);
            for k=1:13, cla(app.GraphAxes(k)); end
            app.GraphIndicators=cell(1,13);
            for k=1:3, cla(app.ComparisonAxes(k)); end
            app.AngleLabel.Text='Crank angle: --'; app.PositionLabel.Text='Slider position: --';
            app.VelocityLabel.Text='Slider velocity: --'; app.AccelerationLabel.Text='Slider acceleration: --';
            app.TimeLabel.Text='Time: --'; app.RPMLabel.Text='Input speed: --';
            app.PumpStatusLabel.Text='Run a simulation to synchronize the pump.';
            app.SummaryLabel.Text='Run a simulation to see motion extrema and dead-center results.';
        end


    end
end
