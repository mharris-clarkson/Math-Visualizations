function H = Drag_Handles_On_Curves(ax, sliders, pointsFcn, curveFcn, onMove, options)
%% Several draggable diamonds, each sliding along its own coordinate curve
% Draws one diamond per slider and lets the mouse drag it along a curve, so
% that every handle changes one number only (r along a ray, theta around a
% circle, ...). The slider of a dragged handle follows, and sliders joined
% with app.linkMinMax push each other as usual. Works in 2D and 3D axes.
%
% Pressing the mouse grabs the handle nearest the cursor on screen. While it
% is held its curve is shown as a dashed line. In a 3D axes, pressing away
% from every handle turns the view and the scroll wheel zooms, because MATLAB
% turns off its own rotation in axes with mouse callbacks.
%
% Handles on the same spot (e.g. both theta ends of a full circle): the
% first mouse move decides. The one that can follow the mouse without
% pushing another slider is taken, so the region always opens up.
%
% The slider labels are slow to draw, so they are redrawn now and then while
% dragging, and once more as soon as the mouse rests.
%
% Closed curves (first point = last point) do not jump from one end of the
% slider to the other: past the end, the handle waits there for the mouse.
%
% The diamonds are drawn in front of all surfaces (moved toward the camera,
% which does not change where they appear on screen).
%
% Call it AFTER all plots and sliders are made and the axes limits are set:
% it turns off clicks on every object in ax so that they reach the axes.
%
%% Syntax
%
% H = Drag_Handles_On_Curves(ax, [sR sTheta], @points, @curve, @updatePlot)
% H = Drag_Handles_On_Curves(..., 'Colors', [1 0 0; 0 0.6 0], 'Snap', [0.5 pi/12])
% H.update()       % at the end of the script's redraw: moves the diamonds
%
% where, for example,
%   function P = points()            % one row per handle
%       P = sR.Value*[cos(sTheta.Value) sin(sTheta.Value); ...
%                     cos(sTheta.Value) sin(sTheta.Value)/2];
%   end
%   function [C, t] = curve(i)       % curve of handle i and its slider values
%       ...
%   end
%
% Inputs:
%
% ax           - axes that shows the handles.
% sliders      - N sliders made with app.addControl, one per handle.
% pointsFcn    - no inputs, returns the N x 3 (or N x 2) handle positions
%                for the current slider values.
% curveFcn     - [C, t] = curveFcn(i): M x 3 (or M x 2) samples of the curve
%                handle i moves on, and the M slider values t (increasing,
%                from the slider's Min to its Max). Called at every move.
% onMove       - no inputs, called after the slider has moved (the script's
%                redraw; it should call H.update()).
% 'Colors'     - N x 3 colors of the diamonds (default magenta).
% 'Snap'       - step per handle (0 = none): within a sixth of a step the
%                handle sticks to round values, in between it moves freely.
% 'GrabRadius' - grab distance as a fraction of the diagonal of the axes
%                box (default 0.035).
% 'MarkerSize' - size of the diamonds (default 7).
% 'ShowCurve'  - false leaves out the dashed curve, e.g. where the script
%                already draws it (default true).
% 'OnRest'     - optional function called as OnRest(i) when the mouse stops
%                while handle i is held (e.g. to redraw slow titles).
% 'OnRelease'  - optional function called as OnRelease(i) on release.
%
% Outputs:
%
% H            - struct with update (function that redraws the diamonds)
%                and markers (their line handles).
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    ax
    sliders
    pointsFcn            function_handle
    curveFcn             function_handle
    onMove               function_handle
    options.Colors       (:,3) double = [1 0 1]
    options.Snap         double = 0
    options.GrabRadius   (1,1) double = 0.035
    options.MarkerSize   (1,1) double = 7
    options.ShowCurve    (1,1) logical = true
    options.OnRest       = []
    options.OnRelease    = []
end

fig = ancestor(ax, 'figure');
N   = numel(sliders);
colors = options.Colors(min(1:N, size(options.Colors, 1)), :);
snap   = options.Snap(min(1:N, numel(options.Snap)));
labelWait  = 0.2;      % seconds between slider label updates while dragging (LaTeX is slow)
labelMoves = 4;        % and at least this many mouse moves between them
labelRest  = 0.15;     % when the mouse rests this long, the labels catch up

%% Diamonds and the dashed curve of the held one
hCurve = plot3(ax, NaN, NaN, NaN, '--', 'LineWidth', 2.5, 'Clipping', 'off', ...
    'HandleVisibility', 'off');
markers = gobjects(1, N);
for i = N:-1:1                                   % the first one is drawn on top
    markers(i) = plot3(ax, NaN, NaN, NaN, 'kd', 'MarkerFaceColor', colors(i,:), ...
        'MarkerSize', options.MarkerSize, 'LineWidth', 0.75, 'Clipping', 'off', ...
        'HandleVisibility', 'off');
end

%% State of a drag
held      = [];        % handle being dragged ([] = none)
tied      = [];        % handles on the pressed spot while it is undecided
track     = struct('k', {}, 'u', {}, 'shift', {});   % where each handle is on its curve
heldCurve = [];        % dashed curve in data units
busy      = false;     % true while a mouse move is handled
released  = [];        % mouse ray where the button was released ([] = still down)
moved     = false;     % the mouse has moved since the press
shown     = NaN(1, N);    % slider values their labels were last drawn for
tLabel    = tic;
nMoves    = 0;
tMove     = tic;       % time since the last slider change
rested    = true;      % the labels have caught up since then
skipped   = false;     % a mouse move was dropped since the last one handled
restTimer = [];        % runs only while a handle is held
is3D      = ax.View(2) ~= 90;
boxSize   = 1;         % diagonal of the axes box
front     = [0 0 0];   % step from the handles to in front of all surfaces
mouse0    = [0 0];     % mouse and view when a rotation starts
view0     = [0 90];

% Every plotted object ignores clicks so they reach the axes' ButtonDownFcn
set(allchild(ax), 'HitTest', 'off', 'PickableParts', 'none')
disableDefaultInteractivity(ax)
ax.ButtonDownFcn = @startDrag;
if is3D
    fig.WindowScrollWheelFcn = @(~, evt) camzoom(ax, 1.1^(-evt.VerticalScrollCount));
end
addlistener(ax, {'View', 'CameraPosition'}, 'PostSet', @(~,~) viewChanged());
addlistener([fig ax], 'ObjectBeingDestroyed', @(~,~) stopRestTimer());

H = struct('update', @update, 'markers', markers);
viewChanged()

%% Drawing
    function update()
        if ~all(isvalid(markers)), return, end
        P = toFront(xyz(pointsFcn()));
        for j = 1:N
            set(markers(j), 'XData', P(j,1), 'YData', P(j,2), 'ZData', P(j,3))
        end
        if ~isempty(held) && options.ShowCurve
            C = toFront(heldCurve);
            set(hCurve, 'XData', C(:,1), 'YData', C(:,2), 'ZData', C(:,3))
        end
    end

    % Move points toward the camera, out of the axes box
    function P = toFront(P)
        P = P + front;
    end

    % Size of the axes box and the step toward the camera (kept, because
    % asking the axes for them on every move is slow)
    function viewChanged()
        if ~isvalid(ax), return, end
        s = ax.DataAspectRatio;
        d = (ax.CameraPosition - ax.CameraTarget)./s;
        boxSize = norm([diff(xlim(ax)) diff(ylim(ax)) diff(zlim(ax))]./s);
        front   = boxSize*d/norm(d).*s;
        update()
    end

%% Mouse press
    function startDrag(~, ~)
        if busy, return, end
        P = xyz(pointsFcn());
        [p0, d] = mouseRay();
        dist = NaN(1, N);
        near = zeros(N, 3);
        s = ax.DataAspectRatio;
        for j = 1:N
            [~, ~, dist(j)] = Nearest_Param_To_Ray(P(j,:)./s, p0, d);
            w = P(j,:)./s - p0;
            near(j,:) = w - (w*d.')/(d*d.')*d;   % from the ray to the handle
        end
        radius = options.GrabRadius*boxSize;
        if ~(min(dist) < radius)
            if is3D, startRotate(), end
            return
        end
        tied = find(dist <= min(dist) + radius/4);
        for j = tied
            [~, t] = curveFcn(j);
            [~, k] = min(abs(t - sliders(j).Value));
            track(j) = struct('k', k, 'u', sliders(j).Value, 'shift', near(j,:));
        end
        released = [];
        moved    = false;
        shown    = [sliders.Value];
        nMoves   = 0;
        tLabel   = tic;
        for j = 1:N, sliders(j).UserData.holdLabel = true; end   % slow labels wait
        if isscalar(tied), takeHandle(tied), update(), end
        fig.WindowButtonMotionFcn = @(~,~) unlessClosed(@doDrag);
        fig.WindowButtonUpFcn     = @(~,~) unlessClosed(@stopDrag);
        skipped  = false;
        rested   = true;
        stopRestTimer()
        restTimer = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.05, ...
            'Name', 'Drag_Handles_On_Curves', 'TimerFcn', @(~,~) unlessClosed(@mouseRests));
        start(restTimer)
    end

    function takeHandle(i)
        held = i;
        tied = [];
        heldCurve = xyz(curveFcn(i));
        set(hCurve, 'Color', colors(i,:), 'Visible', options.ShowCurve)
    end

