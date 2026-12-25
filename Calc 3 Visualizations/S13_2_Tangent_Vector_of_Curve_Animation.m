function S13_2_Tangent_Vector_of_Curve_Animation()
%% Animates a tangent vector traveling along four classic 3D space curves:
%  a torus spiral, trefoil knot, figure-8 knot, and piriform curve.
%  The slider sets the parameter t, a Play/Pause button animates it and a
%  button cycles curves. The point can also be dragged along the curve (this
%  pauses it). To rotate, use the rotate button on the axes toolbar.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
arrowFrac     = 0.15; % longest tangent arrow as a fraction of the axis box
nPoints       = 1000; % resolution of each curve
nFramesLoop   = 200;  % animation frames for one trip around the curve
framePeriod   = 0.05; % seconds between frames
curveIdx      = 1;    % which curve to start on (1=Torus, 2=Trefoil, 3=Fig-8, 4=Piriform)
t0            = 0;    % starting parameter

% The curves r(t), t in [0, 2*pi], and their names
curveNames    = {'Torus Spiral', 'Trefoil Knot', 'Figure-8 Knot', 'Piriform Curve'};
R_torus = 3; a_torus = 1; nTwists = 2;
a_pir   = 1.5;
curves = { ...
    @(t) [(R_torus + a_torus*cos(nTwists*t)).*cos(t); ...
          (R_torus + a_torus*cos(nTwists*t)).*sin(t); ...
          a_torus*sin(nTwists*t)], ...
    @(t) [sin(t) + 2*sin(2*t); cos(t) - 2*cos(2*t); -sin(3*t)], ...
    @(t) [(2 + cos(2*t)).*cos(3*t); (2 + cos(2*t)).*sin(3*t); sin(4*t)], ...
    @(t) [a_pir*(1 - cos(t)); a_pir*sin(t).*(1 - cos(t)); cos(2*t)]};
nCurves = numel(curveNames);
curR = curves{curveIdx};   % current curve and its arrow scale (set by setupCurve)
arrowScale = 1;
cuspT      = [];          % t values where r'(t) = 0, and how close the mouse
cuspSnap   = 0;           % has to get to snap onto one (set by setupCurve)
dragT      = [];          % t of the point while the mouse holds it

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Tangent Vector Animation', 1);
view(app.ax, 3)
axis(app.ax, 'equal')

%% Optional math functions for plot computations
% Sample curve idx, set the arrow scale and return fixed cubic axis limits
% that hold the whole curve
    function [P, lims] = setupCurve(idx)
        r = curves{idx};
        curR = r;
        tt = linspace(0, 2*pi, nPoints);
        P = r(tt);
        lo = min(P, [], 2);  hi = max(P, [], 2);
        c  = (lo + hi)/2;
        hw = 0.6*max(hi - lo);                     % half width of the cube (10% padding)
        lims = c + hw*[-1 1];                      % rows: x, y, z
        % Longest tangent vector gets arrowFrac of the box
        speed      = vecnorm(Diff_f(r, tt), 2, 1);
        arrowScale = arrowFrac*2*hw/max(speed);
        cuspT      = tt(speed < 1e-3*max(speed));
        cuspSnap   = 0.015*2*hw;
    end

% Point and tangent arrow at parameter t on the current curve
    function [P, V] = pointAndTangent(t)
        P = curR(t);
        V = Diff_f(curR, t) * arrowScale;
    end

% Move the red point and arrow to the slider's t
    function placeArrow()
        [P, V] = pointAndTangent(tSlider.Value);
        set(hpoint, 'XData', P(1), 'YData', P(2), 'ZData', P(3));
        set(hArrow, 'XData', P(1), 'YData', P(2), 'ZData', P(3), ...
            'UData', V(1), 'VData', V(2), 'WData', V(3));
        hHead.String = sprintf('%s: $|\\vec{r}\\,''(t)| = %.2f$', ...
            curveNames{curveIdx}, norm(V)/arrowScale);
    end

%% Make the initial plots
[Pc, lims] = setupCurve(curveIdx);
hLine           = plot3(app.ax, Pc(1,:), Pc(2,:), Pc(3,:), 'b', 'LineWidth', 2);
hpoint          = plot3(app.ax, NaN, NaN, NaN, '.r', 'MarkerSize', 40);
hArrow          = quiver3(app.ax, NaN, NaN, NaN, NaN, NaN, NaN, ...
    0, 'r', 'LineWidth', 2);
