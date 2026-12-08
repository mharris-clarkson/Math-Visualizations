function S14_3_partial_derivatives()
%% Visualizes partial derivatives as tangent vectors on a surface z = f(x,y).
%  Click or drag on the surface to move the base point (x0, y0); the
%  partial derivative arrows (blue: x direction, green: y direction)
%  update live, and the title gives f_x and f_y at the point (the slopes
%  of the two arrows). Dotted rise-over-run triangles show the meaning:
%  a horizontal run Delta x (Delta y) at height f(x0,y0) and the rise
%  Delta z up to the tangent line, so Delta z / Delta x = f_x.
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
run_len   = 0.8;    % starting length of the horizontal runs Delta x = Delta y
run_min   = 0.02;   % slider range of the run length
run_max   = 2;

x0 = -1;   % initial base point
y0 = 1;

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Partial Derivatives', 1);
view(app.ax, -16, 47)
xlim(app.ax, max_val*[-1, 1])
ylim(app.ax, max_val*[-1, 1])

%% Optional math functions for plot computations
% Point on the surface, the partials and the tangents in the x and y
% directions over a run of run_len (so each arrow is the hypotenuse of its
% rise-over-run triangle)
    function [z, vx, vy, fx, fy] = partials_at(x, y)
        z  = f(x, y);
        [fx, fy] = Grad_f(f, x, y);

        vx = run_len*[1, 0, fx];
        vy = run_len*[0, 1, fy];
    end

% Move the base point, rise-over-run triangles and labels to (x, y, z)
    function setTriangles(x, y, z, vx, vy)
        zr  = diff(zlim(app.ax));                % offsets scale with the z-range
        lft = 0.04*zr;                           % label drop below the point
        gap = 0.08*run_len;                      % label spacing from the lines
        set(hPt, 'XData', x, 'YData', y, 'ZData', z);

        % Horizontal runs at constant height z = f(x0,y0)
        set(hRunX, 'XData', x + [0 vx(1)], 'YData', [y y], 'ZData', [z z]);
        set(hRunY, 'XData', [x x], 'YData', y + [0 vy(2)], 'ZData', [z z]);
        % Vertical rises from the end of each run to the tangent line
        set(hRiseX, 'XData', x + vx(1)*[1 1], 'YData', [y y], 'ZData', z + [0 vx(3)]);
        set(hRiseY, 'XData', [x x], 'YData', y + vy(2)*[1 1], 'ZData', z + [0 vy(3)]);

        set(tDx,  'Position', [x + vx(1)/2, y - gap, z - lft]);
        set(tDy,  'Position', [x - gap, y + vy(2)/2, z - lft]);
        set(tDzx, 'Position', [x + vx(1) + gap, y, z + vx(3)/2]);
        set(tDzy, 'Position', [x, y + vy(2) + gap, z + vy(3)/2]);
    end

    function setTitle(x, y, fx, fy)
        title(app.ax, {sprintf(['Partial derivatives at $(%.2f, %.2f)$: $\\quad$ ' ...
            '$f_x = \\lim_{\\Delta x \\to 0} \\frac{\\Delta z_x}{\\Delta x} = %.3f$ (blue), $\\quad$ ' ...
            '$f_y = \\lim_{\\Delta y \\to 0} \\frac{\\Delta z_y}{\\Delta y} = %.3f$ (green)'], x, y, fx, fy), ...
            'Click or drag on the surface to move the black point'})
    end

%% Make the initial plots
xc = x0;  yc = y0;                                       % current base point
[X, Y] = meshgrid(linspace(-max_val, max_val, n_pts));   % grid computed once
Z = f(X, Y);
surf(app.ax, X, Y, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.55, ...
    'FaceLighting', 'none')
colormap(app.ax, Pretty_Colormap('amp'))
Pretty_Plot(app.ax)
zr = [min(Z(:)), max(Z(:))];
zlim(app.ax, zr + 0.05*diff(zr)*[-1 1])

[z0, vx, vy, fx0, fy0] = partials_at(x0, y0);
setTitle(x0, y0, fx0, fy0)
colX = [0 0 1];  colY = [0 0.6 0];
hVx = quiver3(app.ax, x0, y0, z0, vx(1), vx(2), vx(3), ...
    0, 'Color', colX, 'LineWidth', 2, 'MaxHeadSize', 0.5);
hVy = quiver3(app.ax, x0, y0, z0, vy(1), vy(2), vy(3), ...
    0, 'Color', colY, 'LineWidth', 2, 'MaxHeadSize', 0.5);

% Rise-over-run triangles: dotted runs at height f(x0,y0) and dotted rises
% to the tangent lines (moved into place by setTriangles)
hRunX  = plot3(app.ax, NaN, NaN, NaN, ':', 'Color', colX, 'LineWidth', 2);
hRunY  = plot3(app.ax, NaN, NaN, NaN, ':', 'Color', colY, 'LineWidth', 2);
hRiseX = plot3(app.ax, NaN, NaN, NaN, ':', 'Color', colX, 'LineWidth', 2);
hRiseY = plot3(app.ax, NaN, NaN, NaN, ':', 'Color', colY, 'LineWidth', 2);
tDx  = text(app.ax, NaN, NaN, NaN, '$\Delta x$',   'FontSize', 18, 'Color', colX, 'HorizontalAlignment', 'center');
tDy  = text(app.ax, NaN, NaN, NaN, '$\Delta y$',   'FontSize', 18, 'Color', colY, 'HorizontalAlignment', 'center');
tDzx = text(app.ax, NaN, NaN, NaN, '$\Delta z_x$', 'FontSize', 18, 'Color', colX);
tDzy = text(app.ax, NaN, NaN, NaN, '$\Delta z_y$', 'FontSize', 18, 'Color', colY);

% Base point drawn last, exactly on the surface at z = f(a,b)
hPt = plot3(app.ax, NaN, NaN, NaN, 'ko', 'MarkerSize', 10, 'LineWidth', 2, ...
    'MarkerFaceColor', 'k', 'Clipping', 'off');
setTriangles(x0, y0, z0, vx, vy)

%% Build UI: drag the point on the surface
Drag_Point_On_Surface(app.ax, f, max_val*[-1 1], max_val*[-1 1], @updatePlot);

%% Main Draw update function.
    function updatePlot(x, y)
        xc = x;  yc = y;
        [z, vx, vy, fx, fy] = partials_at(x, y);
        setTitle(x, y, fx, fy)
        setTriangles(x, y, z, vx, vy)
        set(hVx, 'XData', x, 'YData', y, 'ZData', z, ...
            'UData', vx(1), 'VData', vx(2), 'WData', vx(3));
        set(hVy, 'XData', x, 'YData', y, 'ZData', z, ...
            'UData', vy(1), 'VData', vy(2), 'WData', vy(3));
    end
end
