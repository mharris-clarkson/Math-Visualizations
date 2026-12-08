function S12_5_Vector_Equations_for_Lines_and_Planes()
%% Script showing how lines and planes can be defined using vector functions
% Allows the user to move sliders to change the values of paramaters to
% pick points on a line/plane.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.

r0 = [0;  0; 1]; % point on the line/plane
v  = [1;  1; 1]; % direction of the line (first direction of the plane)
u  = [-1; 1; 0]; % second direction of the plane, not a multiple of v
t0 = 0;          % starting t; s starts at 0
tRange = [-1 1]; % range of the t slider (also the extent of the line)
sRange = [-1 1]; % range of the s slider (also the extent of the plane in u)
nPlane = 21;     % plane mesh points per side

%% ==== Below this we build the UI, compute the needed math functions for future updates and update ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure("Vector Equations for Lines and Planes",1);
title(app.ax, {app.fig.Name, 'Drag the magenta point'})

%% ============== Make the initial plots =================================
labelOffset = 0.05;

%% Static elements: origin, line, r0 and v
plot3(app.ax(1), 0,0,0, 'ok','MarkerSize',10,'MarkerFaceColor','k');

linePts = r0 + v*tRange;
plot3(app.ax(1), linePts(1,:), linePts(2,:), linePts(3,:), 'b','LineWidth',2)

plot3(app.ax(1), r0(1), r0(2), r0(3), '.k','MarkerSize', 20);
quiver3(app.ax(1), 0,     0,     0,...
    r0(1), r0(2), r0(3), 0,'k','LineWidth',2,'MaxHeadSize',0.5);
text(app.ax(1), r0(1)+labelOffset/2, r0(2)+labelOffset/2, r0(3)+labelOffset/2, ...
    '$\vec r_0$','FontSize', 24,'Color','k');

quiver3(app.ax(1), 0,       0,    0,...
    v(1), v(2), v(3), 0,'b','LineWidth',2,'MaxHeadSize',0.5);
text(app.ax(1), v(1)+labelOffset, v(2)+labelOffset, v(3)+labelOffset, ...
    '$\vec{v}$','FontSize',24,'Color','b');

%% Dynamic elements (plane items start hidden)
[sGrid,tGrid] = meshgrid(linspace(sRange(1), sRange(2), nPlane), linspace(tRange(1), tRange(2), nPlane));
XPlane = r0(1) + tGrid*v(1) + sGrid*u(1);
YPlane = r0(2) + tGrid*v(2) + sGrid*u(2);
ZPlane = r0(3) + tGrid*v(3) + sGrid*u(3);

Plane_Plot = surf(app.ax(1), XPlane, YPlane, ZPlane,...
    'FaceColor', 'cyan', 'FaceAlpha', 0.3, 'Visible', 'off');

Plane_dir_vec = quiver3(app.ax(1), 0,    0,    0,...
    u(1), u(2), u(3),...
    0, 'r', 'LineWidth',2, 'MaxHeadSize', 0.5, 'Visible', 'off');

lineUpts = r0 + u*sRange;
Plane_dir_line = plot3(app.ax(1), lineUpts(1,:), lineUpts(2,:), lineUpts(3,:),...
    'r','LineWidth',2,'Visible','off');

% Moving point r = r0 + tv + su and its position vector
r = r0 + t0*v ;
Moving_Point_on_plane = plot3(app.ax(1), r(1), r(2), r(3),'om',...
    'MarkerSize',10,'MarkerFaceColor','m');

Moving_Vector_on_plane = quiver3(app.ax(1), 0, 0, 0,...
    0, 0, 0,...
    0, 'm', 'LineWidth', 2,'MaxHeadSize', 0.5);

% Unit normal vector and its label
n = cross(v,u);
n = n / norm(n);
edgePoint = r0 + tRange(2)*v;

Plane_Normal_Vec = quiver3(app.ax(1), edgePoint(1),edgePoint(2),edgePoint(3), ...
    n(1),n(2),n(3), ...
    0,'k','LineWidth',2,'MaxHeadSize',0.7,'Visible','off');

Normal_vector_Label = text(app.ax(1), edgePoint(1) + n(1) + labelOffset, ...
    edgePoint(2) + n(2) + labelOffset, ...
    edgePoint(3) + n(3) + labelOffset, ...
    '$\vec{n} = \vec{v} \times \vec{u}$', 'FontSize',24,'Color','k','Visible','off');

Point_Label = text(app.ax(1), r(1)+labelOffset, r(2)+labelOffset, r(3)+labelOffset, ...
    '$\vec{r}(t) = \vec r_0 + t\vec{v}$','FontSize', 24,'Color','m');

u_Vector_Label = text(app.ax(1), u(1)+labelOffset, u(2)+labelOffset, u(3)+labelOffset, ...
    '$\vec{u}$','FontSize',24,'Color','r','Visible','off');

