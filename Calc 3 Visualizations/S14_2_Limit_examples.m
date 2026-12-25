function S14_2_Limit_examples()
%% Path-dependent limits at (0,0): Ex 3, Ex 4 and Ex 5 in one figure.
%  A button steps through the three examples
%     Ex 3:  f(x,y) = (2x^2 - y^2)/(x^2 + 2y^2)
%     Ex 4:  f(x,y) = xy/(x^2 + 4y^2)
%     Ex 5:  f(x,y) = x^2 y/(x^4 + 3y^2)
%  and a slider sets the slope m of the path toward the origin. The two
%  ends of the slider stand for m -> -infinity and m -> +infinity: the path
%  is drawn with a very steep slope (+/- mInf), so it hugs the y-axis.
%  Ex 5 also has a button that switches the path between lines y = mx and
%  parabolas y = mx^2, which shows that every line can give the same limit
%  while a parabola gives another.
%
%  In the top view, drag the magenta diamond around the origin to turn the
%  line (or to pick the parabola through the mouse) and watch the limit
%  change with the direction. The slider follows. Lines steeper than the
%  slider's range snap to the vertical line x = 0. In the 3D view dragging
%  turns the plot instead.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
mMax = 30;
ex(1) = struct('name', 'Ex 3', 'f', @(x,y) (2*x.^2 - y.^2) ./ (x.^2 + 2*y.^2), ...
    'tex', '\frac{2x^2-y^2}{x^2+2y^2}', 'parabola', false);
ex(2) = struct('name', 'Ex 4', 'f', @(x,y) (x.*y) ./ (x.^2 + 4*y.^2), ...
    'tex', '\frac{xy}{x^2+4y^2}', 'parabola', false);
ex(3) = struct('name', 'Ex 5', 'f', @(x,y) (x.^2 .* y) ./ (x.^4 + 3*y.^2), ...
    'tex', '\frac{x^2y}{x^4+3y^2}', 'parabola', true);
xmin = -1; xmax = 1;
ymin = -1; ymax = 1;
nGrid     = 200;    % surface resolution
m0        = 0;      % starting slope for every example
mInf      = 10^10;  % slope used for m -> +/- infinity at the slider ends
zeroTol   = 5e-5;   % limits smaller than this are shown as 0
nearFrac  = 1e-5;   % the limit is read from the path shrunk by this factor
knobFrac  = 0.85;   % the diamond sits this far along the path (1 = its end)
grabRadius = 0.06;  % how near the diamond a click grabs it (fraction of the plot)
textWait  = 0.2;    % seconds between title/slider updates while dragging (they are slow)
textMoves = 4;      % and at least this many mouse moves between them
rMin      = 0.05;   % mouse closer to the origin than this: direction unclear, ignored
pathColor = 'g';    % colour of the path toward (0,0)
zLiftFrac = 0.01;   % path drawn this fraction of the surface height above it
view3D    = [-37.5, 30];  % [azimuth elevation] of the 3D view (top view is [0 90])

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Path-Dependent Limits at $(0,0)$', 1);

%% State
k = 1;          % current example
zLift = 0;      % set from the surface's height range
lastKey = '';   % example/path/end state the title was last built for
mNow     = m0;      % slope of the path (at -mMax or mMax: the vertical line)
dragBusy = false;   % true while a mouse move is handled
knobSide = 1;       % end of the path the diamond is on (+1: t > 0, -1: t < 0)
holdText = false;   % true while the title is skipped during a drag
tText    = tic;     % time since the title was last drawn
nMoves   = 0;       % mouse moves since then

%% Make the initial plots
[xg, yg] = meshgrid(linspace(xmin, xmax, nGrid));
zg = ex(k).f(xg, yg);
hSurf = surf(app.ax, xg, yg, zg);
shading(app.ax, 'flat')
Pretty_Color_Centered(app.ax, zg, 'colorbar', 'on');
zLift = zLiftFrac * (max(zg(:)) - min(zg(:)));
plot3(app.ax, 0, 0, 0.001, 'ko', 'MarkerSize', 10, 'LineWidth', 2)

