function S14_6_Gradient_Descent()
%% Demonstrates gradient descent (or ascent) on a surface. A slider controls
%  the number of steps taken from the initial point, and the path traced so
%  far is drawn over the contour plot. The path crosses the level curves at
%  right angles because the gradient is perpendicular to them.
%
%  One toggle button switches between gradient descent and gradient ascent.
%  A second toggle button switches the step rule between
%    - fixed length steps:    x_new = x -/+ Deltax * grad f / |grad f|
%    - steps proportional to the gradient (true gradient descent):
%                             x_new = x -/+ alpha * grad f
%  With the second rule the steps shrink as the gradient goes to zero, so
%  the path settles at a critical point instead of hopping around it.
%
%  The red arrow shows the next step, drawn 10 times longer. A third button
%  picks a new random starting point in the domain.
%
%  In the top view, drag the magenta diamond to choose the starting point.
%  A magenta line shows the whole path while it is dragged, to find which
%  valley (or peak) each start leads to. It stays until the slider moves.
%  In the 3D view dragging turns the plot instead.
%
%  The plot is 3D: the surface z = f(x,y) is colored in bands like a filled
%  contour plot and the path sits on the surface. It starts in the top view
%  (looks like a contour plot), can be rotated with the mouse, and the
%  "3D View" button smoothly turns the camera to a 3D view and back.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
f = @(x,y) 3*(1-x).^2.*exp(-(x.^2) - (y+1).^2) ...
   - 10*(x/5 - x.^3 - y.^5).*exp(-x.^2-y.^2) ...
   - 1/3*exp(-(x+1).^2 - y.^2);

x0     = [-0.3; 0.2];  % initial point [x; y]
Deltax = 0.05;         % step length for the fixed length rule
alpha  = 0.02;         % step factor for the proportional rule
nStepsMax  = 100;      % largest number of steps on the slider
arrowScale = 10;       % next-step arrow drawn this many times longer
nLevels    = 40;       % contour levels
xlims  = [-3, 3];
ylims  = [-3, 3];
startMargin = 0.1;     % random starts keep this fraction away from the edges
dragMargin  = 0.01;    % a dragged start keeps this fraction away from the edges
grabRadius  = 0.06;    % how near the diamond a click grabs it (fraction of the plot)
titleWait   = 0.2;     % seconds between title updates while dragging (LaTeX is slow)
titleMoves  = 4;       % and at least this many mouse moves between them
view3D      = [-37.5, 30];  % [azimuth elevation] of the 3D view (top view is [0 90])
zBoxRatio   = 0.6;     % height of the 3D box relative to its width

useAscent       = false;  % false = descent, true = ascent
useProportional = false;  % false = fixed length steps, true = steps proportional to grad f
flatArrow       = false;  % true in the 3D view (horizontal arrow), false in the top view (tilted arrow)

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Gradient Descent', 1);

%% Optional math functions for plot computations
% One step from a point with gradient grad, using the current settings
    function step = step_from_grad(grad)
        dir = 2*double(useAscent) - 1;        % +1 ascent, -1 descent
        if useProportional
            step = dir * alpha * grad;
        else
            step = dir * Deltax * grad / max(norm(grad), eps);
        end
    end

% Whole path, computed once: column k+1 is the point after k steps (zP = f on
% the path), G and S are the gradient and the next step at each point. The
% path stops when a step would leave the domain: nMax is the number of steps
% that stay inside (columns after nMax + 1 are NaN).
    function [P, zP, G, S, nMax] = compute_path()
        P = NaN(2, nStepsMax + 1);
        G = P;
        S = P;
        P(:, 1) = x0;
        nMax = nStepsMax;
        for k = 1:nStepsMax + 1
            G(:, k) = Grad_f(f, P(:, k));
            S(:, k) = step_from_grad(G(:, k));
            if k > nStepsMax, break, end
            Pnext = P(:, k) + S(:, k);
            if Pnext(1) < xlims(1) || Pnext(1) > xlims(2) || ...
                    Pnext(2) < ylims(1) || Pnext(2) > ylims(2)
                nMax = k - 1;                 % this step would leave the domain
                break
            end
            P(:, k+1) = Pnext;
        end
        zP = f(P(1, :), P(2, :));             % one vectorized call
    end

