function S3_9_Related_Rates_Ladder()
%% Related rates: the sliding ladder (Stewart 3.9).
%  A 10 ft ladder leans on a wall and its bottom slides away at a steady
%  dx/dt = 1 ft/s. Because x^2 + y^2 = 10^2 at every moment, differentiating
%  in t links the two rates:
%      2x dx/dt + 2y dy/dt = 0   =>   dy/dt = -(x/y) dx/dt.
%  The arrows show both velocities (same scale). The bottom moves at a
%  constant speed, but the top speeds up as it nears the floor. Right:
%  dy/dt against x; it heads to -infinity as y -> 0. At x = 6 ft the top
%  falls at 3/4 ft/s, Stewart's answer.
%  Drag the diamond to pull the bottom of the ladder along the floor.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for Calculus 1, following the style of his
% Math-Visualizations scripts.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
Lad   = 10;          % ladder length (ft)
dxdt  = 1;           % speed of the bottom (ft/s)
xLims = [1 9.9];     % range of x shown by the slider
x0    = 6;           % starting x
vScale = 1.5;        % arrow length per ft/s
colX = [0.20 0.45 0.85];
colY = [0.85 0.15 0.15];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Related Rates: the Sliding Ladder', 2);
axL = app.ax(1);   % the picture
axR = app.ax(2);   % dy/dt against x

%% Make the initial plots
plot(axL, [0 0], [0 Lad + 1], 'k', 'LineWidth', 4);      % wall
plot(axL, [0 Lad + 3], [0 0], 'k', 'LineWidth', 4);      % floor
hLad  = plot(axL, NaN, NaN, '-', 'Color', [0.55 0.35 0.15], 'LineWidth', 6);
hEnds = plot(axL, NaN, NaN, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 10, 'LineStyle', 'none');
hVx   = quiver(axL, NaN, NaN, NaN, NaN, 0, 'Color', colX, 'LineWidth', 3, 'MaxHeadSize', 0.8);
hVy   = quiver(axL, NaN, NaN, NaN, NaN, 0, 'Color', colY, 'LineWidth', 3, 'MaxHeadSize', 0.8);
hLabX = text(axL, NaN, NaN, '$x$', 'FontSize', 20, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
hLabY = text(axL, NaN, NaN, '$y$ ', 'FontSize', 20, 'HorizontalAlignment', 'right');
axis(axL, 'equal');  xlim(axL, [-1, Lad + 3]);  ylim(axL, [-1.5, Lad + 1])
xlabel(axL, 'Drag the diamond along the floor');  ylabel(axL, '')

xs = linspace(xLims(1), xLims(2), 400);
dydt = @(x) -x./sqrt(Lad^2 - x.^2)*dxdt;
plot(axR, xs, dydt(xs), 'Color', colY, 'LineWidth', 2.5);
yline(axR, -dxdt, 'k:', 'LineWidth', 1);
hDot = plot(axR, NaN, NaN, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 11);
xlim(axR, [0 Lad]);  ylim(axR, [-8 0.5])
xlabel(axR, '$x$ (ft)');  ylabel(axR, '$dy/dt$ (ft/s)')
title(axR, '$\frac{dy}{dt} = -\frac{x}{y}\frac{dx}{dt}$ blows up as $y \to 0$')

%% Build UI
NumControls = 1;

xSlider = app.addControl('slider', 'Bottom of ladder $x = $', 1, NumControls, @updatePlot, ...
    'colOrRow', 'row', 'Default', x0, 'Min', xLims(1), 'Max', xLims(2), 'AddToEnd', ' ft');

hDrag = [];             % the diamond, made below
updatePlot();

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Draggable diamond on the bottom of the ladder
hDrag = Drag_Handles_On_Curves(axL, xSlider, @() [xSlider.Value 0], ...
    @floorLine, @updatePlot, 'Snap', 0.5, 'ShowCurve', false);

    function [C, t] = floorLine(~)
        t = linspace(xLims(1), xLims(2), 1001)';
        C = [t 0*t];
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        x  = xSlider.Value;
        y  = sqrt(Lad^2 - x^2);
        vy = dydt(x);

        set(hLad,  'XData', [x 0], 'YData', [0 y])
        set(hEnds, 'XData', [x 0], 'YData', [0 y])
        set(hVx, 'XData', x, 'YData', 0, 'UData', vScale*dxdt, 'VData', 0)
        set(hVy, 'XData', 0, 'YData', y, 'UData', 0, 'VData', max(vScale*vy, -y - 1))
        set(hLabX, 'Position', [x/2, -0.2, 0])
        set(hLabY, 'Position', [-0.1, y/2, 0])
        set(hDot, 'XData', x, 'YData', max(vy, -8))

        title(axL, {sprintf('$x = %.2f$, $y = \\sqrt{%g^2 - x^2} = %.2f$', x, Lad, y), ...
            sprintf('$\\frac{dx}{dt} = %g$ ft/s,  $\\frac{dy}{dt} = %.3f$ ft/s', dxdt, vy)})
        if ~isempty(hDrag), hDrag.update(), end
    end
end