t = linspace(-1, 1, 400);   % path reaches (0,0) at t = 0
hPath = plot3(app.ax, NaN, NaN, NaN, 'Color', pathColor, 'LineWidth', 2);
hKnob = plot3(app.ax, NaN, NaN, NaN, 'kd', 'MarkerFaceColor', 'm', ...
    'MarkerSize', 14, 'LineWidth', 1);

Pretty_Plot(app.ax)
xlim(app.ax, [xmin xmax])
ylim(app.ax, [ymin ymax])
view(app.ax, 0, 90)
rotateInter = app.ax.Interactions;    % what the mouse does in the 3D view

%% Build UI
NumControls = 4;

% The max end of the slider is m -> +infinity (value mInf); the min end
% (m -> -infinity) is handled in redraw, as the slider has one limit end.
mSlider = app.addControl('slider', '$m = $', 1, NumControls, @updatePlot, ...
    'Default', m0, 'Min', -mMax, 'Max', mMax, 'colOrRow', 'row', ...
    'LimitLabel', '$m \to \infty$', 'LimitAt', "max", 'LimitValue', mInf);

btnEx = app.addControl('button', ['Example: ' ex(k).name], 2, NumControls, ...
    @nextExample, 'colOrRow', 'row');

btnPath = app.addControl('button', '', 3, NumControls, @(~,~) updatePlot(), ...
    'colOrRow', 'row', 'Toggle', ["Path: $y = mx$", "Path: $y = mx^2$"], ...
    'ColorChange', true, 'Visible', 'off');

% Opens in the top view, so the button first goes to 3D
btnView = app.addControl('button', '', 4, NumControls, @toggleView, ...
    'colOrRow', 'row', 'Toggle', ["3D View", "Top View"]);

% Room for the title's fraction
app.ax.Position(4) = app.ax.Position(4) - 0.05;

setDrag(true)                         % opens in the top view
updatePlot();

%% Functions for UI elements
    function toggleView(~, ~)
        setDrag(false)
        if logical(btnView.Value)
            Animate_View(app.ax, view3D(1), view3D(2))
        else
            Animate_View(app.ax, 0, 90)
            if ~isvalid(app.ax), return, end      % figure closed while turning
            setDrag(true)
        end
    end

    % Top view: the mouse drags the path. 3D view: it turns the plot.
    function setDrag(on)
        hKnob.Visible = onoff(on);
        if on
            xlabel(app.ax, '$x$ \quad (drag the magenta diamond to change the path)')
            % Large limits: outside the plot the mouse still gives a direction
            Drag_Control_Points(app.ax, hKnob, @movePath, 'GrabRadius', grabRadius, ...
                'XLims', 10*[xmin xmax], 'YLims', 10*[ymin ymax], ...
                'UpdatePoints', false, 'OnRelease', @endDrag, 'RestFcn', @() endDrag())
            app.ax.Interactions = zoomInteraction;   % scrolling still zooms
        else
            xlabel(app.ax, '$x$')
            app.ax.ButtonDownFcn = '';
            app.ax.Interactions = rotateInter;
        end
        enableDefaultInteractivity(app.ax)
    end

    % Called on every mouse move while the diamond is dragged: the line or
    % parabola through the mouse. A slope past either end of the slider puts
    % it at that end, which is the vertical line x = 0.
    function movePath(~, x, y)
        if dragBusy || hypot(x, y) < rMin, return, end
        dragBusy = true;
        cleanup  = onCleanup(@() setBusy(false));
        if x < 0, knobSide = -1; else, knobSide = 1; end
        if ex(k).parabola && btnPath.Value
            m = y / max(x^2, eps);
        else
            m = y / (knobSide*max(abs(x), eps));
        end
        % The path moves on every call, but the title and the slider, which
        % are slow to draw, only now and then
        mNow     = min(max(m, -mMax), mMax);
        nMoves   = nMoves + 1;
        holdText = nMoves <= textMoves || toc(tText) < textWait;
        redraw()
        if ~holdText
            setSlider(true)
            tText  = tic;
            nMoves = 0;
        end
        drawnow limitrate
    end

    function endDrag(~)
        holdText = false;
        redraw()
        setSlider(false)
    end

    function setBusy(tf)
        dragBusy = tf;
    end

    % Put the slider at the dragged slope and draw its label once
    function setSlider(hold)
        mSlider.UserData.holdLabel = true;
        mSlider.Value = mNow;
        mSlider.UserData.updateLabel(true)
        if mNow <= -mMax, mSlider.UserData.label.String = '$m \to -\infty$'; end
        mSlider.UserData.holdLabel = hold;
    end

    function nextExample(~, ~)
        k = mod(k, numel(ex)) + 1;
        btnEx.String = ['Example: ' ex(k).name];

        zg = ex(k).f(xg, yg);
        set(hSurf, 'ZData', zg, 'CData', zg)
        Pretty_Color_Centered(app.ax, zg, 'colorbar', 'on');
        zLift = zLiftFrac * (max(zg(:)) - min(zg(:)));

        % Line/parabola button only for Ex 5; every example starts on lines
        btnPath.Value   = false;
        btnPath.Visible = onoff(ex(k).parabola);

        app.UpdateUISlider(mSlider, m0);
        updatePlot();
    end