%% Make the initial plots
res = 200;
[xGrid, yGrid] = meshgrid(linspace(xlims(1), xlims(2), res), ...
                           linspace(ylims(1), ylims(2), res));
zGrid = f(xGrid, yGrid);
zlims = [min(zGrid(:)), max(zGrid(:))];
zSpan = max(diff(zlims), eps);
zLift = 0.01*zSpan;                           % keeps the path above the surface

% Level curves on the surface (lifted a hair so they are not hidden by it)
[~, hCont] = contour3(app.ax, xGrid, yGrid, zGrid + zLift/5, nLevels, ...
    'k', 'LineWidth', 0.5);
levels = hCont.LevelList - zLift/5;          % levels of f itself

% Surface colored in bands between the levels so the top view looks like
% the filled contour plot
bandIdx = discretize(zGrid, [levels, Inf]);
bandIdx(isnan(bandIdx)) = 1;                  % below the lowest level
surf(app.ax, xGrid, yGrid, zGrid, levels(bandIdx), ...
    'FaceColor', 'flat', 'EdgeColor', 'none');
colormap(app.ax, Pretty_Colormap('balance'))
clim(app.ax, max(abs(zGrid(:)))*[-1, 1])
colorbar(app.ax)
Pretty_Plot(app.ax)

% Path so far, start point, current point and next-step arrow (on the surface)
hTrail = plot3(app.ax, NaN, NaN, NaN, 'k.-', 'LineWidth', 1.5, 'MarkerSize', 12);
hFull  = plot3(app.ax, NaN, NaN, NaN, 'm-', 'LineWidth', 2.5);   % whole path while dragging
hStart = plot3(app.ax, NaN, NaN, NaN, 'kd', ...
    'MarkerFaceColor', 'm', 'MarkerSize', 14, 'LineWidth', 1);
hPoint = plot3(app.ax, NaN, NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 8);
hArrow = quiver3(app.ax, 0, 0, 0, 0, 0, 0, 0, ...
    'Color', 'r', 'LineWidth', 2, 'MaxHeadSize', 2);

% x and y equal, z scaled so the 3D box has a sensible height
xyWidth = max(diff(xlims), diff(ylims));
daspect(app.ax, [1, 1, zSpan/(zBoxRatio*xyWidth)])
xlim(app.ax, xlims); ylim(app.ax, ylims); zlim(app.ax, zlims + [0, zLift])
view(app.ax, 0, 90)

%% Precompute math for updates
tArrow   = linspace(1/15, 1, 15);             % sample points along the arrow (fraction of its length)
arrowTilt = 0.3;                              % extra upward tilt (rise per unit run as drawn)
zPerXY   = zSpan/(zBoxRatio*xyWidth);         % data z units per displayed x-y unit
[Path, zPath, Grads, Steps, nMax] = compute_path();

%% State for dragging the start point
dragOn   = false;                             % true when the diamond can be dragged (top view)
dragBusy = false;                             % true while a mouse move is handled
showFull = false;                             % true when the whole path is shown
nWanted  = 0;                                 % steps picked with the slider, kept while dragging
tTitle   = tic;                               % time since the title was last drawn
nMoves   = 0;                                 % mouse moves since then

%% Build UI
NumControls = 5;

nSlider = app.addControl('slider', 'Steps $=$ ', 1, NumControls, @updatePlot, ...
    'Default', 0, 'Min', 0, 'Max', max(nMax, 1), 'Number_format', '%d', 'colOrRow', 'row');

