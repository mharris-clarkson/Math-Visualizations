function S14_4_Tangent_Plane_Definition
%% Demonstrates the definition of the tangent plane to a surface z=f(x,y).
%  The surface f(x,y) = -x^2 - y^2 is shown together with two families of
%  curves through the base point (x0,y0,f(x0,y0)): a "random" pair of
%  curves and the standard x- and y-direction traces. The tangent lines to
%  the active curves and the resulting tangent plane can be toggled on and
%  off. Click or drag on the surface to move the base point.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
% This code was ported from an older format using Claude AI.
%
close all
%% User parameters for math objects.
% Adjust these to modify selected math objects below.
zfun    = @(x,y) -x.^2 - y.^2;
x0 = 0;  y0 = 0;                 % starting base point (draggable)
xlimS = [-1 1];  ylimS = [-1 1]; % domain drawn (and where the point can go)
tLen  = 1;                       % curves and tangent lines run t = -tLen..tLen
planeHalf = 1;                   % tangent plane is drawn base +/- planeHalf
% Curves through the base point (a,b) as functions of t. Each is a
% [x; y; z] column for the parameter row t, with C(0) = (a, b, f(a,b)).
C1_rand = @(t,a,b) [a+t; b+t.^2; zfun(a+t, b+t.^2)];
C2_rand = @(t,a,b) [a+t; b+t;    zfun(a+t, b+t)];
C1_xy   = @(t,a,b) [a+t;   b+0*t; zfun(a+t, b)];
C2_xy   = @(t,a,b) [a+0*t; b+t;   zfun(a, b+t)];
%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')
%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Tangent Plane Definition', 1);
view(app.ax, 3)
%% Make the initial plots
[xg, yg] = meshgrid(linspace(xlimS(1), xlimS(2), 41), linspace(ylimS(1), ylimS(2), 41));
surf(app.ax, xg, yg, zfun(xg, yg), 'EdgeColor', 'none');
colormap(app.ax, Pretty_Colormap('amp'))
Pretty_Plot(app.ax)
% Lock axis limits once: surface domain and z-range, with a small pad
zS   = zfun(xg, yg);
zlo  = min(zS(:));  zhi = max(zS(:));
pad  = 1;
xlimA = xlimS + 0.05*diff(xlimS)*[-1 1];
ylimA = ylimS + 0.05*diff(ylimS)*[-1 1];
zlimA = [zlo - pad, zhi + pad];
set(app.ax, 'XLim', xlimA, 'YLim', ylimA, 'ZLim', zlimA, ...
    'XLimMode', 'manual', 'YLimMode', 'manual', 'ZLimMode', 'manual')
t   = linspace(-tLen, tLen, 400);
ts  = linspace(-tLen, tLen, 100);   % tangent line samples (for clipping)
hPt = plot3(app.ax, x0, y0, zfun(x0,y0), 'ko', 'MarkerSize', 12, 'MarkerFaceColor', 'g');
hC1 = plot3(app.ax, nan, nan, nan, 'r', 'LineWidth', 2);
hC2 = plot3(app.ax, nan, nan, nan, 'b', 'LineWidth', 2);
hT1 = plot3(app.ax, nan, nan, nan, 'g', 'LineWidth', 2);
hT2 = plot3(app.ax, nan, nan, nan, 'g', 'LineWidth', 2);
hPlane = surf(app.ax, nan(2), nan(2), nan(2), ...
    'FaceAlpha', 0.5, 'EdgeColor', 'none', 'FaceColor', [0 0.6 0]);
%% Build UI
NumControls  = 4;
btnCurveType = app.addControl('button', '', 1, NumControls, ...
    @(~,~) updatePlot(), 'ColorChange', true, 'Toggle', ["Random curves", "X-Y curves"]);
btnCurve     = app.addControl('button', '', 2, NumControls, ...
    @(~,~) updatePlot(), 'ColorChange', true, 'Toggle', ["Show Curves", "Hide Curves"]);
btnTangent   = app.addControl('button', '', 3, NumControls, ...
    @(~,~) updatePlot(), 'ColorChange', true, 'Toggle', ["Show Tangent Lines", "Hide Tangent Lines"]);
btnPlane     = app.addControl('button', '', 4, NumControls, ...
    @(~,~) updatePlot(), 'ColorChange', true, 'Toggle', ["Show Tangent Plane", "Hide Tangent Plane"]);
updatePlot()
% Move the base point by clicking or dragging on the surface (call last)
Drag_Point_On_Surface(app.ax, zfun, xlimS, ylimS, @movePoint);
%% Main Draw update function.
    function movePoint(x, y)
        x0 = x;  y0 = y;
        updatePlot()
    end
    function P = clipPts(P, xl, yl)
        % NaN-out columns of the 3xN point array outside the (x,y) box or locked z-range
        bad = P(1,:) < xl(1) | P(1,:) > xl(2) | P(2,:) < yl(1) | P(2,:) > yl(2) ...
            | P(3,:) < zlimA(1) | P(3,:) > zlimA(2);
        P(:, bad) = NaN;
    end
    function updatePlot()
        z0       = zfun(x0, y0);
        [fx, fy] = Grad_f(zfun, x0, y0);
        set(hPt, 'XData', x0, 'YData', y0, 'ZData', z0)
        if btnCurveType.Value
            C1 = @(t) C1_xy(t, x0, y0);   C2 = @(t) C2_xy(t, x0, y0);
        else
            C1 = @(t) C1_rand(t, x0, y0); C2 = @(t) C2_rand(t, x0, y0);
        end
        % Curves
        C1p = clipPts(C1(t),  xlimS, ylimS);   % keep only the part on the surface
        C2p = clipPts(C2(t),  xlimS, ylimS);
        set(hC1, 'XData', C1p(1,:), 'YData', C1p(2,:), 'ZData', C1p(3,:), 'Visible', onoff(btnCurve.Value));
        set(hC2, 'XData', C2p(1,:), 'YData', C2p(2,:), 'ZData', C2p(3,:), 'Visible', onoff(btnCurve.Value));
        % Tangent lines: unit tangents at t = 0, translated to the base point
        T1 = clipPts([x0; y0; z0] + Diff_f_unit(C1, 0) .* ts, xlimA, ylimA);
        T2 = clipPts([x0; y0; z0] + Diff_f_unit(C2, 0) .* ts, xlimA, ylimA);
        set(hT1, 'XData', T1(1,:), 'YData', T1(2,:), 'ZData', T1(3,:), 'Visible', onoff(btnTangent.Value));
        set(hT2, 'XData', T2(1,:), 'YData', T2(2,:), 'ZData', T2(3,:), 'Visible', onoff(btnTangent.Value));
        % Tangent plane z = z0 + f_x (x-x0) + f_y (y-y0)
        [xp, yp] = meshgrid(x0 + planeHalf*[-1 1], y0 + planeHalf*[-1 1]);
        set(hPlane, 'XData', xp, 'YData', yp, 'ZData', z0 + fx*(xp-x0) + fy*(yp-y0), ...
            'Visible', onoff(btnPlane.Value))
        title(app.ax, {sprintf('Tangent plane at $(%.2f, %.2f)$', x0, y0), 'Click or drag on the surface to move the green point'})
    end
end
