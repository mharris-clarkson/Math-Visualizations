function S15_3_Polar_Coordinates()
%% Polar Coordinates Region
% Visualizes the polar region r in [rmin,rmax], theta in [thetamin,thetamax]
% as a filled wedge/annulus, with four sliders controlling its bounds. The
% min sliders can never pass their max sliders (app.linkMinMax). When the
% angle range covers the full circle, the two radial edge lines are hidden
% so no seam is drawn across the disk/annulus. Light x and y axis lines and
% the grid sit underneath the region for reference.
%
% Drag the diamonds on the ends of the region to change its bounds too: red
% ones move along a ray (r), green ones around a circle (theta). The dashed
% line shows that path while a diamond is held.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
close all
%% User parameters for math objects
rmin0     = 0;
rmax0     = 2;
thetamin0 = 0;
thetamax0 = pi/2;
rLims     = [0, 5];
thetaLims = [0, 2*pi];
res = 120;   % angular resolution of the filled region
axisColor = [0.6, 0.6, 0.6];   % light grey for the x and y axes
rColor     = [1, 0.1, 0.1];    % diamonds on r_min and r_max
thetaColor = [0, 0.6, 0];      % diamonds on theta_min and theta_max
%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Polar Coordinates Region', 1);
axis(app.ax, 'equal')
view(app.ax, 2)
Pretty_Plot(app.ax)
grid(app.ax, 'on')
%% Static graphics
% x and y axes just below z = 0, underneath the region
L = max(rLims);
plot3(app.ax, [-L, L], [0, 0], -0.01*[1, 1], 'Color', axisColor, 'LineWidth', 1)
plot3(app.ax, [0, 0], [-L, L], -0.01*[1, 1], 'Color', axisColor, 'LineWidth', 1)
hRegion   = patch(app.ax, NaN, NaN, 'b', 'EdgeColor', 'none', 'FaceAlpha', 0.75);
hInner    = plot(app.ax, NaN, NaN, 'k', 'LineWidth', 2);
hOuter    = plot(app.ax, NaN, NaN, 'k', 'LineWidth', 2);
hThetaMin = plot(app.ax, NaN, NaN, 'k', 'LineWidth', 2);
hThetaMax = plot(app.ax, NaN, NaN, 'k', 'LineWidth', 2);
% Same whole-number ticks on x and y
xlim(app.ax, L*[-1,1])
ylim(app.ax, L*[-1,1])
xticks(app.ax, -L:L)
yticks(app.ax, -L:L)
hDrag = [];                     % the diamonds, made below the sliders
redraw(rmin0, rmax0, thetamin0, thetamax0)
%% Build UI
NumControls = 4;
sRmin = app.addControl('slider', '$r_{\min} = $', 1, NumControls, @updatePlot, ...
    'Default', rmin0, 'Min', rLims(1), 'Max', rLims(2), 'Number_format', '%.2f');
sRmax = app.addControl('slider', '$r_{\max} = $', 2, NumControls, @updatePlot, ...
    'Default', rmax0, 'Min', rLims(1), 'Max', rLims(2), 'Number_format', '%.2f');
sThMin = app.addControl('slider', '$\theta_{\min} = $', 3, NumControls, @updatePlot, ...
    'Default', thetamin0, 'Min', thetaLims(1), 'Max', thetaLims(2), 'Number_format', 'pi');
sThMax = app.addControl('slider', '$\theta_{\max} = $', 4, NumControls, @updatePlot, ...
    'Default', thetamax0, 'Min', thetaLims(1), 'Max', thetaLims(2), 'Number_format', 'pi');
% Keep each min slider at or below its max slider
app.linkMinMax(sRmin, sRmax);
app.linkMinMax(sThMin, sThMax);
% Room for the x label
app.ax.Position(2) = app.ax.Position(2) + 0.03;
%% Draggable diamonds on the ends of the region
xlabel(app.ax, '$x$ \quad (drag the diamonds to change the region)')
hDrag = Drag_Handles_On_Curves(app.ax, [sRmax, sRmin, sThMax, sThMin], ...
    @diamondPoints, @diamondCurve, @updatePlot, ...
    'Colors', [rColor; rColor; thetaColor; thetaColor], 'Snap', [0.5, 0.5, pi/12, pi/12]);
    % Middle of the outer arc, inner arc, theta_max edge and theta_min edge
    function P = diamondPoints()
        rMid  = (sRmin.Value + sRmax.Value)/2;
        thMid = (sThMin.Value + sThMax.Value)/2;
        P = [sRmax.Value*[cos(thMid), sin(thMid)]
             sRmin.Value*[cos(thMid), sin(thMid)]
             rMid*[cos(sThMax.Value), sin(sThMax.Value)]
             rMid*[cos(sThMin.Value), sin(sThMin.Value)]];
    end
    % The ray (r) or circle (theta) that diamond i moves on
    function [C, t] = diamondCurve(i)
        if i <= 2
            t = linspace(rLims(1), rLims(2), 501)';
            thMid = (sThMin.Value + sThMax.Value)/2;
            C = t*[cos(thMid), sin(thMid)];
        else
            t = linspace(thetaLims(1), thetaLims(2), 361)';
            C = (sRmin.Value + sRmax.Value)/2*[cos(t), sin(t)];
        end
    end
%% Callback
    function updatePlot(~, ~)
        redraw(sRmin.Value, sRmax.Value, sThMin.Value, sThMax.Value)
    end
%% Main Draw update function.
    function redraw(rmin, rmax, thetamin, thetamax)
        % Outer arc out, inner arc back
        theta = linspace(thetamin, thetamax, res);
        set(hRegion, 'XData', [rmax*cos(theta), rmin*cos(fliplr(theta))], ...
                     'YData', [rmax*sin(theta), rmin*sin(fliplr(theta))])
        thline = linspace(thetamin, thetamax, 200);
        rline  = linspace(rmin, rmax, 200);
        set(hInner,    'XData', rmin*cos(thline), 'YData', rmin*sin(thline))
        set(hOuter,    'XData', rmax*cos(thline), 'YData', rmax*sin(thline))
        set(hThetaMin, 'XData', rline*cos(thetamin), 'YData', rline*sin(thetamin))
        set(hThetaMax, 'XData', rline*cos(thetamax), 'YData', rline*sin(thetamax))
        % Full circle: hide the radial edges so no seam is drawn
        fullCircle = (thetamax - thetamin) >= 2*pi - 1e-9;
        set([hThetaMin, hThetaMax], 'Visible', onoff(~fullCircle))
        if ~isempty(hDrag), hDrag.update(), end
    end
end