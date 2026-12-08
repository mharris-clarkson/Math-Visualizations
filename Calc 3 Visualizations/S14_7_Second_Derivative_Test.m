function S14_7_Second_Derivative_Test()
%% Interactive visualization of the second derivative test on the peaks
%  function. Shows the tangent plane or paraboloid at a moveable point,
%  with buttons to snap to local maxima, minima, and saddle points.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
f         = @peaks;
max_val   = 2;
Delta_val = 0.01;    % grid spacing used to find the critical points
Delta_plot = 0.02;   % grid spacing of the drawn surface
critTol   = 0.1;     % |grad f| below this counts as a critical point in the title
snapEdge  = 0.95*max_val;  % snap targets with |x| or |y| beyond this are ignored (edge effects)
sliderStep = 0.01;   % x0, y0 slider step
x0        = 0;
y0        = 0;
useParaboloid = false;

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Second Derivative Test Visualizer', 1);
view(app.ax, -16, 47)
xlim(app.ax, max_val*[-1, 1])
ylim(app.ax, max_val*[-1, 1])

%% Optional math functions for plot computations
% Point, tangent vectors and the local plane/paraboloid at (x,y)
    function [z, Tx, Ty, Zp, D, fxx, gradNorm] = geometry_at(x, y)
        z   = f(x, y);
        fx  = Diffx_f(f, x, y);
        fy  = Diffy_f(f, x, y);
        fxx = Diffxx_f(f, x, y);
        fyy = Diffyy_f(f, x, y);
        fxy = Diffxy_f(f, x, y);
        D        = fxx*fyy - fxy^2;          % second derivative test discriminant
        gradNorm = norm([fx, fy]);

        Tx = [1, 0, fx] / norm([1, 0, fx]);     % unit tangent vectors
        Ty = [0, 1, fy] / norm([0, 1, fy]);

        if useParaboloid
            Zp = z + fx*u + fy*v + 0.5*(fxx*u.^2 + 2*fxy*u.*v + fyy*v.^2);
        else
            Zp = z + fx*u + fy*v;
        end
    end

% Title: approximation, D, f_xx and the test's verdict
    function updateTitle(D, fxx, gradNorm)
        if useParaboloid
            approxStr = 'Tangent Paraboloid';
        else
            approxStr = 'Tangent Plane';
        end
        if gradNorm > critTol
            verdict = sprintf('not a critical point ($|\\nabla f| = %.2f$)', gradNorm);
        elseif D < 0
            verdict = 'saddle point ($D < 0$)';
        elseif D > 0 && fxx < 0
            verdict = 'local max ($D > 0$, $f_{xx} < 0$)';
        elseif D > 0
            verdict = 'local min ($D > 0$, $f_{xx} > 0$)';
        else
            verdict = 'test inconclusive ($D = 0$)';
        end
        title(app.ax, {['Second Derivative Test --- ' approxStr], ...
            sprintf('$D = f_{xx}f_{yy} - f_{xy}^2 = %.2f$, $f_{xx} = %.2f$: %s', D, fxx, verdict), ...
            'Click or drag on the surface to move the black point'})
    end

%% Make the initial plots
% Fine grid for finding critical points, coarser grid for drawing
[X, Y] = meshgrid(-max_val:Delta_val:max_val);
Z = f(X, Y);
[Xs, Ys] = meshgrid(-max_val:Delta_plot:max_val);
Zs = f(Xs, Ys);
surf(app.ax, Xs, Ys, Zs, 'EdgeColor', 'none', 'FaceAlpha', 0.5)
colormap(app.ax, parula)
contour3(app.ax, Xs, Ys, Zs, 20, 'k', 'LineWidth', 1)
Pretty_Plot(app.ax)

tp_size = 0.25;
[u, v]  = meshgrid(linspace(-tp_size, tp_size, 12));

[z0, Tx, Ty, Zp, D0, fxx0, g0] = geometry_at(x0, y0);
hPt = plot3(app.ax, x0, y0, z0, 'ko', 'MarkerSize', 8, ...
    'LineWidth', 2, 'MarkerFaceColor', 'k');
hVx = quiver3(app.ax, x0, y0, z0, Tx(1), Tx(2), Tx(3), 0, 'r', 'LineWidth', 2);
hVy = quiver3(app.ax, x0, y0, z0, Ty(1), Ty(2), Ty(3), 0, 'b', 'LineWidth', 2);
hTp = surf(app.ax, x0+u, y0+v, Zp, ...
    'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', [0.4 0.4 0.4]);
updateTitle(D0, fxx0, g0)

%% Precompute critical points for snap buttons
% Candidates: grid points where |grad f| has a local minimum. Each is refined
% with Newton steps on grad f = 0, then classified by the second derivative test.
[fx_g, fy_g] = Grad_f(f, X, Y);
[~, gradMin] = Local_Extrema_2D(hypot(fx_g, fy_g));
crit = refineCritical([X(gradMin), Y(gradMin)]);
if isempty(crit)
    maxList = zeros(0,2); minList = zeros(0,2); saddleList = zeros(0,2);