%% Mouse move
    function doDrag(~, ~)
        % Moves that arrive while one is handled are dropped instead of
        % queueing up. (Setting the figure's BusyAction to 'cancel' would
        % also drop the release)
        if busy, skipped = true; return, end
        busy    = true;
        cleanup = onCleanup(@() setBusy(false));
        skipped = false;
        moved   = true;
        [p0, d] = mouseRay();
        moveTo(p0, d)
        drawnow limitrate
        if ~isempty(released), endDrag(), end    % released during this move
    end

    function moveTo(p0, d)
        if isempty(held), pickTied(p0, d), end
        if isempty(held), return, end
        [v, track(held)] = follow(held, p0, d);
        if v == sliders(held).Value, return, end
        sliders(held).Value = v;                 % its min/max partner follows
        heldCurve = xyz(curveFcn(held));
        onMove()
        tMove  = tic;
        rested = false;
        nMoves = nMoves + 1;
        if nMoves > labelMoves && toc(tLabel) > labelWait
            refreshLabels()
            tLabel = tic;
            nMoves = 0;
        end
    end

    % Called by the timer while a handle is held: when the mouse stops, the
    % picture catches up with a dropped move and the labels with the picture
    function mouseRests()
        if busy, return, end
        if skipped
            doDrag()
        elseif ~rested && toc(tMove) > labelRest
            rested = true;
            refreshLabels()
            if ~isempty(options.OnRest), options.OnRest(held), end
        end
    end

    % Run f, but without an error when the figure is closed meanwhile
    function unlessClosed(f)
        if isClosed(), return, end
        try
            f()
        catch err
            if ~isClosed(), rethrow(err), end
        end
    end

    % (the sliders can be gone a little before the axes)
    function tf = isClosed()
        tf = ~isvalid(ax) || ~all(isvalid(sliders)) || strcmp(fig.BeingDeleted, 'on');
    end

    function stopRestTimer()
        if isempty(restTimer), return, end
        stop(restTimer)
        delete(restTimer)
        restTimer = [];
    end

    % Several handles on one spot: take the one that gets closest to the
    % mouse without pushing another slider
    function pickTied(p0, d)
        old  = [sliders.Value];
        best = Inf;
        for j = tied
            [v, ~, dist] = follow(j, p0, d);
            if v == old(j) || dist >= best, continue, end
            sliders(j).Value = v;
            changed = [sliders.Value] ~= old;
            if nnz(changed) == 1
                best = dist;
                pick = j;
            end
            restore(old)
        end
        if isfinite(best), takeHandle(pick), end
    end

    function restore(old)
        for j = 1:N, sliders(j).UserData.holdLink = true;  end
        for j = 1:N, sliders(j).Value = old(j);            end
        for j = 1:N, sliders(j).UserData.holdLink = false; end
    end

    % Slider value v of handle i for the mouse ray, its new place T on the
    % curve and how far (on screen) the curve stays from the mouse there
    function [v, T, dist] = follow(i, p0, d)
        T = track(i);
        [C, t] = curveFcn(i);
        s  = ax.DataAspectRatio;
        C  = xyz(C)./s;
        t  = t(:);
        M  = numel(t);
        p0 = p0 + T.shift;                       % keep the grabbed spot under the mouse
        ext    = max(vecnorm(C - C(1,:), 2, 2));
        closed = norm(C(end,:) - C(1,:)) < 1e-6*ext;
        if ext < 1e-9                            % curve shrunk to a point
            v = sliders(i).Value;  dist = Inf;
            return
        end
        % Nearest sample, but stay on the same side of a curve seen edge-on:
        % a sample near the last one wins if it is about as close
        [~, kAll, dAll] = Nearest_Param_To_Ray(C, p0, d);
        tol = options.GrabRadius*boxSize/4;
        for pass = 1:4
            idx = T.k + (-floor(M/4):floor(M/4));
            if closed
                idx = mod(idx - 1, M) + 1;
            else
                idx = idx(idx >= 1 & idx <= M);
            end
            [~, j, dist] = Nearest_Param_To_Ray(C(idx,:), p0, d);
            k = idx(j);
            if dist > dAll + tol, k = kAll; dist = dAll; end
            if k == T.k, break, end
            T.k = k;
        end
        if closed
            % Count the turns: past either end the value waits there
            L  = t(end) - t(1);
            du = mod(t(k) - T.u + L/2, L) - L/2;
            u  = T.u + du;
            if abs(du) > L/3 && (u < t(1) || u > t(end))
                u = t(k);                        % jumped across the circle
            end
            if u >= t(end) + L, u = u - L; end
            if u <= t(1)   - L, u = u + L; end
            T.u = u;
        else
            T.u = t(k);
        end
        v = T.u;
        if snap(i) > 0 && abs(v - snap(i)*round(v/snap(i))) < snap(i)/6
            v = snap(i)*round(v/snap(i));
        end
        v = min(max(v, sliders(i).Min), sliders(i).Max);
    end

