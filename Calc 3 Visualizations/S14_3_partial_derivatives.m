function S14_3_partial_derivatives()
%% Visualizes the limit definition of the partial derivatives of z = f(x,y).
%  Blue (x direction) and green (y direction) show the same picture:
%   - solid curve:   the slice of the surface through the black point
%   - arrow:         the secant from the black point through the surface
%                    point a step h away, (x+h, y) or (x, y+h)
%   - dotted lines:  its rise-over-run triangle, run h and rise
%                    f(x+h,y) - f(x,y) or f(x,y+h) - f(x,y)
%   - dashed line:   the tangent line, with slope f_x or f_y
%  Drag the h slider to 0: the secants turn into the tangents and the
%  difference quotients in the title turn into f_x and f_y.
%  Click or drag on the surface to move the black point.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% The z-limits of the plot come from the initial surface Z = f(X,Y) below,
% so a new f is framed automatically (but not re-framed while running).
f   = @(x,y) x.^2+y.^2;   % paraboloid

max_val   = 2.5;
n_pts     = 181;    % mesh points per axis
h0        = 1;      % starting step h
h_max     = 1.2;    % largest step h
arrow_run = 1.6;    % horizontal length of the arrows (shorter near the top of the plot)
arrow_min = 0.4;    % but never shorter than this
tan_run   = 1.6;    % the tangent lines reach this far on both sides

x0 = -1;   % initial base point
y0 = 1;

dragHint = 'Click or drag to move the black point';

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Partial Derivatives', 1);
view(app.ax, -16, 45)
app.ax.Position(4) = 0.65;     % room for the three title lines

%% Make the initial plots
xc = x0;  yc = y0;                          % current base point
s  = linspace(-max_val, max_val, n_pts);    % grid computed once
[X, Y] = meshgrid(s, s);
Z = f(X, Y);
surf(app.ax, X, Y, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.55, ...
    'FaceLighting', 'none')
colormap(app.ax, Pretty_Colormap('amp'))
Pretty_Plot(app.ax)
zr = [min(Z(:)), max(Z(:))];
zlim(app.ax, zr + 0.05*diff(zr)*[-1 1])
xlim(app.ax, max_val*[-1, 1])     % fixed, so the axes stay put during a drag
ylim(app.ax, max_val*[-1, 1])
gap = 0.04*diff(zr);       % label spacing from the triangles

% One set of objects per direction, moved into place by updatePlot
hX = makeDirection([0 0 1],   '$f(x+h,y)-f(x,y)$');
hY = makeDirection([0 0.6 0], '$f(x,y+h)-f(x,y)$');

% Base point drawn last, exactly on the surface
hPt = plot3(app.ax, NaN, NaN, NaN, 'ko', 'MarkerSize', 10, 'LineWidth', 2, ...
    'MarkerFaceColor', 'k', 'Clipping', 'off');

%% Build UI: a slider for h, and drag the point on the surface
hSlider = app.addControl('slider', '$h = $', 1, 1, @(~,~) updatePlot(), ...
    'Default', h0, 'Min', 0, 'Max', h_max, 'Step', 0.01, ...
    'LimitLabel', '$h \to 0$', 'LimitAt', "min", 'LimitValue', 0);
Drag_Point_On_Surface(app.ax, f, max_val*[-1 1], max_val*[-1 1], @movePoint);

updatePlot()

%% Functions that build and move the plot objects
% Slice curve, tangent, secant arrow, triangle and labels in one colour
    function H = makeDirection(col, riseText)
        H.slice = plot3(app.ax, NaN, NaN, NaN, '-',  'Color', col, 'LineWidth', 1.5);
        H.tan   = plot3(app.ax, NaN, NaN, NaN, '--', 'Color', col, 'LineWidth', 1.5);
        H.tri   = plot3(app.ax, NaN, NaN, NaN, ':',  'Color', col, 'LineWidth', 2);
        H.sec   = quiver3(app.ax, NaN, NaN, NaN, NaN, NaN, NaN, 0, ...
            'Color', col, 'LineWidth', 3, 'MaxHeadSize', 0.3, 'Clipping', 'off');
        H.pt    = plot3(app.ax, NaN, NaN, NaN, 'o', 'Color', col, ...
            'MarkerSize', 9, 'MarkerFaceColor', col);
        H.run   = text(app.ax, NaN, NaN, NaN, '$h$', 'FontSize', 20, ...
            'Color', col, 'HorizontalAlignment', 'center');
        H.rise  = text(app.ax, NaN, NaN, NaN, riseText, 'FontSize', 18, ...
            'Color', col, 'VerticalAlignment', 'bottom');
    end

