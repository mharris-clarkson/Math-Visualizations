function S12_5_Vector_Equations_for_Lines_and_Planes()
%% Script showing how lines and planes can be defined using vector functions
% Allows the user to move sliders to change the values of paramaters to
% pick points on a line/plane. With the plane shown, 'Normal View' looks
% along the plane (edge-on), so the plane becomes a line and
% n = v x u stands at a right angle to it. The text on top computes n.v and n.u.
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
title(app.ax, {app.fig.Name, 'Drag the diamond, or empty space to turn the view'})

%% ============== Make the initial plots =================================
labelOffset = 0.05;

%% Static elements: origin, line, r0 and v
Origin_Point = plot3(app.ax(1), 0,0,0, 'ok','MarkerSize',10,'MarkerFaceColor','k');

linePts = r0 + v*tRange;
Line_Plot = plot3(app.ax(1), linePts(1,:), linePts(2,:), linePts(3,:), 'b','LineWidth',2);

r0_Point = plot3(app.ax(1), r0(1), r0(2), r0(3), '.k','MarkerSize', 20);
r0_Vec = quiver3(app.ax(1), 0,     0,     0,...
    r0(1), r0(2), r0(3), 0,'k','LineWidth',2,'MaxHeadSize',0.5);
r0_Label = text(app.ax(1), r0(1)+labelOffset/2, r0(2)+labelOffset/2, r0(3)+labelOffset/2, ...
    '$\vec r_0$','FontSize', 24,'Color','k');

v_Vec = quiver3(app.ax(1), 0,       0,    0,...
    v(1), v(2), v(3), 0,'b','LineWidth',2,'MaxHeadSize',0.5);