btnMode = app.addControl('button', '', 2, NumControls, ...
    @toggleMode, 'ColorChange', true, 'colOrRow', 'row', ...
    'Toggle', ["Gradient Descent", "Gradient Ascent"]);

btnRule = app.addControl('button', '', 3, NumControls, ...
    @toggleRule, 'ColorChange', true, 'colOrRow', 'row', ...
    'Toggle', ["Step: Fixed Length", "Step: $\propto \nabla f$"]);

app.addControl('button', 'New Random Start', 4, NumControls, ...
    @randomStart, 'colOrRow', 'row');

btnView = app.addControl('button', '', 5, NumControls, ...
    @toggleView, 'colOrRow', 'row', ...
    'Toggle', ["3D View", "Top View"]);

% Opens in the top view, so the start point can be dragged right away
setDrag(true)
redraw(0)

%% Functions for UI elements
    function toggleMode(~, ~)
        useAscent = logical(btnMode.Value);
        restart()
    end

    function toggleRule(~, ~)
        useProportional = logical(btnRule.Value);
        restart()
    end

    function randomStart(~, ~)
        mx = startMargin*diff(xlims);
        my = startMargin*diff(ylims);
        x0 = [xlims(1) + mx + rand*(diff(xlims) - 2*mx); ...
              ylims(1) + my + rand*(diff(ylims) - 2*my)];
        restart()
    end

    % Smoothly turn the camera between the top view and the 3D view
    function toggleView(~, ~)
        flatArrow = logical(btnView.Value);       % flat arrow in 3D, tilted in top view
        setDrag(false)
        redraw(round(nSlider.Value))
        if flatArrow
            Animate_View(app.ax, view3D(1), view3D(2))
        else
            Animate_View(app.ax, 0, 90)
            if ~isvalid(app.ax), return, end      % figure closed while turning
            setDrag(true)
            redraw(round(nSlider.Value))
        end
    end

    % Top view: the mouse drags the start point. 3D view: it turns the plot.
    % Scrolling zooms in both. (Built-in axes interactions rather than
    % rotate3d mode, which would block clicks on the LaTeX buttons/sliders.)
    function setDrag(on)
        dragOn = on;
        if on
            xlabel(app.ax, '$x$ \quad (drag the magenta diamond to move the start point)')
            Drag_Control_Points(app.ax, hStart, @moveStart, 'GrabRadius', grabRadius, ...
                'XLims', xlims + dragMargin*diff(xlims)*[1 -1], ...
                'YLims', ylims + dragMargin*diff(ylims)*[1 -1], ...
                'UpdatePoints', false, 'OnRelease', @endDrag, 'RestFcn', @showNumbers)
            app.ax.Interactions = zoomInteraction;
        else
            xlabel(app.ax, '$x$')
            app.ax.ButtonDownFcn = '';
            app.ax.Interactions = [rotateInteraction, zoomInteraction];
        end
        enableDefaultInteractivity(app.ax)
    end

    % Called on every mouse move while the diamond is dragged
    function moveStart(~, x, y)
        if dragBusy, return, end                  % skip moves that arrive too fast
        dragBusy = true;
        cleanup  = onCleanup(@() setBusy(false));
        x0 = [x; y];
        [Path, zPath, Grads, Steps, nMax] = compute_path();
        showFull = true;
        % Set the slider directly, only when it changes (redrawing it is
        % slow), and hold its LaTeX label. The value is lowered before the
        % maximum, or raised after it, so it is always inside the range.
        nSteps = min(nWanted, nMax);
        newMax = max(nMax, 1);
        if nSlider.Value ~= nSteps || nSlider.Max ~= newMax
            nSlider.UserData.holdLabel = true;
            nSlider.Value = min(nSlider.Value, newMax);
            nSlider.Max   = newMax;
            nSlider.Value = nSteps;
        end
        nMoves    = nMoves + 1;
        withTitle = nMoves > titleMoves && toc(tTitle) > titleWait;
        if withTitle, tTitle = tic; nMoves = 0; end
        redraw(nSteps, withTitle)
        drawnow limitrate
    end

    function setBusy(tf)
        dragBusy = tf;
    end

    % Title and slider label when the mouse rests
    function showNumbers()
        nSlider.UserData.updateLabel(true)
        redraw(nSlider.Value)
    end

    function endDrag(~)
        nSlider.UserData.holdLabel = false;
        redraw(nSlider.Value)                         % title for the final position
        app.UpdateUISlider(nSlider, nSlider.Value);   % refresh the slider and its label
    end

    % Recompute the path and go back to the start point
    function restart()
        [Path, zPath, Grads, Steps, nMax] = compute_path();
        showFull = false;
        nWanted  = 0;
        app.UpdateUISlider(nSlider, 0, 'Max', max(nMax, 1));
        redraw(0)
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        nWanted  = round(nSlider.Value);
        showFull = false;
        redraw(nWanted)
    end

    function redraw(nSteps, withTitle)
        if nargin < 2, withTitle = true; end
        nSteps = min(nSteps, nMax);               % the path ends at the domain edge
        idx   = 1:nSteps+1;
        xCurr = Path(:, nSteps + 1);
        zVal  = zPath(nSteps + 1);
        grad  = Grads(:, nSteps + 1);             % precomputed along the path
        step  = Steps(:, nSteps + 1);

        set(hTrail, 'XData', Path(1, idx), 'YData', Path(2, idx), ...
            'ZData', zPath(idx) + zLift);
        set(hPoint, 'XData', xCurr(1), 'YData', xCurr(2), 'ZData', zVal + zLift);
        % In the top view the diamond sits above the whole surface, so no
        % hill can cover part of it
        if dragOn, zStart = zlims(2) + 0.9*zLift; else, zStart = zPath(1) + zLift; end
        set(hStart, 'XData', x0(1), 'YData', x0(2), 'ZData', zStart);
        if showFull
            set(hFull, 'XData', Path(1, :), 'YData', Path(2, :), 'ZData', zPath + zLift);
        else
            set(hFull, 'XData', NaN, 'YData', NaN, 'ZData', NaN);
        end

        % Arrow: same x-y footprint as the step, but tilted up in z so it
        % stays above the surface. Sample f along the arrow (one call) and
        % raise the tip until the whole shaft clears the surface.
        U = arrowScale*step(1);
        V = arrowScale*step(2);
        z0 = zVal + zLift;
        if flatArrow
            W = 0;                                  % 3D view: gradient is horizontal
        else
            zSurf = f(xCurr(1) + tArrow*U, xCurr(2) + tArrow*V) + 2*zLift;
            W = max([arrowScale*(grad.'*step), (zSurf - z0)./tArrow]);  % tangent or clearance
            W = W + arrowTilt*hypot(U, V)*zPerXY;   % extra visible upward tilt
        end
        set(hArrow, 'XData', xCurr(1), 'YData', xCurr(2), 'ZData', z0, ...
            'UData', U, 'VData', V, 'WData', W);

        if ~withTitle, return, end
        if useAscent
            modeStr = 'Ascent';
        else
            modeStr = 'Descent';
        end
        if showFull                               % where the magenta path ends
            if nMax < nStepsMax, endStr = 'leaves the plot'; else, endStr = 'is'; end
            title(app.ax, sprintf(['Gradient %s from $(%.2f, %.2f)$ %s at ' ...
                '$(%.2f, %.2f)$ after %d steps, $f = %.2f$'], modeStr, x0(1), x0(2), ...
                endStr, Path(1, nMax+1), Path(2, nMax+1), nMax, zPath(nMax+1)))
            return
        end
        title(app.ax, sprintf(['Gradient %s: $f(x,y) = %.4f$ and ' ...
            '$|\\nabla f| = %.4f$ after %d steps'], ...
            modeStr, zVal, norm(grad), nSteps))
    end
end
