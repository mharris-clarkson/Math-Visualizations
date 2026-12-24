function S12_4_Cross_product_and_volumes()
%% Visualizes the cross product of two vectors u and v, showing the
%  resulting normal vector, the parallelogram they span, and optionally
%  the parallelepiped formed with a third height vector w.
%
%  Drag the round handle at the tip of a vector with the mouse, or use the
%  sliders, to change it. A dragged tip moves parallel to the screen, so
%  rotate the view (drag anywhere else in the plot) to move it in another
%  direction. The handle of w is there when the parallelepiped is shown.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
% This version of the script was ported to the new framework I am using
% with the help of Claude Code.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
v1 = [2, 0, 0];  % red vector u
v2 = [0, 2, 0];  % blue vector v
v3 = [0, 0, 2];  % green height vector w

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Cross Products, Parallelogram, and Parallelepiped (Draggable Vectors)', 1);
axis(app.ax, 'equal')
view(app.ax, 3)
title(app.ax, {'Cross Products, Parallelogram, and Parallelepiped', 'Drag the vector tips to change them'})

%% Make the initial plots
[s, t] = meshgrid(linspace(0, 1, 10));
X = s*v1(1) + t*v2(1);
Y = s*v1(2) + t*v2(2);
Z = s*v1(3) + t*v2(3);
hPlane = surf(app.ax, X, Y, Z, 'FaceAlpha',0.5, 'EdgeColor','k', 'FaceColor','c');

hV1 = quiver3(app.ax, 0,0,0, v1(1),v1(2),v1(3), 0, 'r', 'LineWidth',2, 'MaxHeadSize',0.5);
hV2 = quiver3(app.ax, 0,0,0, v2(1),v2(2),v2(3), 0, 'b', 'LineWidth',2, 'MaxHeadSize',0.5);
hV3 = quiver3(app.ax, 0,0,0, v3(1),v3(2),v3(3), 0, 'g', 'LineWidth',2, 'MaxHeadSize',0.5, 'Visible','off');

n  = cross(v1, v2);
hN = quiver3(app.ax, 0,0,0, n(1),n(2),n(3), 0, 'k', 'LineWidth',2, 'MaxHeadSize',0.5);

offset   = 0.05;
hLabelV1 = text(app.ax, v1(1)+offset, v1(2)+offset, v1(3)+offset, '$\;\;\mathbf{u}$', 'FontSize',18, 'Color','r');
hLabelV2 = text(app.ax, v2(1)+offset, v2(2)+offset, v2(3)+offset, '$\;\;\mathbf{v}$', 'FontSize',18, 'Color','b');
hLabelV3 = text(app.ax, v3(1)+offset, v3(2)+offset, v3(3)+offset, '$\;\;\mathbf{w}$', 'FontSize',18, 'Color',[0 0.6 0], 'Visible','off');
hLabelN  = text(app.ax, n(1)+offset,  n(2)+offset,  n(3)+offset,  '$\mathbf{n}=\mathbf{u}\times\mathbf{v}$', 'FontSize',18, 'Color','k');

mid   = (v1+v2)/2;
hText = text(app.ax, mid(1),mid(2),mid(3), sprintf('Area = %.2f', norm(n)), ...
    'FontSize',18, 'FontWeight','bold', 'BackgroundColor','w', 'Visible','off');

hPara    = patch(app.ax, 'Vertices',zeros(8,3), 'Faces',[], ...
    'FaceColor','m', 'FaceAlpha',0.3, 'EdgeColor','k', 'Visible','off');
hVolText = text(app.ax, 0,0,0, '', 'FontSize',18, 'FontWeight','bold', ...
    'BackgroundColor','w', 'Visible','off');

% Only the handles added below take clicks. Everything else lets them
% through, so a tip can be grabbed even when it is behind a face or label
set(app.ax.Children, 'HitTest','off', 'PickableParts','none')

% Handles at the vector tips, used to drag them
tipStyle = {'Marker','o', 'MarkerSize',12, 'LineWidth',1.5, 'MarkerEdgeColor','k'};
hTip = [plot3(app.ax, v1(1),v1(2),v1(3), tipStyle{:}, 'MarkerFaceColor','r'), ...
        plot3(app.ax, v2(1),v2(2),v2(3), tipStyle{:}, 'MarkerFaceColor','b'), ...
        plot3(app.ax, v3(1),v3(2),v3(3), tipStyle{:}, 'MarkerFaceColor','g', 'Visible','off')];

Pretty_Plot(app.ax)

% The axes grow in steps of axisStep (never below minaxis) so the box does
% not rescale on every tiny slider move
minaxis  = 5;
axisStep = 2;
zoomLevel = 1;             % changed with the scroll wheel
set(app.ax,'XLim', minaxis*[-1,1], ...
    'YLim', minaxis*[-1,1], ...
    'ZLim', minaxis*[-1,1])
