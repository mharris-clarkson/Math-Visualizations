function S14_4_Tangent_Plane_EPIC_Fail()
%% Shows an extreme case where the tangent plane fails catastrophically.
%  The function f(x,y) = 1 when x=0 or y=0 (the axes), and 0 elsewhere.
%  Both partial derivatives at (0,0) are zero, yet the "tangent plane"
%  z=1 bears no resemblance to the surface.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
zfun = @(x,y) 1.0 * ((x == 0) | (y == 0));
viewAngles = [40 20];   % [azimuth elevation] that shows the ridges along the axes

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Tangent Plane EPIC Fail', 1);
title(app.ax, app.fig.Name)

%% Precompute math for updates
% Value and partials at the origin (both partials are 0, so the "tangent
% plane" is z = f(0,0) = 1)
z0       = zfun(0, 0);
[fx, fy] = Grad_f(zfun, 0, 0);

%% Make the initial plots
% Grid is fine near 0 to capture the spikes along the axes
xv = [-1:0.01:-0.01, -1e-4, 0, 1e-4, 0.01:0.01:1];
[xg, yg] = meshgrid(xv);
zg = zfun(xg, yg);
surf(app.ax, xg, yg, zg, 'EdgeColor', 'none');
colormap(app.ax, Pretty_Colormap('balance'))
Pretty_Plot(app.ax)
view(app.ax, viewAngles)

plot3(app.ax, 0, 0, z0, 'ko', 'MarkerSize', 12, 'MarkerFaceColor', 'g')

% Traces along the x and y axes (thick, as they are the whole ridge)
t   = linspace(-1, 1, 400);
C1  = @(t) [t;   0*t; zfun(t, 0)];
C2  = @(t) [0*t;   t; zfun(0, t)];
C1p = C1(t); C2p = C2(t);
plot3(app.ax, C1p(1,:), C1p(2,:), C1p(3,:), 'r', 'LineWidth', 4)
plot3(app.ax, C2p(1,:), C2p(2,:), C2p(3,:), 'b', 'LineWidth', 4)

% Tangent lines through the point and the tangent plane (hidden at start)
s  = [-1 1];
p1 = s.*Diff_f_unit(C1, 0);
p2 = s.*Diff_f_unit(C2, 0);
[xp, yp] = meshgrid([-1 1]);
hT1 = plot3(app.ax, p1(1,:), p1(2,:), z0 + p1(3,:), 'g', 'LineWidth', 2, 'Visible', 'off');
hT2 = plot3(app.ax, p2(1,:), p2(2,:), z0 + p2(3,:), 'g', 'LineWidth', 2, 'Visible', 'off');
hPlane = surf(app.ax, xp, yp, z0 + fx*xp + fy*yp, ...
    'FaceAlpha', 0.5, 'EdgeColor', 'none', 'FaceColor', [0 0.6 0], 'Visible', 'off');

%% Build UI
NumControls = 2;

btnTangent = app.addControl('button', '', 1, NumControls, ...
    @updatePlot, 'ColorChange', true, 'Toggle', ["Show Tangent Lines", "Hide Tangent Lines"]);

btnPlane = app.addControl('button', '', 2, NumControls, ...
    @updatePlot, 'ColorChange', true, 'Toggle', ["Show Tangent Plane", "Hide Tangent Plane"]);

%% Main Draw update function.
    function updatePlot(~, ~)
        set([hT1 hT2], 'Visible', onoff(btnTangent.Value))
        hPlane.Visible = onoff(btnPlane.Value);
    end
end