else
    Dc = Diffxx_f(f, crit(:,1), crit(:,2)).*Diffyy_f(f, crit(:,1), crit(:,2)) ...
        - Diffxy_f(f, crit(:,1), crit(:,2)).^2;
    fxxc = Diffxx_f(f, crit(:,1), crit(:,2));
    maxList    = sortByValue(crit(Dc > 0 & fxxc < 0, :), 'descend');
    minList    = sortByValue(crit(Dc > 0 & fxxc > 0, :), 'ascend');
    saddleList = sortByValue(crit(Dc < 0, :), 'ascend');
end

maxIndex    = 1;
minIndex    = 1;
saddleIndex = 1;

%% Build UI
NumControls = 6;

xSlider = app.addControl('slider', '$x_0 = $', 1, NumControls, @updatePlot, ...
    'Default', x0, 'Min', -max_val, 'Max', max_val, 'Step', sliderStep);

ySlider = app.addControl('slider', '$y_0 = $', 2, NumControls, @updatePlot, ...
    'Default', y0, 'Min', -max_val, 'Max', max_val, 'Step', sliderStep);

btnToggle = app.addControl('button', '', 3, NumControls, ...
    @toggleApprox, 'ColorChange', true, ...
    'Toggle', ["Tangent Plane", "Tangent Paraboloid"]);

btnMax    = app.addControl('button', 'Snap: Local Max',    4, NumControls, @goToMax);
btnMin    = app.addControl('button', 'Snap: Local Min',    5, NumControls, @goToMin);
btnSaddle = app.addControl('button', 'Snap: Saddle Point', 6, NumControls, @goToSaddle);

% Click or drag on the surface to move the point (sliders follow)
Drag_Point_On_Surface(app.ax, f, max_val*[-1 1], max_val*[-1 1], @dragPoint);

%% Functions for UI elements
% Newton iteration on grad f = 0 from each start, keep converged in-domain
% points and remove duplicates
    function P = refineCritical(P0)
        P = zeros(0,2);
        for k = 1:size(P0,1)
            p = P0(k,:)';
            for it = 1:20
                g = Grad_f(f, p);
                H = [Diffxx_f(f,p(1),p(2)), Diffxy_f(f,p(1),p(2)); ...
                     Diffxy_f(f,p(1),p(2)), Diffyy_f(f,p(1),p(2))];
                if any(~isfinite(H(:))) || abs(det(H)) < 1e-8, break, end
                dp = -H\g;
                p = p + dp;
                if norm(dp) < 1e-8 || any(abs(p) > max_val), break, end
            end
            if any(abs(p) > max_val) || norm(Grad_f(f, p)) > 1e-3, continue, end
            if isempty(P) || all(vecnorm(P - p', 2, 2) > 1e-3)
                P(end+1,:) = p'; %#ok<AGROW>
            end
        end
    end

% Snap targets away from the edge, ordered by the value of f at each point
    function L = sortByValue(L, direction)
        L(any(abs(L) > snapEdge, 2), :) = [];
        [~, order] = sort(f(L(:,1), L(:,2)), direction);
        L = L(order, :);
    end

    function dragPoint(x, y)
        xSlider.Value = x;   % slider labels update on Value change
        ySlider.Value = y;
        updatePlot()
    end

    function toggleApprox(~, ~)
        useParaboloid = logical(btnToggle.Value);
        updatePlot()
    end

    function goToMax(~, ~)
        if isempty(maxList); return; end
        xSlider.Value = maxList(maxIndex, 1);
        ySlider.Value = maxList(maxIndex, 2);
        btnMax.String = sprintf('Snap: Local Max (%d of %d)', maxIndex, size(maxList,1));
        maxIndex = mod(maxIndex, size(maxList,1)) + 1;
        updatePlot()
    end

    function goToMin(~, ~)
        if isempty(minList); return; end
        xSlider.Value = minList(minIndex, 1);
        ySlider.Value = minList(minIndex, 2);
        btnMin.String = sprintf('Snap: Local Min (%d of %d)', minIndex, size(minList,1));
        minIndex = mod(minIndex, size(minList,1)) + 1;
        updatePlot()
    end

    function goToSaddle(~, ~)
        if isempty(saddleList); return; end
        xSlider.Value = saddleList(saddleIndex, 1);
        ySlider.Value = saddleList(saddleIndex, 2);
        btnSaddle.String = sprintf('Snap: Saddle Point (%d of %d)', saddleIndex, size(saddleList,1));
        saddleIndex = mod(saddleIndex, size(saddleList,1)) + 1;
        updatePlot()
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        x = xSlider.Value;
        y = ySlider.Value;
        [z, Tx, Ty, Zp, D, fxx, gradNorm] = geometry_at(x, y);
        set(hPt, 'XData', x, 'YData', y, 'ZData', z);
        set(hVx, 'XData', x, 'YData', y, 'ZData', z, ...
            'UData', Tx(1), 'VData', Tx(2), 'WData', Tx(3));
        set(hVy, 'XData', x, 'YData', y, 'ZData', z, ...
            'UData', Ty(1), 'VData', Ty(2), 'WData', Ty(3));
        set(hTp, 'XData', x+u, 'YData', y+v, 'ZData', Zp);
        updateTitle(D, fxx, gradNorm)
    end
end