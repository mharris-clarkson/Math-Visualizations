function S14_4_Tangent_Plane_Fails()
%% Shows that partial derivatives can exist at a point (0,0) yet the
%  tangent plane still fails to describe the surface, because the function
%  f(x,y) = x^2*y/(x^2+y^2) is not differentiable at the origin.
%  The diagonal button adds the curve over y = x, z = x/2: its tangent line
%  has slope 1/2 but the "tangent plane" z = 0 predicts slope 0, so the
%  plane misses a tangent direction of the surface. The camera also swings
%  to a side view (and back) so the mismatch of slopes is easy to see.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
zfun = @(x,y) x.^2 .* y ./ (x.^2 + y.^2);
u    = [1; 1]/sqrt(2);      % direction of the diagonal curve
sideView = [45 0];          % [azimuth elevation] used while the diagonal is shown

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Tangent Plane Fails: $z = x^2y/(x^2+y^2)$', 1);
view(app.ax, 3)
title(app.ax, app.fig.Name)
[az0, el0] = view(app.ax);
prevView = [az0 el0];       % camera to return to when the diagonal is hidden

%% Make the initial plots
[xg, yg] = meshgrid(-1:0.01:1);
zg = zfun(xg, yg);
zg(isnan(zg)) = 0;
surf(app.ax, xg, yg, zg, 'EdgeColor', 'none');
Pretty_Plot(app.ax)
Pretty_Color_Centered(app.ax, zg, 'colorbar', 'off')

plot3(app.ax, 0, 0, 0, 'ko', 'MarkerSize', 12, 'MarkerFaceColor', 'g')

% Traces along the x and y axes
t   = linspace(-1, 1, 400);
C1  = @(t) [t;   0*t; zfun(t, 0)];
C2  = @(t) [0*t;   t; zfun(0, t)];
C1p = C1(t); C2p = C2(t);
plot3(app.ax, C1p(1,:), C1p(2,:), C1p(3,:), 'r', 'LineWidth', 2)
plot3(app.ax, C2p(1,:), C2p(2,:), C2p(3,:), 'b', 'LineWidth', 2)

%% Precompute math for updates
% Tangent plane at the origin from the gradient (both partials are 0 here)
z0       = zfun(0, 0);              % 0/0 -> NaN, but the surface is 0 there
if isnan(z0), z0 = 0; end
[fx, fy] = Grad_f(zfun, 0, 0);
s  = [-1 1];
p1 = s.*Diff_f_unit(C1, 0);
p2 = s.*Diff_f_unit(C2, 0);
% Trace over the diagonal y = x (direction u) and its tangent line
C3  = @(t) [u(1)*t; u(2)*t; zfun(u(1)*t, u(2)*t)];
C3p = C3(t);
p3  = s.*Diff_f_unit(C3, 0);
[xp, yp] = meshgrid([-1 1]);
% Directional derivative along u from the curve: f(s u) = s/(2 sqrt 2),
% against the value the tangent plane predicts, grad f . u
DuDiag  = Diff_f(@(r) zfun(u(1)*r, u(2)*r), 0);
GradDotU = [fx fy]*u;

hT1 = plot3(app.ax, p1(1,:), p1(2,:), z0 + p1(3,:), 'g', 'LineWidth', 2, 'Visible', 'off');
hT2 = plot3(app.ax, p2(1,:), p2(2,:), z0 + p2(3,:), 'g', 'LineWidth', 2, 'Visible', 'off');
hC3 = plot3(app.ax, C3p(1,:), C3p(2,:), C3p(3,:), 'm', 'LineWidth', 2, 'Visible', 'off');
hT3 = plot3(app.ax, p3(1,:), p3(2,:), z0 + p3(3,:), 'm--', 'LineWidth', 2, 'Visible', 'off');
hPlane = surf(app.ax, xp, yp, z0 + fx*xp + fy*yp, ...
    'FaceAlpha', 0.5, 'EdgeColor', 'none', 'FaceColor', [0 0.6 0], 'Visible', 'off');

%% Build UI
NumControls = 3;

btnTangent = app.addControl('button', '', 1, NumControls, ...
    @updatePlot, 'ColorChange', true, 'Toggle', ["Show Tangent Lines", "Hide Tangent Lines"]);

btnPlane = app.addControl('button', '', 2, NumControls, ...
    @updatePlot, 'ColorChange', true, 'Toggle', ["Show Tangent Plane", "Hide Tangent Plane"]);

btnDiag = app.addControl('button', '', 3, NumControls, ...
    @toggleDiagonal, 'ColorChange', true, ...
    'Toggle', ["Show Diagonal Curve", "Hide Diagonal Curve"]);

%% Main Draw update function.
    function toggleDiagonal(~, ~)
        % Swing to a side view with the diagonal, back to the old view without
        if btnDiag.Value
            [az, el] = view(app.ax);
            prevView = [az el];
            updatePlot()
            Animate_View(app.ax, sideView(1), sideView(2))
        else
            updatePlot()
            Animate_View(app.ax, prevView(1), prevView(2))
        end
    end

    function updatePlot(~, ~)
        set([hC3 hT3], 'Visible', onoff(btnDiag.Value))
        set([hT1 hT2], 'Visible', onoff(btnTangent.Value))
        hPlane.Visible = onoff(btnPlane.Value);
        if btnDiag.Value
            title(app.ax, {app.fig.Name, sprintf(['Along $y = x$: $D_{\\mathbf{u}}f(0,0) = %.3f$, ' ...
                'but the plane predicts $\\nabla f\\cdot\\mathbf{u} = %.3f$'], DuDiag, GradDotU)})
        else
            title(app.ax, app.fig.Name)
        end
    end
end