%% Optional math functions for plot computations
% Points of the path at the parameters s (s = 0 is the origin). Steep paths
% are shortened so that they stay inside the plot.
    function [xp, yp] = path_points(m, isParabola, s)
        if isParabola
            xp = s * min(1, 1/sqrt(abs(m)));
            yp = m * xp.^2;
        else
            xp = s * min(1, 1/abs(m));
            yp = m * xp;
        end
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        mNow = mSlider.Value;
        redraw()
    end

    function redraw()
        E = ex(k);
        isParabola = E.parabola && btnPath.Value;

        % Max end: m -> +infinity (slider limit). Min end: m -> -infinity.
        tol   = 1e-9*mMax;
        atMax = mNow >=  mMax - tol;
        atMin = mNow <= -mMax + tol;
        if atMax
            m = mInf;
        elseif atMin
            m = -mInf;
        else
            m = round(mNow, 2) + 0;       % the slope shown in the title (+ 0 avoids -0)
        end

        [xp, yp] = path_points(m, isParabola, t);
        zp = E.f(xp, yp);
        % Drawn slightly above the surface so steep paths do not dip into it
        set(hPath, 'XData', xp, 'YData', yp, 'ZData', zp + zLift);
        % The diamond sits above the whole surface so no part is covered
        [xk, yk] = path_points(m, isParabola, knobSide*knobFrac);
        set(hKnob, 'XData', xk, 'YData', yk, 'ZData', max(hSurf.ZData(:)) + zLift);

        if holdText, return, end

        % At either end the path (and so the title) no longer changes
        key = sprintf('%d%d%d%d', k, isParabola, atMax, atMin);
        if (atMax || atMin) && strcmp(key, lastKey)
            return
        end
        lastKey = key;

        if atMax
            pathStr = '$x = 0$ $(m \to \infty)$';
        elseif atMin
            mSlider.UserData.label.String = '$m \to -\infty$';
            pathStr = '$x = 0$ $(m \to -\infty)$';
        elseif isParabola
            pathStr = sprintf('$y = %.2f x^2$', m);
        else
            pathStr = sprintf('$y = %.2f x$', m);
        end

        % Limit: values of f on the path very close to the origin
        [xn, yn] = path_points(m, isParabola, nearFrac*t);
        lv = Limit_Along_Path(E.f(xn, yn), t, 'ZeroTol', zeroTol);
        title(app.ax, sprintf('%s: $f(x,y) = %s$, limit along %s: $%.4f$', ...
            E.name, E.tex, pathStr, lv))
    end
end