%% Mouse release
    function stopDrag(~, ~)
        fig.WindowButtonMotionFcn = '';
        fig.WindowButtonUpFcn     = '';
        stopRestTimer()
        [p0, d]  = mouseRay();
        released = [p0; d];
        if ~busy, endDrag(), end                 % (else doDrag ends the drag)
    end

    function endDrag()
        busy    = true;
        cleanup = onCleanup(@() setBusy(false));
        if moved                                 % the last moves may have been dropped
            moveTo(released(1,:), released(2,:))
        end
        released = [];
        refreshLabels()
        for j = 1:N, sliders(j).UserData.holdLabel = false; end
        i    = held;
        held = [];
        tied = [];
        hCurve.Visible = 'off';
        if ~isempty(i) && ~isempty(options.OnRelease), options.OnRelease(i), end
    end

    function setBusy(tf)
        busy = tf;
    end

    % Redraw the labels of the sliders that have moved
    function refreshLabels()
        for j = find([sliders.Value] ~= shown)
            sliders(j).UserData.updateLabel(true)
        end
        shown = [sliders.Value];
    end

%% Turning the view (dragging across the whole window turns it by 360 degrees)
    function startRotate()
        mouse0 = figurePoint();
        view0  = ax.View;
        fig.WindowButtonMotionFcn = @doRotate;
        fig.WindowButtonUpFcn     = @stopRotate;
    end

    function doRotate(~, ~)
        turn = 360*(figurePoint() - mouse0);
        view(ax, view0(1) - turn(1), min(max(view0(2) - turn(2)/2, -90), 90))
        drawnow limitrate
    end

    function stopRotate(~, ~)
        fig.WindowButtonMotionFcn = '';
        fig.WindowButtonUpFcn     = '';
        doRotate()
    end

%% Small helpers
    % Mouse position as a fraction of the window
    function p = figurePoint()
        p = fig.CurrentPoint ./ fig.Position(3:4);
    end

    % Mouse ray in units that are equally long on screen in x, y and z
    function [p0, d] = mouseRay()
        cp = ax.CurrentPoint ./ ax.DataAspectRatio;   % row 1 = front, row 2 = back
        p0 = cp(1,:);
        d  = cp(2,:) - cp(1,:);
    end
end

%% Stateless helper
function P = xyz(P)
if size(P, 2) == 2, P(:,3) = 0; end              % 2D points lie in the plane z = 0
end