app.ax.Clipping = 'off';   % the limits wait during a drag, so n may leave the box


%% Build UI
NumControls = 11;

s_v1x  = app.addControl('slider', '$u_x = $', 1, NumControls, @updatePlot, 'Default', v1(1), 'Min', -2, 'Max', 2, 'Step', 0.25);
s_v1y  = app.addControl('slider', '$u_y = $', 2, NumControls, @updatePlot, 'Default', v1(2), 'Min', -2, 'Max', 2, 'Step', 0.25);
s_v1z  = app.addControl('slider', '$u_z = $', 3, NumControls, @updatePlot, 'Default', v1(3), 'Min', -2, 'Max', 2, 'Step', 0.25);

s_v2x  = app.addControl('slider', '$v_x = $', 4, NumControls, @updatePlot, 'Default', v2(1), 'Min', -2, 'Max', 2, 'Step', 0.25);
s_v2y  = app.addControl('slider', '$v_y = $', 5, NumControls, @updatePlot, 'Default', v2(2), 'Min', -2, 'Max', 2, 'Step', 0.25);
s_v2z  = app.addControl('slider', '$v_z = $', 6, NumControls, @updatePlot, 'Default', v2(3), 'Min', -2, 'Max', 2, 'Step', 0.25);

s_v3x  = app.addControl('slider', '$w_x = $', 7, NumControls, @updatePlot, 'Default', v3(1), 'Min', -2, 'Max', 2, 'Step', 0.25, 'Visible', 'off');
s_v3y  = app.addControl('slider', '$w_y = $', 8, NumControls, @updatePlot, 'Default', v3(2), 'Min', -2, 'Max', 2, 'Step', 0.25, 'Visible', 'off');
s_v3z  = app.addControl('slider', '$w_z = $', 9, NumControls, @updatePlot, 'Default', v3(3), 'Min', -2, 'Max', 2, 'Step', 0.25, 'Visible', 'off');

btnArea = app.addControl('button', 'Show Area',           10, NumControls, @toggleArea, 'ColorChange', true);
btnPara = app.addControl('button', 'Show Parallelepiped', 11, NumControls, @togglePara, 'ColorChange', true);

Fit_Axes_To_Titles(app)    % room for the two-line title

%% Dragging the vector tips (the sliders stay in sync)
sliders    = [s_v1x s_v1y s_v1z; s_v2x s_v2y s_v2z; s_v3x s_v3y s_v3z];   % one row per vector
dragIdx    = 0;            % vector being dragged (0 = none)
tipStart   = [0 0 0];      % its tip when it was grabbed
mouseStart = [0 0 0];      % the mouse at that moment (3D for a tip, 2D for the view)
viewStart  = [0 0];        % view angles when a rotation starts
busy       = false;        % true while a mouse motion is handled
labelTime  = tic;          % throttles the slow LaTeX slider labels

% MATLAB turns off its own mouse rotation and scroll zoom in a figure whose
% objects have mouse callbacks, so both are done here instead
disableDefaultInteractivity(app.ax)
for k = 1:3
    hTip(k).ButtonDownFcn = @(~,~) startTip(k);
