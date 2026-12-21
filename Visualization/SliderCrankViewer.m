classdef SliderCrankViewer < handle
    %SLIDERCRANKVIEWER Display Sculta STL parts using the studio's motion.
    % Geometry is in mm; update(theta) accepts the crank angle in radians.
    properties (SetAccess=private)
        Figure
        Dimensions
    end
    properties (Access=private)
        Crank
        RodShaft
        EyeA
        EyeB
        Slider
        PinA
        PinB
        WasherA
        WasherB
        CapA
        CapB
        Axes
    end
    methods
        function obj=SliderCrankViewer(params)
            root=fileparts(fileparts(mfilename('fullpath')));
            if params.r<30 || params.L<80 || params.L<=params.r
                error('SliderCrank:3DGeometry','3D parts require r >= 30 mm, L >= 80 mm, and L > r.');
            end
            folder=fullfile(root,'Models3D','precision');
            info=jsondecode(fileread(fullfile(folder,'dimensions.json')));
            if info.r~=params.r || info.L~=params.L
                folder=tempname;
                cmd=sprintf('node "%s" %.17g %.17g "%s"', ...
                    fullfile(root,'Models3D','buildPrecision.mjs'),params.r,params.L,folder);
                [status,msg]=system(cmd);
                if status~=0, error('SliderCrank:3DBuild','Sculta build failed: %s',msg); end
            end
            obj.Dimensions=[params.r params.L];
            obj.Figure=figure('Name','Slider-Crank | Sculta 3D','NumberTitle','off', ...
                'Color',StudioTheme.Background,'Position',[120 100 1050 700], ...
                'ToolBar','figure','MenuBar','figure');
            try
                ax=axes('Parent',obj.Figure,'Color',StudioTheme.Axes,'Position',[0.04 0.10 0.92 0.87]);
                obj.Axes=ax;
                hold(ax,'on'); axis(ax,'equal'); axis(ax,'vis3d');
                axis(ax,'off'); grid(ax,'off'); view(ax,0,75);
                r=params.r; L=params.L;
                frame=[0.26 0.39 0.41]; steel=[0.73 0.79 0.79]; bright=[0.83 0.86 0.85];
                obj.part(ax,folder,'frame',frame,[L/2 -r-30 0],0);
                obj.part(ax,folder,'pedestal',[0.32 0.46 0.47],[0 0 0],0);
                obj.part(ax,folder,'pedestalFoot',frame,[0 -r-23 -15],0);
                obj.part(ax,folder,'bearing',steel,[0 0 -14],0);
                obj.part(ax,folder,'pin',bright,[0 0 -6],0);
                for x=[L-r-9 L+r+9]
                    obj.part(ax,folder,'guideSupport',frame,[x -r/2-23.5 17],0);
                end
                obj.part(ax,folder,'guideBed',[0.36 0.47 0.48],[L -19 17],0);
                for z=[17 27], obj.part(ax,folder,'rail',bright,[L -13 z],0); end
                for x=[-22 22]
                    for z=[-25 -5], obj.part(ax,folder,'boltY',steel,[x -r-19.75 z],0); end
                end
                for x=[L-r-15 L+r+15]
                    for z=[4 30], obj.part(ax,folder,'boltY',steel,[x -14.75 z],0); end
                end
                obj.part(ax,folder,'washer',steel,[0 0 5.6],0);
                obj.part(ax,folder,'boltZ',bright,[0 0 7.2],0);
                obj.Crank=obj.part(ax,folder,'crank',[0.54 0.61 0.62],[0 0 0],0);
                obj.RodShaft=obj.part(ax,folder,'rodShaft',bright,[r+L/2 0 10],0);
                obj.EyeA=obj.part(ax,folder,'rodEye',steel,[r 0 10],0);
                obj.EyeB=obj.part(ax,folder,'rodEye',steel,[r+L 0 10],0);
                obj.Slider=obj.part(ax,folder,'slider',[0.57 0.65 0.65],[r+L 0 22],0);
                obj.PinA=obj.part(ax,folder,'pin',bright,[r 0 4],0);
                obj.PinB=obj.part(ax,folder,'longPin',bright,[r+L 0 15],0);
                obj.WasherA=obj.part(ax,folder,'washer',steel,[r 0 14.6],0);
                obj.WasherB=obj.part(ax,folder,'washer',steel,[r+L 0 29.6],0);
                obj.CapA=obj.part(ax,folder,'boltZ',bright,[r 0 16.2],0);
                obj.CapB=obj.part(ax,folder,'boltZ',bright,[r+L 0 31.2],0);
                xlim(ax,[-r-65 L+2*r+65]); ylim(ax,[-r-55 r+35]); zlim(ax,[-40 42]);
                camlight(ax,'headlight'); camlight(ax,120,35); lighting(ax,'flat');
                modes={'Rotate','Pan','Zoom','Reset view'};
                for k=1:numel(modes)
                    mode=modes{k};
                    uicontrol(obj.Figure,'Style','pushbutton','Units','normalized', ...
                        'Position',[0.24+(k-1)*0.13 0.025 0.12 0.05], ...
                        'String',mode,'BackgroundColor',StudioTheme.Button, ...
                        'ForegroundColor',StudioTheme.Text,'FontWeight','bold', ...
                        'Callback',@(~,~)obj.setCameraMode(mode));
                end
                obj.Figure.CloseRequestFcn=@(~,~)delete(obj);
                obj.setCameraMode('Rotate');
            catch ex
                if isgraphics(obj.Figure), delete(obj.Figure); end
                rethrow(ex);
            end
        end
        function update(obj,theta,telemetry)
            %UPDATE Move rigid parts without recreating meshes.
            if ~isgraphics(obj.Figure), return; end
            r=obj.Dimensions(1); L=obj.Dimensions(2);
            [ax,ay]=calculateCrankPin(theta,r);
            A=[ax ay]; B=[calculatePosition(theta,r,L),0];
            phi=calculateRodAngle(theta,r,L);
            obj.pose(obj.Crank,[0 0 0],theta);
            obj.pose(obj.RodShaft,[(A+B)./2 10],phi);
            obj.pose(obj.EyeA,[A 10],phi);
            obj.pose(obj.EyeB,[B 10],phi);
            obj.pose(obj.Slider,[B 22],0);
            obj.pose(obj.PinA,[A 4],0);
            obj.pose(obj.PinB,[B 15],0);
            obj.pose(obj.WasherA,[A 14.6],0);
            obj.pose(obj.WasherB,[B 29.6],0);
            obj.pose(obj.CapA,[A 16.2],0);
            obj.pose(obj.CapB,[B 31.2],0);
        end
        function delete(obj)
            if ~isempty(obj.Figure) && isgraphics(obj.Figure)
                obj.Figure.CloseRequestFcn='';
                delete(obj.Figure);
            end
        end
    end
    methods (Access=private)
        function setCameraMode(obj,mode)
            % Select one interactive MATLAB camera tool at a time.
            if ~isgraphics(obj.Figure) || ~isgraphics(obj.Axes), return; end
            fig=obj.Figure; ax=obj.Axes;
            rotate3d(fig,'off'); pan(fig,'off'); zoom(fig,'off');
            switch mode
                case 'Rotate'
                    rotate3d(fig,'on');
                case 'Pan'
                    pan(fig,'on');
                case 'Zoom'
                    zoom(fig,'on');
                case 'Reset view'
                    r=obj.Dimensions(1); L=obj.Dimensions(2);
                    xlim(ax,[-r-65 L+2*r+65]); ylim(ax,[-r-55 r+35]); zlim(ax,[-40 42]);
                    set(ax,'CameraPositionMode','auto','CameraTargetMode','auto', ...
                        'CameraUpVectorMode','auto','CameraViewAngleMode','auto');
                    view(ax,0,75);
            end
        end
        function h=part(obj,ax,folder,name,color,xyz,angle)
            mesh=stlread(fullfile(folder,[name '.stl']));
            h=hgtransform('Parent',ax);
            patch('Parent',h,'Faces',mesh.ConnectivityList,'Vertices',mesh.Points, ...
                'FaceColor',color,'EdgeColor','none','FaceLighting','flat', ...
                'AmbientStrength',0.35,'DiffuseStrength',0.75,'SpecularStrength',0.4,'SpecularExponent',25);
            obj.pose(h,xyz,angle);
        end
        function pose(~,h,xyz,angle)
            c=cos(angle); s=sin(angle);
            h.Matrix=[c -s 0 xyz(1); s c 0 xyz(2); 0 0 1 xyz(3); 0 0 0 1];
        end
    end
end
