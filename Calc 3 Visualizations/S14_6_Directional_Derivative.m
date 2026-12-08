function S14_6_Directional_Derivative()
%% Demonstrates the directional derivative of a bump function at a point
%  (x,y). Click or drag on the surface to move the point, and use the
%  slider to rotate the evaluation direction (as an angle theta away from
%  the gradient direction). The blue arrow is (u_1, u_2, D_u f) for the
%  unit direction u, so it is tangent to the surface and its z-component is
%  the directional derivative D_u f = |grad f| cos(theta). Where
%  grad f = 0, theta is measured from the x-axis instead.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all
%% User parameters for math objects.
% Adjust these to modify selected math objects below.
r2 = @(x,y) x.^2 + y.^2;
f  = @(x,y) (r2(x,y) < 1) .* exp(-1./max(1 - r2(x,y), eps));  % smooth bump function (0 from the rim out)

x0     = -0.1;   % initial point
y0     = -0.5;
theta0 = 0;      % initial angle (rad) away from the gradient

max_val   = 1.4;   % domain is -max_val <= x, y <= max_val
Delta_val = 0.05;  % grid spacing for the surface mesh
zPad      = 0.1;   % vertical range = surface range plus this fraction
zLiftFrac = 0.02;  % blue arrow lifted this fraction of the height above the surface
%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')
%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Directional Derivatives on Surface', 1);
view(app.ax, -16, 47)
xlim(app.ax, max_val*[-1, 1])
ylim(app.ax, max_val*[-1, 1])
%% Optional math functions for plot computations
    function redraw(x, y, theta)
        z    = f(x,y);
        grad = Grad_f(f, [x; y]);
        % Unit direction u: the gradient direction rotated by theta
        if norm(grad) > 1e-12
            ghat = grad / norm(grad);
        else
            ghat = [1; 0];          % grad f = 0: measure theta from the x-axis
        end
        R  = [cos(theta) -sin(theta); sin(theta) cos(theta)];
        u  = R*ghat;
        Du = grad(1)*u(1) + grad(2)*u(2);           % D_u f = |grad f| cos(theta)
        set(hPt,  'XData', x, 'YData', y, 'ZData', z + zLift);
        set(hVec, 'XData', x, 'YData', y, 'ZData', z + zLift, ...
            'UData', u(1), 'VData', u(2), 'WData', Du);
        % Directions in the xy-plane (on the floor, like on a contour plot):
        % u in blue, the gradient direction in red
        set(hFloorU, 'XData', x, 'YData', y, 'ZData', zFloor, ...
            'UData', u(1), 'VData', u(2), 'WData', 0);
        set(hFloorG, 'XData', x, 'YData', y, 'ZData', zFloor, ...
            'UData', ghat(1), 'VData', ghat(2), 'WData', 0);
        set(hFloorPt, 'XData', x, 'YData', y, 'ZData', zFloor);
        title(app.ax, {sprintf('Directional Derivative at $(%.2f,%.2f)$, $\\theta=%s$: $D_{u}f = %.4f$', ...
            x, y, Pi_Label(theta, 'Dollars', false), Du), ...
            sprintf('$|\\nabla f| = %.4f$: max $D_{u}f = %.4f$, min $D_{u}f = %.4f$', ...
            norm(grad), norm(grad), -norm(grad)), ...
            'Click or drag on the surface to move the blue point'})
    end

%% Make the initial plots
[X, Y] = meshgrid(-max_val:Delta_val:max_val);
Z = f(X, Y);
surf(app.ax, X, Y, Z, 'EdgeColor', 'none')
colormap(app.ax, Pretty_Colormap('amp'))
contour3(app.ax, X, Y, Z, 20, 'k', 'LineWidth', 1)
Pretty_Plot(app.ax)
zr = [min(Z(:)), max(Z(:))];
zlim(app.ax, zr + zPad*diff(zr)*[-1 1])
zFloor = min(zlim(app.ax));                  % xy-plane the directions are drawn in
zLift  = zLiftFrac*diff(zr);                 % keeps the blue arrow above the surface

hPt  = plot3(app.ax, NaN, NaN, NaN, 'bo', 'MarkerFaceColor', 'b', ...
    'MarkerSize', 10, 'LineWidth', 2);
hVec = quiver3(app.ax, 0, 0, 0, 0, 0, 0, 1, ...
    'Color', 'b', 'LineWidth', 2, 'MaxHeadSize', 0.5);
hFloorU  = quiver3(app.ax, 0, 0, 0, 0, 0, 0, 0.5, ...
    'Color', 'b', 'LineWidth', 2, 'MaxHeadSize', 0.5);
hFloorG  = quiver3(app.ax, 0, 0, 0, 0, 0, 0, 0.5, ...
    'Color', 'r', 'LineWidth', 2, 'MaxHeadSize', 0.5, 'LineStyle', '--');
hFloorPt = plot3(app.ax, NaN, NaN, NaN, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6);

px = x0;  py = y0;   % current point
redraw(px, py, theta0)

%% Build UI: drag the point on the surface, slider for theta
Drag_Point_On_Surface(app.ax, f, max_val*[-1 1], max_val*[-1 1], @movePoint);
NumControls = 1;
thetaSlider = app.addControl('slider', '$\theta = $', 1, NumControls, @updatePlot, ...
'colOrRow', 'row', 'Default', theta0, 'Min', 0, 'Max', 2*pi, 'Number_format', 'pi');
%% Functions for UI elements
    function updatePlot(~, ~)
        redraw(px, py, thetaSlider.Value)
    end

    function movePoint(x, y)
        px = x;  py = y;
        redraw(px, py, thetaSlider.Value)
    end
end