% Fixed view and axis limits that hold the line, the plane, the vectors and
% the normal, so the box never changes when the plane is shown or hidden
viewDefault = [7, 32];
view(app.ax(1), viewDefault);
allPts = [zeros(3,1), r0, v, u, linePts, lineUpts, edgePoint + n, ...
          [XPlane(:) YPlane(:) ZPlane(:)].'];
pad = 0.1*max(max(allPts,[],2) - min(allPts,[],2));
set(app.ax(1), 'XLim', [min(allPts(1,:)) max(allPts(1,:))] + pad*[-1 1], ...
               'YLim', [min(allPts(2,:)) max(allPts(2,:))] + pad*[-1 1], ...
               'ZLim', [min(allPts(3,:)) max(allPts(3,:))] + pad*[-1 1])

%% Build UI
num_GUI = 4;

sliderT = app.addControl('slider', '$t = $', 1, num_GUI,  @updatePlot,...
    'Default',t0, 'Min',tRange(1), 'Max',tRange(2));

sliderS = app.addControl('slider', '$s = $', 2, num_GUI,  @updatePlot,...
    'Default',0, 'Min',sRange(1), 'Max',sRange(2),...
    'Visible', 'off');

app.addControl('button', 'Show Plane', 3, num_GUI,  @swapPlaneLine, ...
    'Toggle', ["Show Plane", "Show Line"]);

btn_Normal_View = app.addControl('button', 'Normal View', 4, num_GUI,  @toggleNormalView,...
    'Visible','off', 'Toggle', ["Normal View", "Original View"]);

updatePlot()

%% Dragging: click/drag in the axes to move the point (sliders stay in sync)
% Line: snap to the nearest sampled t. Plane: solve where the mouse ray hits the plane.
tSamp   = linspace(sliderT.Min, sliderT.Max, 2001);   % sampled once
lineSamp = (r0 + v*tSamp).';                          % N x 3 points r0 + t v
Drag_Point_On_Curve(app.ax(1), lineSamp, tSamp.', @doDrag, 'TLims', [sliderT.Min sliderT.Max], ...
    'DragEndFcn', @refreshLabels);
tLabel = tic;                                         % throttles the slow LaTeX slider labels

%% Functions for UI elements
    function doDrag(tLine, ~, rayP0, rayDir)
        if strcmp(sliderS.Visible, 'on')
            % plane: p0 + lambda d = r0 + t v + s u  ->  [v u -d][t;s;lambda] = p0 - r0
            p0 = rayP0(:);  d = rayDir(:);
            M = [v, u, -d];
            if rcond(M) < 1e-12, return, end
            x = M \ (p0 - r0);
            tNew = x(1);  sNew = x(2);
        else
            % line: nearest sampled t to the mouse ray (found by the helper)
            tNew = tLine;  sNew = sliderS.Value;
        end
        % Set values directly (UpdateUISlider parks at Max and calls drawnow
        % each time, which makes dragging jerky). The LaTeX slider labels are
        % slow, so they are held and refreshed at most 10 times a second.
        sliderT.UserData.holdLabel = true;
        sliderS.UserData.holdLabel = true;
        sliderT.Value = min(max(tNew, sliderT.Min), sliderT.Max);
        sliderS.Value = min(max(sNew, sliderS.Min), sliderS.Max);
        updatePlot()
        if toc(tLabel) > 0.1
            refreshLabels(true)
            tLabel = tic;
        end
        drawnow limitrate
    end

    function refreshLabels(hold)
        if nargin < 1, hold = false; end         % called with no input on mouse release
        for sl = [sliderT, sliderS]
            sl.UserData.holdLabel = hold;
            sl.UserData.updateLabel(true)
        end
    end

    function swapPlaneLine(src,~)
        if src.Value
            set(Point_Label, 'String', '$\vec r(t,s) = \vec r_0 + t\vec{v} + s\vec{u}$');
        else
            set(Point_Label, 'String', '$\vec{r}(t) = \vec r_0 + t\vec{v}$');
        end
        for h = [Plane_Plot, Plane_dir_vec, Plane_dir_line, u_Vector_Label, ...
                 btn_Normal_View, sliderS, Normal_vector_Label, Plane_Normal_Vec]
            h.Visible = onoff(strcmp(h.Visible, 'off'));
        end
        app.UpdateUISlider(sliderS,0);
        updatePlot()
    end

    function toggleNormalView(src,~)
        if src.Value
            % look straight down the normal: the plane is face-on
            [thN, elN] = cart2sph(n(1), n(2), n(3));
            azN  = rad2deg(thN) + 90;                 % MATLAB azimuth of that direction
            [az0, ~] = view(app.ax(1));
            azN  = az0 + mod(azN - az0 + 180, 360) - 180;   % shortest way round
            Animate_View(app.ax(1), azN, rad2deg(elN))
        else
            Animate_View(app.ax(1), viewDefault(1), viewDefault(2))
        end
    end

%% Main Draw update function. All initial plot functions are updated below.
    function updatePlot(~,~)
        rPlane = r0 + sliderT.Value*v + sliderS.Value*u;
        set(Moving_Vector_on_plane, 'UData', rPlane(1),...
            'VData',rPlane(2) ,'WData',rPlane(3))
        set(Moving_Point_on_plane, 'XData', rPlane(1),...
            'YData',rPlane(2) ,'ZData',rPlane(3))
        Point_Label.Position = rPlane + labelOffset;
    end
end