set(app.ax, 'XLim', lims(1,:), 'YLim', lims(2,:), 'ZLim', lims(3,:))
% The heading is a text above the plot: rewriting a real title is slow enough
% to make dragging lag
title(app.ax, ' ')
hHead = text(app.ax, 0.5, 1.01, '', 'Units', 'normalized', 'Interpreter', 'latex', ...
    'FontSize', app.ax.FontSize*app.ax.TitleFontSizeMultiplier, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');

%% Animation state
isPlaying = false;

animTimer = timer('ExecutionMode', 'fixedRate', ...
    'Period',       framePeriod, ...
    'BusyMode',     'drop', ...
    'TimerFcn',     @timerStep, ...
    'StopFcn',      @timerStopped);

app.fig.DeleteFcn = @(~,~) cleanupTimer();

%% Build UI
NumControls = 3;

tSlider  = app.addControl('slider', '$t = $', 1, NumControls, @(~,~) placeArrow(), ...
    'Default', t0, 'Min', 0, 'Max', 2*pi, 'Number_format', 'pi');
btnPlay  = app.addControl('button', 'Play', 2, NumControls, @togglePlay);
btnCurve = app.addControl('button', ...
    ['Curve: ' curveNames{curveIdx}], 3, NumControls, @nextCurve);

placeArrow();

% Drag the point along the curve
Drag_Point_On_Curve(app.ax, @dragPoints, @dragParams, @dragPoint, 'DragEndFcn', @endDrag)

%% Functions for UI elements
    % While dragging, only look near the point, so that it cannot jump to
    % another branch where the curve crosses itself on screen
    function T = dragParams()
        T = linspace(0, 2*pi, nPoints);
        if ~isempty(dragT)
            T = T(abs(angle(exp(1i*(T - dragT)))) < pi/8);
        end
    end

    function P = dragPoints()
        P = curR(dragParams()).';
    end

    % Grabbing the point pauses the animation
    function dragPoint(t, ~, p0, d)
        stopTimer();
        btnPlay.String = 'Play';
        if ~isempty(dragT)          % mouse jumped away: look at the whole curve
            [~, ~, off] = Nearest_Param_To_Ray(curR(t).', p0, d);
            T = linspace(0, 2*pi, nPoints);
            [tAll, ~, offAll] = Nearest_Param_To_Ray(curR(T).', p0, d, T);
            if off - offAll > cuspSnap/2, t = tAll; end
        end
        near = cuspT(vecnorm(curR(cuspT) - curR(t), 2, 1) < cuspSnap);
        if ~isempty(near)                   % land exactly on the cusp
            [~, j] = min(abs(near - t));
            t = near(j);
        end
        dragT = t;
        tSlider.UserData.holdLabel = true;  % the label is slow: redraw on release
        tSlider.Value = t;
        placeArrow();
    end

    function endDrag()
        dragT = [];
        tSlider.UserData.holdLabel = false;
        tSlider.UserData.updateLabel(true)
    end

    function togglePlay(~, ~)
        if isPlaying
            stopTimer();
            btnPlay.String = 'Play';
        elseif isvalid(animTimer)
            isPlaying = true;
            btnPlay.String = 'Pause';
            start(animTimer);
        end
    end

    function nextCurve(~, ~)
        wasPlaying = isPlaying;
        stopTimer();

        curveIdx = mod(curveIdx, nCurves) + 1;
        [Pc, lims] = setupCurve(curveIdx);

        set(hLine, 'XData', Pc(1,:), 'YData', Pc(2,:), 'ZData', Pc(3,:));
        set(app.ax, 'XLim', lims(1,:), 'YLim', lims(2,:), 'ZLim', lims(3,:))
        app.UpdateUISlider(tSlider, 0);
        placeArrow();
        btnCurve.String = ['Curve: ' curveNames{curveIdx}];

        if wasPlaying && isvalid(animTimer)
            isPlaying = true;
            btnPlay.String = 'Pause';
            start(animTimer);
        end
    end

    function timerStep(~, ~)
        if ~isvalid(app.fig); stopTimer(); return; end
        tSlider.Value = mod(tSlider.Value + 2*pi/nFramesLoop, 2*pi);
        placeArrow();
    end

    function timerStopped(~, ~)
        isPlaying = false;
    end

    function stopTimer()
        if isvalid(animTimer) && strcmp(animTimer.Running, 'on')
            stop(animTimer);
        end
        isPlaying = false;
    end

    function cleanupTimer()
        if isvalid(animTimer)
            stop(animTimer);
            delete(animTimer);
        end
        isPlaying = false;
    end
end