v_Vector_Label = text(app.ax(1), v(1)+labelOffset, v(2)+labelOffset, v(3)+labelOffset, ...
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

% Normal vector n = v x u, drawn from r0 where the blue and red lines cross.
% It has its true length unless that is much longer than the plane.
n    = cross(v,u);
nHat = n / norm(n);
planeSize = max(norm(tRange(2)*v + sRange(2)*u), norm(tRange(2)*v + sRange(1)*u));
nScale = min(1, 1.2*planeSize/norm(n));
nDraw  = nScale*n;
nTip   = r0 + nDraw;
headSize = 0.07*planeSize;               % arrowheads drawn by arrowHead()
nShaft = nDraw*(1 - headSize/norm(nDraw)); % the head covers the rest

Plane_Normal_Vec = quiver3(app.ax(1), r0(1),r0(2),r0(3), ...
    nShaft(1),nShaft(2),nShaft(3), ...
    0,'k','LineWidth',2,'ShowArrowHead','off','Visible','off');

nString = '$\vec{n} = \vec{v} \times \vec{u}$';
if nScale < 1
    nString = {nString, sprintf('(drawn at %.0f\\%% of its length)', 100*nScale)};
end
Normal_vector_Label = text(app.ax(1), nTip(1) + labelOffset, ...
    nTip(2) + labelOffset, ...
    nTip(3) + labelOffset, ...
    nString, 'FontSize',24,'Color','k','Visible','off');

Point_Label = text(app.ax(1), r(1)+labelOffset, r(2)+labelOffset, r(3)+labelOffset, ...
    '$\vec{r}(t) = \vec r_0 + t\vec{v}$','FontSize', 24,'Color','m');

u_Vector_Label = text(app.ax(1), u(1)+labelOffset, u(2)+labelOffset, u(3)+labelOffset, ...
    '$\vec{u}$','FontSize',24,'Color','r','Visible','off');

%% Edge-on view for 'Normal View'
% Try every viewing direction d that lies in the plane. Then d is
% perpendicular to n, so n keeps its full length and the plane is a line.
q1 = v/norm(v);  q2 = cross(nHat, q1);         % perpendicular unit vectors in the plane
bestScore = -inf;
for th = linspace(0, 2*pi, 721)
    d = cos(th)*q1 + sin(th)*q2;
    w = cross(d, nHat);                        % the plane's line on the screen
    seeV = dot(v, w)/norm(v);                  % part of v and u seen, with sign
    seeU = dot(u, w)/norm(u);
    upN  = nHat(3)/max(sqrt(1 - d(3)^2), eps); % 1 when n points straight up
    score = min(abs(seeV), abs(seeU)) + 0.2*upN ...
          + 0.5*(seeV*seeU < 0) + 0.1*(d(3) >= 0);   % v, u on opposite sides; from above
    if score > bestScore
        bestScore = score;  dEdge = d;  wEdge = w;
    end
end

% Arrowheads (quiver3 heads are flat and can vanish edge-on)
Normal_Head = arrowHead(nDraw, wEdge, 'k');
Edge_Heads  = [arrowHead(v, nHat, 'b'), arrowHead(u, nHat, 'r')];   % 'Normal View' only

% Right-angle markers at r0 for 'Normal View'. If v and u are seen on the
% same side of n, the one for u is bigger and its label goes above the plane.
sameSide = dot(v, wEdge)*dot(u, wEdge) > 0;
markSize = 0.12*norm(nDraw);
Right_Angle_v = rightAngle(v, markSize, 'b');
Right_Angle_u = rightAngle(u, markSize*(1 + 0.7*sameSide), 'r');

% The dot products, written above the axes in 'Normal View'
Dot_Label = annotation(app.fig, 'textbox', [0.06 0.86 0.75 0.13], ...
    'String', {dotString('v', v), dotString('u', u)}, ...
    'Interpreter','latex', 'FontSize',24, 'LineStyle','none', 'Visible','off', ...
    'HorizontalAlignment','center', 'VerticalAlignment','middle');

viewEdge = [atan2d(dEdge(1), -dEdge(2)), asind(max(-1, min(1, dEdge(3))))];

% Label for the plane at its far end in this view
corners = r0 + v*tRange([1 1 2 2]) + u*sRange([1 2 1 2]);
[~, iEnd] = max(wEdge.'*corners);
Plane_Label = text(app.ax(1), corners(1,iEnd), corners(2,iEnd), corners(3,iEnd), ...
    'plane', 'FontSize',24, 'Color',[0 0.5 0.5], 'Visible','off', ...
    'HorizontalAlignment','center', 'VerticalAlignment','bottom');

% Fixed view and axis limits that hold the line, the plane, the vectors and
% the normal, so the box never changes when the plane is shown or hidden
viewDefault = [7, 32];
view(app.ax(1), viewDefault);
allPts = [zeros(3,1), r0, v, u, linePts, lineUpts, nTip, ...
          [XPlane(:) YPlane(:) ZPlane(:)].'];
pad = 0.02*max(max(allPts,[],2) - min(allPts,[],2));
set(app.ax(1), 'XLim', [min(allPts(1,:)) max(allPts(1,:))] + pad*[-1 1], ...
               'YLim', [min(allPts(2,:)) max(allPts(2,:))] + pad*[-1 1], ...
               'ZLim', [min(allPts(3,:)) max(allPts(3,:))] + pad*[-1 1], ...
               'DataAspectRatio', [1 1 1])   % equal scales, so n looks perpendicular
planeOn = false;     % the plane is shown
edgeOn  = false;     % in 'Normal View'
turning = false;     % the view is being animated
zoomIn  = struct();  % camera settings used by zoomTo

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

% Use the space left of the controls
app.ax(1).Position = [0.06 0.10 0.75 0.78];

% Drawing order for 'Normal View': plane first, moving point last
uistack(Plane_Plot, 'bottom')
uistack(Moving_Point_on_plane, 'top')

updatePlot()

%% Dragging: the diamond moves the point, empty space turns the view (sliders stay in sync)
% Line: snap to the nearest sampled t. Plane: solve where the mouse ray hits the plane.
tSamp   = linspace(sliderT.Min, sliderT.Max, 2001);   % sampled once
lineSamp = (r0 + v*tSamp).';                          % N x 3 points r0 + t v
Drag_Point_On_Curve(app.ax(1), lineSamp, tSamp.', @doDrag, 'TLims', [sliderT.Min sliderT.Max], ...
    'DragEndFcn', @refreshLabels, 'RestFcn', @refreshLabels, 'Point', Moving_Point_on_plane);
tLabel = tic;                                         % throttles the slow LaTeX slider labels

%% Functions for UI elements
    function doDrag(tLine, ~, rayP0, rayDir)
        if planeOn && abs(dot(rayDir, nHat)) < 1e-3*norm(rayDir)
            % plane seen edge-on: the mouse only gives the position along the
            % line w, so move r along w. Repeat, since t or s may hit its end.
            w = cross(rayDir(:), nHat);  w = w/norm(w);
            tNew = sliderT.Value;  sNew = sliderS.Value;
            for k = 1:20
                gap = dot(w, rayP0(:) - (r0 + tNew*v + sNew*u));
                ts  = [v u] \ (gap*w);
                tNew = min(max(tNew + ts(1), sliderT.Min), sliderT.Max);
                sNew = min(max(sNew + ts(2), sliderS.Min), sliderS.Max);
            end
        elseif planeOn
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
        planeOn = logical(src.Value);
        if ~planeOn && btn_Normal_View.Value     % the line has no Normal View
            btn_Normal_View.Value = 0;
            toggleNormalView()
        end
        btn_Normal_View.Visible = onoff(planeOn);
        sliderS.Visible = onoff(planeOn);
        showObjects()
        app.UpdateUISlider(sliderS,0);
        updatePlot()
    end

    function showObjects()
        % Which objects are visible, from planeOn and edgeOn
        set([Plane_Plot, Plane_dir_vec, u_Vector_Label, Normal_vector_Label, ...
             Plane_Normal_Vec, Normal_Head], 'Visible', onoff(planeOn))
        set(Plane_dir_line, 'Visible', onoff(planeOn && ~edgeOn))
        set([Origin_Point, Line_Plot, r0_Point, r0_Vec, r0_Label, ...
             Moving_Vector_on_plane, Point_Label], 'Visible', onoff(~edgeOn))
        set([Plane_Label, Right_Angle_v, Right_Angle_u, Edge_Heads], ...
            'Visible', onoff(planeOn && edgeOn))
        Dot_Label.Visible = onoff(planeOn && edgeOn);
        app.ax(1).Title.Visible = onoff(~edgeOn);
    end

    function toggleNormalView(~,~)
        if turning, return, end      % a click during the animation is handled at its end
        turning = true;
        while isvalid(app.fig) && edgeOn ~= logical(btn_Normal_View.Value)
            edgeOn = ~edgeOn;
            if edgeOn
                startNormalView()
            else
                endNormalView()
            end
        end
        turning = false;
    end

    function startNormalView()
        showObjects()
        set(app.ax(1), 'Visible', 'off', 'PickableParts', 'all', ...
            'SortMethod', 'childorder')      % hide the box, keep dragging, arrows over the plane
        % Slide v and u to the base of n, with their labels below the plane
        set([v_Vec, Plane_dir_vec], 'XData',r0(1), 'YData',r0(2), 'ZData',r0(3))
        set([v_Vec, Plane_dir_vec], 'ShowArrowHead','off')
        setVector(v_Vec, v*(1 - headSize/norm(v)))             % leave room for the heads
        setVector(Plane_dir_vec, u*(1 - headSize/norm(u)))
        set([v_Vec, Plane_dir_vec, Plane_Normal_Vec], 'LineWidth',5)
        set(Plane_Plot, 'EdgeColor', [0 0.6 0.6], 'LineWidth', 2)
        Moving_Point_on_plane.MarkerSize = 14;
        set([v_Vector_Label, u_Vector_Label], 'HorizontalAlignment','center', 'VerticalAlignment','top')
        gap = 0.05*planeSize;
        v_Vector_Label.Position = r0 + 0.8*v - gap*nHat;
        u_Vector_Label.Position = r0 + 0.8*u - gap*nHat;
        if sameSide
            u_Vector_Label.Position = r0 + 0.8*u + gap*nHat;
            u_Vector_Label.VerticalAlignment = 'bottom';
        end
        Normal_vector_Label.Position = nTip - gap*nHat - gap*wEdge;    % right of the tip
        turnTo(viewEdge)
        if ~isvalid(app.fig), return, end

        % Roll and zoom so that n points up and the plane and n fill the axes
        ax  = app.ax(1);
        dc  = ax.CameraPosition - ax.CameraTarget;
        up0 = cross(dEdge, cross([0;0;1], dEdge));     % what points up on the screen now
        if norm(up0) < 1e-6, up0 = ax.CameraUpVector.'; end
        up0  = up0/norm(up0);
        roll = atan2(dot(cross(up0, nHat), dEdge), dot(up0, nHat));
        pts  = [corners, nTip].' - r0.';
        a = pts*cross(nHat, dEdge);  b = pts*nHat;     % across and up the screen
        px = getpixelposition(ax);
        perPixel = max((max(a)-min(a))/px(3), (max(b)-min(b))/px(4)) / 0.85;
        center = r0 + (max(a)+min(a))/2*cross(nHat, dEdge) + (max(b)+min(b))/2*nHat;
        zoomIn = struct('target0', ax.CameraTarget, 'target', center.', 'dc', dc, ...
            'angle0', ax.CameraViewAngle, 'angle', 2*atand(perPixel*min(px(3:4))/2/norm(dc)), ...
            'up0', up0, 'roll', roll);
        zoomTo(linspace(0, 1, 8))
    end

    function endNormalView()
        % Undo startNormalView. The camera goes back to automatic zoom.
        zoomTo(linspace(1, 0, 8))
        if ~isvalid(app.fig), return, end
        set([v_Vec, Plane_dir_vec], 'XData',0, 'YData',0, 'ZData',0)
        set([v_Vec, Plane_dir_vec], 'ShowArrowHead','on')
        setVector(v_Vec, v)
        setVector(Plane_dir_vec, u)
        set([v_Vec, Plane_dir_vec, Plane_Normal_Vec], 'LineWidth',2)
        set(Plane_Plot, 'EdgeColor', 'k', 'LineWidth', 0.5)
        Moving_Point_on_plane.MarkerSize = 10;
        set([v_Vector_Label, u_Vector_Label], 'HorizontalAlignment','left', 'VerticalAlignment','middle')
        v_Vector_Label.Position = v + labelOffset;
        u_Vector_Label.Position = u + labelOffset;
        Normal_vector_Label.Position = nTip + labelOffset;
        set(app.ax(1), 'CameraTargetMode','auto', 'CameraPositionMode','auto', ...
                       'CameraViewAngleMode','auto', 'CameraUpVectorMode','auto', ...
                       'SortMethod','depth', 'Visible','on')
        showObjects()
        turnTo(viewDefault)
    end

    function turnTo(azel)
        [az0, ~] = view(app.ax(1));
        az = az0 + mod(azel(1) - az0 + 180, 360) - 180;   % shortest way round
        Animate_View(app.ax(1), az, azel(2), 'Duration', 0.4, 'Frames', 20)
        if isvalid(app.fig), view(app.ax(1), azel), end
    end

    function zoomTo(steps)
        % Move the camera from the plain edge-on view (step 0) to the zoomed one (step 1)
        for f = steps
            if ~isvalid(app.fig), return, end
            c  = (1-f)*zoomIn.target0 + f*zoomIn.target;
            up = cos(f*zoomIn.roll)*zoomIn.up0 + sin(f*zoomIn.roll)*cross(dEdge, zoomIn.up0);
            set(app.ax(1), 'CameraTarget', c, 'CameraPosition', c + zoomIn.dc, ...
                'CameraUpVector', up.', 'CameraViewAngle', (1-f)*zoomIn.angle0 + f*zoomIn.angle)
            drawnow limitrate
            pause(0.01)
        end
    end

    function str = dotString(name, a)
        % The dot product of n and a written out from the actual numbers
        total = round(dot(n, a), 10) + 0;              % rounds off 1e-17, no "-0"
        str = sprintf(['$\\vec{n}\\cdot\\vec{%s} = (%.3g)(%.3g) + (%.3g)(%.3g) ' ...
            '+ (%.3g)(%.3g) = %g$'], name, [n(:) a(:)].', total);
    end

    function setVector(h, a)
        set(h, 'UData', a(1), 'VData', a(2), 'WData', a(3))
    end

    function h = arrowHead(a, side, color)
        % Filled triangle at the tip of the vector a drawn from r0
        tip = r0 + a;  back = tip - 2*headSize*a/norm(a);
        c = [tip, back + 0.5*headSize*side, back - 0.5*headSize*side];
        h = patch(app.ax(1), c(1,:), c(2,:), c(3,:), color, 'EdgeColor', color, 'Visible', 'off');
    end

    function h = rightAngle(a, markSize, color)
        % Small square corner at r0 between n and the vector a
        e1 = markSize*a/norm(a);  e2 = markSize*nHat;
        c  = r0 + [e1, e1+e2, e2];
        h  = plot3(app.ax(1), c(1,:), c(2,:), c(3,:), 'Color', color, ...
            'LineWidth', 2, 'Visible', 'off');
    end

%% Main Draw update function. All initial plot functions are updated below.
    function updatePlot(~,~)
        rPlane = r0 + sliderT.Value*v + sliderS.Value*u;
        set(Moving_Vector_on_plane, 'UData', rPlane(1),...
            'VData',rPlane(2) ,'WData',rPlane(3))
        set(Moving_Point_on_plane, 'XData', rPlane(1),...
            'YData',rPlane(2) ,'ZData',rPlane(3))
        Point_Label.Position = rPlane + labelOffset + 0.02*nHat; % just above the plane, so it isn't hidden
    end
end