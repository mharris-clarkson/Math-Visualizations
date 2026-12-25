function S13_3_Curvature_Definition_Circle_Motivation()
%% Motivates the definition of curvature using a circle of adjustable
%  radius. Shows the unit tangent T and its derivative dT/ds along the
%  arc-length parameterized circle, demonstrating that kappa = 1/r.
%  The circle is parameterized by arc length s, r(s) = <r cos(s/r), r sin(s/r)>,
%  and T and dT/ds are found numerically from r(s). The s slider is the arc
%  length travelled (one lap is s = 2 pi r) and the title shows the angle
%  theta = s/r in multiples of pi. Changing r keeps the angle theta.
%  Drag the red diamond to move the point around the circle (s) and the blue
%  one, at the end of the dashed radius, to change the size of the circle (r).
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
r_val = 2;   % initial radius
s0    = 0;   % initial arc-length position
dTScale = 1; % draw the dT/ds arrow this many times its true length
             % (its length is kappa = 1/r, which is short for a big circle)
titleWait = 0.2; % seconds between title updates while dragging

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Curvature Motivation: Circle', 1);
axis(app.ax, 'equal')
xlim(app.ax, [-5.5 5.5])
ylim(app.ax, [-5.5 5.5])

%% Optional math functions for plot computations
% The circle as a function of arc length s (rebuilt when r changes), the unit
% tangent T(s) and dT/ds, both found numerically
rOfS = @(s) [r_val*cos(s/r_val); r_val*sin(s/r_val)];
Tfun = @(s) Diff_f_unit(rOfS, s);

%% Make the initial plots
% Full circle
t      = linspace(0, 2*pi, 400);
cosT   = cos(t); sinT = sin(t);   % unit circle, scaled by r on updates
hCurve = plot(app.ax, r_val*cosT, r_val*sinT, 'b', 'LineWidth', 2);

% Moving point and its vectors (filled in by redraw)
hRadius = plot(app.ax, NaN, NaN, 'b--', 'LineWidth', 1);
tRadius = text(app.ax, 0, 0, '$r$', 'FontSize', 20, 'Color', 'b', ...
    'HorizontalAlignment', 'center');
hPoint = plot(app.ax, NaN, NaN, '.r', 'MarkerSize', 24);
hT     = quiver(app.ax, NaN, NaN, NaN, NaN, 0, ...
    'r', 'LineWidth', 2, 'MaxHeadSize', 2);
hN     = quiver(app.ax, NaN, NaN, NaN, NaN, 0, ...
    'm', 'LineWidth', 2, 'MaxHeadSize', 2);

if dTScale == 1
    dTLabel = '$d\vec{T}/ds$';
else
    dTLabel = sprintf('$%g\\,d\\vec{T}/ds$', dTScale);
end
% Twins of the moving arrows, far outside the plot, for the legend. With the
% arrows themselves it would be rebuilt at every move (slow)
twins = copyobj([hT, hN], app.ax);
set(twins, 'XData', 1e3, 'YData', 0, 'UData', 1, 'VData', 0)
legend(app.ax, twins, {'$\vec{T}$', dTLabel}, 'FontSize', 16)
hTitle = title(app.ax, '');

%% Build UI
NumControls = 2;

% The slider is the arc length s travelled around the circle
sSlider = app.addControl('slider', '$s = $', 1, NumControls, @updateS, ...
    'Default', s0, 'Min', 0, 'Max', 2*pi*r_val, 'Number_format', '%.2f');

rSlider = app.addControl('slider', '$r = $', 2, NumControls, @updateR, ...
    'Default', r_val, 'Min', 0.5, 'Max', 5);

skipTitle = false;  titleTime = tic;

%% Draggable diamonds: s on the point, r a quarter lap behind it, where it
%  never meets the point or its arrows
% Angles the point can be dragged to: free, but sticking near multiples of pi/12
thDrag = linspace(0, 2*pi, 24*30 + 1)';
offBy  = abs(thDrag/(pi/12) - round(thDrag/(pi/12)));
thDrag = thDrag(offBy < 1e-9 | offBy > 1/6);
rDrag  = linspace(rSlider.Min, rSlider.Max, 451)';

hDrag = Drag_Handles_On_Curves(app.ax, [sSlider rSlider], ...
    @diamondPoints, @diamondCurve, @updateDrag, ...
    'Colors', [1 0 0; 0 0 1], 'Snap', [0 0.5], ...
    'OnRest', @(~) redraw(sSlider.Value), 'OnRelease', @(~) redraw(sSlider.Value));

redraw(s0);

%% Functions for UI elements
    function updateS(~, ~)
        redraw(sSlider.Value);
    end

    function updateR(~, ~)
        theta = sSlider.Value/r_val;    % stays the same
        r_val = rSlider.Value;
        rOfS  = @(s) [r_val*cos(s/r_val); r_val*sin(s/r_val)];
        Tfun  = @(s) Diff_f_unit(rOfS, s);

        % One lap is s = 2 pi r
        sMax = 2*pi*r_val;
        sNew = min(theta*r_val, sMax);
        if sMax > sSlider.Max
            set(sSlider, 'Max', sMax, 'Value', sNew)
        else
            set(sSlider, 'Value', sNew, 'Max', sMax)
        end

        set(hCurve, 'XData', r_val*cosT, 'YData', r_val*sinT);
        redraw(sNew);
    end

    % The title is slow, so while dragging it is only rewritten now and
    % then, and when the mouse rests
    function updateDrag()
        skipTitle = toc(titleTime) < titleWait;
        if rSlider.Value ~= r_val
            updateR()
        else
            updateS()
        end
        skipTitle = false;
    end

    function P = diamondPoints()
        th = sSlider.Value/r_val;
        P  = r_val*[cos(th) sin(th); sin(th) -cos(th)];
    end

    % The circle (s) or the radius line (r) that diamond i moves on
    function [C, t] = diamondCurve(i)
        if i == 1
            C = r_val*[cos(thDrag) sin(thDrag)];
            t = r_val*thDrag;
        else
            th = sSlider.Value/r_val;
            t  = rDrag;
            C  = t*[sin(th) -cos(th)];
        end
    end

    function redraw(s)
        r0    = rOfS(s);
        T     = Tfun(s);                % unit tangent
        N     = Diff_f(Tfun, s);        % dT/ds (curvature vector)
        kappa = norm(N);
        set(hPoint, 'XData', r0(1), 'YData', r0(2));
        set(hT, 'XData', r0(1), 'YData', r0(2), 'UData', T(1), 'VData', T(2));
        set(hN, 'XData', r0(1), 'YData', r0(2), 'UData', dTScale*N(1), 'VData', dTScale*N(2));
        if ~skipTitle
            hTitle.String = sprintf('$\\theta = s/r = %.2f\\pi$,  Curvature $\\kappa = |d\\vec T/ds| = %.3f = 1/r$', ...
                s/r_val/pi, kappa);
            titleTime = tic;
        end

        e = [sin(s/r_val) -cos(s/r_val)];       % direction of the dashed radius
        set(hRadius, 'XData', [0 r_val*e(1)], 'YData', [0 r_val*e(2)])
        tRadius.Position = [max(r_val/2, 0.5)*e - 0.35*[-e(2) e(1)], 0];
        hDrag.update()
    end
end