end
app.ax.ButtonDownFcn         = @startRotate;
app.fig.WindowScrollWheelFcn = @scrollZoom;

    function startTip(idx)
        dragIdx    = idx;
        tipStart   = [sliders(idx,:).Value];
        mouseStart = mousePoint();
        labelTime  = tic;
        refreshLabels(true)
        startDrag(@moveTip, @dropTip)
    end

    function moveTip()
        tip = tipStart + mousePoint() - mouseStart;
        tip = round(tip, 2);                     % what the slider labels show
        for j = 1:3
            sl = sliders(dragIdx, j);
            sl.Value = min(max(tip(j), sl.Min), sl.Max);   % does not run updatePlot
        end
        updatePlot()
        if toc(labelTime) > 0.3
            refreshLabels(true)
            labelTime = tic;
        end
    end

    function dropTip()
        refreshLabels(false)
        dragIdx = 0;
        updatePlot()                             % now the axes limits may change
    end

    function startRotate(~, ~)
        mouseStart = figurePoint();
        viewStart  = app.ax.View;
        startDrag(@rotateView)
    end

    % Dragging across the whole window turns the view by 360 degrees
    function rotateView()
        turn = 360*(figurePoint() - mouseStart);
        view(app.ax, viewStart(1) - turn(1), min(max(viewStart(2) - turn(2)/2, -90), 90))
    end

    function scrollZoom(~, evt)
        if dragIdx > 0, return, end
        zoomLevel = min(max(zoomLevel*1.1^evt.VerticalScrollCount, 0.3), 3);
        updatePlot()
    end

    % Run moveFcn on every mouse motion until the button is released, then
    % endFcn (if given)
    function startDrag(moveFcn, endFcn)
        if nargin < 2, endFcn = []; end
        busy = false;
        set(app.fig, 'WindowButtonMotionFcn', @(~,~) doDrag(moveFcn), ...
            'WindowButtonUpFcn', @(~,~) stopDrag(moveFcn, endFcn))
    end

    function doDrag(moveFcn)
        % Motion events that arrive while one is handled are dropped. (Setting
        % the figure's BusyAction to 'cancel' would drop the release as well)
        if busy, return, end
        busy = true;
        moveFcn()
        drawnow limitrate
        busy = false;
    end

    function stopDrag(moveFcn, endFcn)
        set(app.fig, 'WindowButtonMotionFcn','', 'WindowButtonUpFcn','')
        moveFcn()                                % the last motion event may have been dropped
        if ~isempty(endFcn), endFcn(); end
    end

    % Redraw the labels of the dragged vector's sliders. hold = true then
    % keeps them from redrawing on every mouse motion
    function refreshLabels(hold)
        for sl = sliders(dragIdx,:)
            sl.UserData.holdLabel = hold;
            sl.UserData.updateLabel(true)
        end
    end

    % Where the mouse ray meets the plane through tipStart parallel to the screen
    function P = mousePoint()
        cp = app.ax.CurrentPoint;                % row 1 = front, row 2 = back
        d  = cp(2,:) - cp(1,:);
        P  = cp(1,:) + dot(tipStart - cp(1,:), d)/dot(d, d)*d;
    end

    % Mouse position as a fraction of the window
    function p = figurePoint()
        p = app.fig.CurrentPoint ./ app.fig.Position(3:4);
    end

%% Functions for UI elements
    function toggleArea(~, ~)
        set(hText, 'Visible', onoff(btnArea.Value))
    end

    function togglePara(~, ~)
        set([s_v3x s_v3y s_v3z], 'Visible', onoff(btnPara.Value));
        updatePlot()
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        u = [s_v1x.Value, s_v1y.Value, s_v1z.Value];
        v = [s_v2x.Value, s_v2y.Value, s_v2z.Value];
        w = [s_v3x.Value, s_v3y.Value, s_v3z.Value];

        set(hV1, 'UData',u(1), 'VData',u(2), 'WData',u(3))
        set(hV2, 'UData',v(1), 'VData',v(2), 'WData',v(3))
        set(hV3, 'UData',w(1), 'VData',w(2), 'WData',w(3))

        X = s*u(1) + t*v(1);
        Y = s*u(2) + t*v(2);
        Z = s*u(3) + t*v(3);
        set(hPlane, 'XData',X, 'YData',Y, 'ZData',Z)

        n = cross(u, v);
        set(hN, 'UData',n(1), 'VData',n(2), 'WData',n(3))

        set(hText, 'Position',(u+v)/2, 'String',sprintf('Area = %.2f', norm(n)))
        set(hLabelV1, 'Position', u+offset)
        set(hLabelV2, 'Position', v+offset)
        set(hLabelN,  'Position', n+offset)
        set(hTip(1), 'XData',u(1), 'YData',u(2), 'ZData',u(3))
        set(hTip(2), 'XData',v(1), 'YData',v(2), 'ZData',v(3))
        set(hTip(3), 'XData',w(1), 'YData',w(2), 'ZData',w(3), 'Visible',onoff(btnPara.Value))

        % Keep the limits fixed during a drag: rescaling would move the tip
        % away from the mouse
        if dragIdx == 0
            % Only count w (and the box built from it) when the parallelepiped is shown
            extent = [minaxis, u, v, n];
            if btnPara.Value
                extent = [extent, w, u+v, u+w, v+w, u+v+w];
            end
            axislim = zoomLevel*axisStep*ceil(max(abs(extent))/axisStep);
            set(app.ax,'XLim', axislim*[-1,1], ...
                'YLim', axislim*[-1,1], ...
                'ZLim', axislim*[-1,1])
        end

        if btnPara.Value
            verts = [0 0 0; u; v; w; u+v; u+w; v+w; u+v+w];
            faces = [1 2 5 3; 1 2 6 4; 1 3 7 4; 8 5 2 6; 8 7 3 5; 8 6 4 7];
            set(hPara, 'Vertices',verts, 'Faces',faces, 'Visible','on')
            vol = abs(dot(u, cross(v, w)));
            set(hVolText, 'Position',mean(verts,1), ...
                'String',sprintf('Volume = %.2f', vol), 'Visible','on')
            set(hV3, 'Visible','on')
            set(hLabelV3, 'Position', w+offset, 'Visible','on')
        else
            set(hPara,    'Visible','off')
            set(hVolText, 'Visible','off')
            set(hV3,      'Visible','off')
            set(hLabelV3, 'Visible','off')
        end
    end
end