% Move one direction. d = [1 0] for x and [0 1] for y, p = [x y z] is the
% base point, zh the height at the step h, q the slope of the secant and
% m the slope of the tangent
    function setDirection(H, d, p, h, zh, q, m)
        xs = p(1)*(1 - d(1)) + s*d(1);       % slice through the base point
        ys = p(2)*(1 - d(2)) + s*d(2);
        set(H.slice, 'XData', xs, 'YData', ys, 'ZData', f(xs, ys))

        T = p + tan_run*[-1; 1]*[d, m];
        set(H.tan, 'XData', T(:,1), 'YData', T(:,2), 'ZData', T(:,3))

        % Arrow: past the surface point, but not up into the title
        room = (zr(2) - p(3))/max(q, eps);
        v = min(arrow_run, max([h, arrow_min, room]))*[d, q];
        set(H.sec, 'XData', p(1), 'YData', p(2), 'ZData', p(3), ...
            'UData', v(1), 'VData', v(2), 'WData', v(3))

        % Triangle: along the run at height f(x,y), then up to the surface
        B = p + [h*d, 0];                    % end of the run
        Q = [B(1:2), zh];                    % surface point a step h away
        set(H.tri, 'XData', [p(1) B(1) Q(1)], 'YData', [p(2) B(2) Q(2)], ...
            'ZData', [p(3) B(3) Q(3)])
        set(H.pt, 'XData', Q(1), 'YData', Q(2), 'ZData', Q(3))
        side = 1 - 2*(zh >= p(3));           % h goes on the side away from the arrow
        H.run.Position  = (p + B)/2 + [0 0 side*gap];
        H.rise.Position = [Q(1:2), max(B(3), Q(3)) + gap];
        set([H.tri, H.pt, H.run, H.rise], 'Visible', h > 0)
    end

% Called while the black point is dragged
    function movePoint(x, y)
        xc = x;  yc = y;
        updatePlot()
    end

%% Main Draw update function.
    function updatePlot()
        h = app.getValue(hSlider);           % 0 at the limit h -> 0

        % Keep x+h and y+h on the plotted surface
        x = min(xc, max_val - h);
        y = min(yc, max_val - h);
        z = f(x, y);
        [fx, fy] = Grad_f(f, x, y);

        zx = f(x + h, y);
        zy = f(x, y + h);
        if app.isAtLimit(hSlider)
            qx = fx;  qy = fy;               % the secants are now the tangents
            hint = ['The secants are now the tangents. ' dragHint];
            line1 = sprintf('$f_x(%.2f,%.2f) = \\lim_{h \\to 0} \\frac{f(x+h,y)-f(x,y)}{h} = %.3f$ (blue)', x, y, fx);
            line2 = sprintf('$f_y(%.2f,%.2f) = \\lim_{h \\to 0} \\frac{f(x,y+h)-f(x,y)}{h} = %.3f$ (green)', x, y, fy);
        else
            qx = (zx - z)/h;  qy = (zy - z)/h;
            hint = ['Arrows: secants, dashed: tangents. ' dragHint];
            line1 = sprintf('$\\frac{f(x+h,y)-f(x,y)}{h} = %.3f, \\quad f_x(%.2f,%.2f) = %.3f$ (blue)', qx, x, y, fx);
            line2 = sprintf('$\\frac{f(x,y+h)-f(x,y)}{h} = %.3f, \\quad f_y(%.2f,%.2f) = %.3f$ (green)', qy, x, y, fy);
        end
        title(app.ax, {line1, line2})
        subtitle(app.ax, hint)

        set(hPt, 'XData', x, 'YData', y, 'ZData', z)
        setDirection(hX, [1 0], [x y z], h, zx, qx, fx)
        setDirection(hY, [0 1], [x y z], h, zy, qy, fy)
    end
end
