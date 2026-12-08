function S13_3_Curvature_Definition_Circle_Motivation()
%% Motivates the definition of curvature using a circle of adjustable
%  radius. Shows the unit tangent T and its derivative dT/ds along the
%  arc-length parameterized circle, demonstrating that kappa = 1/r.
%  The circle is parameterized by arc length s, r(s) = <r cos(s/r), r sin(s/r)>,
%  and T and dT/ds are found numerically from r(s). The s slider is the arc
%  length travelled (one lap is s = 2 pi r) and the title shows the angle
%  theta = s/r in multiples of pi. Changing r sends the point back to s = 0.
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
legend(app.ax, [hT, hN], {'$\vec{T}$', dTLabel}, 'FontSize', 16)
hTitle = title(app.ax, '');

%% Build UI
NumControls = 2;

% The slider is the arc length s travelled around the circle
sSlider = app.addControl('slider', '$s = $', 1, NumControls, @updateS, ...
    'Default', s0, 'Min', 0, 'Max', 2*pi*r_val, 'Number_format', '%.2f');

rSlider = app.addControl('slider', '$r = $', 2, NumControls, @updateR, ...
    'Default', r_val, 'Min', 0.5, 'Max', 5);

redraw(s0);

%% Functions for UI elements
    function updateS(~, ~)
        redraw(sSlider.Value);
    end

    function updateR(~, ~)
        r_val = rSlider.Value;
        rOfS  = @(s) [r_val*cos(s/r_val); r_val*sin(s/r_val)];
        Tfun  = @(s) Diff_f_unit(rOfS, s);

        % Back to s = 0; one lap is s = 2 pi r
        app.UpdateUISlider(sSlider, 0, 'Max', 2*pi*r_val);

        set(hCurve, 'XData', r_val*cosT, 'YData', r_val*sinT);
        redraw(0);
    end

    function redraw(s)
        r0    = rOfS(s);
        T     = Tfun(s);                % unit tangent
        N     = Diff_f(Tfun, s);        % dT/ds (curvature vector)
        kappa = norm(N);
        set(hPoint, 'XData', r0(1), 'YData', r0(2));
        set(hT, 'XData', r0(1), 'YData', r0(2), 'UData', T(1), 'VData', T(2));
        set(hN, 'XData', r0(1), 'YData', r0(2), 'UData', dTScale*N(1), 'VData', dTScale*N(2));
        hTitle.String = sprintf('$\\theta = s/r = %.2f\\pi$,  Curvature $\\kappa = |d\\vec T/ds| = %.3f = 1/r$', ...
            s/r_val/pi, kappa);
    end
end
