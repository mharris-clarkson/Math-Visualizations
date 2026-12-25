function Drag_Point_On_Curve(ax, curve, t, moveFcn, options)
%% Click or drag in a 3D axes to move a point along a curve
% After this call, clicking anywhere in ax snaps a point to the sample of
% the curve nearest the mouse ray (see Nearest_Param_To_Ray) and calls
% moveFcn with its parameter value; holding the button down keeps calling
% it while the mouse moves. Works in 2D axes too.
%
% Call it AFTER all plots are made: it turns off clicks on every object in
% ax (so the clicks reach the axes) and turns off the built-in rotate/pan
% on drag, which would compete with moving the point. The axes toolbar
% rotate button still works.
%
%% Syntax
%
% tFine = linspace(0, 4*pi, 600)';
% Drag_Point_On_Curve(ax, r(tFine), tFine, @(t, k) update(t))
% Drag_Point_On_Curve(ax, hCurve, tFine, @(t, k) update(t))     % read from a line
% Drag_Point_On_Curve(ax, @() rMat, tFine, @(t, k) update(t))   % curve can change
% Drag_Point_On_Curve(ax, pts, tFine, moveFcn, 'TLims', [0 1])
%
% Inputs:
%
% ax       - axes that shows the curve.
% curve    - the sampled curve, one of
%              N x 3 array of points (one per row),
%              a line handle (its XData/YData/ZData are read at each move),
%              a function handle with no inputs returning an N x 3 array
%              (called at each move, so the curve may change).
% t        - N parameter values of the samples (or a function handle with
%            no inputs returning them, if their number can change).
% moveFcn  - called as moveFcn(t, k, rayP0, rayDir): t is the parameter
%            of the nearest sample (clamped to TLims), k its index, and
%            rayP0, rayDir the mouse ray (for scripts that also need it,
%            e.g. to solve where the ray meets a plane instead).
% 'TLims'  - [tmin tmax] the parameter is kept in (default [min(t) max(t)]).
% 'DragEndFcn' - function handle with no inputs, called when the mouse is
%            released (e.g. to redraw slow items skipped while dragging).
% 'RestFcn' - function handle with no inputs, called when the mouse stops
%            while the button is held (e.g. to redraw slow labels and titles).
% 'Point'  - line handle of the marker that shows the point. It gets a
%            diamond on it, in front of everything, and only a press near
%            it grabs the point. In a 3D view, pressing anywhere else turns
%            the view and the scroll wheel zooms.
% 'Color'  - color of the diamond (default magenta).
% 'GrabRadius' - grab distance as a fraction of the diagonal of the axes
%            box (default 0.05). Only used with 'Point'.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    ax
    curve
    t
    moveFcn         function_handle
    options.TLims   double = []
    options.DragEndFcn = []     % optional no-input function run on mouse release
    options.RestFcn    = []     % the same when the mouse stops while held
    options.Point      = []     % marker that gets the diamond
    options.Color      (1,3) double = [1 0 1]
    options.GrabRadius (1,1) double = 0.05
end

fig = ancestor(ax, 'figure');
hasPoint = ~isempty(options.Point);
if hasPoint
    hDiamond = plot3(ax, NaN, NaN, NaN, 'kd', 'MarkerFaceColor', options.Color, ...
        'MarkerSize', 7, 'LineWidth', 0.75, 'Clipping', 'off', 'HandleVisibility', 'off');
end

% Every plotted object ignores clicks so they reach the axes' ButtonDownFcn
set(allchild(ax), 'HitTest', 'off', 'PickableParts', 'none')
disableDefaultInteractivity(ax)
ax.ButtonDownFcn = @startDrag;
addlistener([fig ax], 'ObjectBeingDestroyed', @(~,~) stopRestTimer());

    busy       = false;    % true while a mouse move is handled
    lastPixel  = [];       % mouse position the last move was drawn for
    releaseRay = [];       % ax.CurrentPoint at the release ([] = still down)
    mouseMoved = false;    % the mouse was elsewhere at the release
    restTime   = 0.15;     % the mouse rests after this many seconds without a move
    tMove      = tic;      % time since the last move
    rested     = true;     % RestFcn has been called since then
    restTimer  = [];       % runs only while the button is held
    shift      = [0 0 0];  % from the mouse ray to the grabbed point
    tLast      = [];       % parameter of the grabbed point ([] = look everywhere)
    is3D       = ax.View(2) ~= 90;
    mouse0 = [0 0];  view0 = [0 90];  arm0 = [];  up0 = [];   % when a rotation starts

    if hasPoint
        addlistener(options.Point, {'XData', 'YData', 'ZData'}, 'PostSet', @(~,~) placeDiamond());
        addlistener(ax, {'View', 'CameraPosition', 'XLim', 'YLim', 'ZLim'}, 'PostSet', @(~,~) placeDiamond());
        placeDiamond()
        if is3D
            fig.WindowScrollWheelFcn = @(~, evt) camzoom(ax, 1.1^(-evt.VerticalScrollCount));
        end
    end

    function startDrag(~, ~)
        if busy, return, end
        if hasPoint && ~grabPoint()
            if is3D, startRotate(), end
            return
        end
        releaseRay = [];
        fig.WindowButtonMotionFcn = @doDrag;
        fig.WindowButtonUpFcn     = @stopDrag;
        startRestTimer()
        doDrag();                                % a click alone moves the point
    end

    function doDrag(~, ~)
        % Moves that arrive while one is handled are dropped instead of
        % queueing up (the cause of laggy dragging). The figure's BusyAction
        % is left alone: 'cancel' would drop the release as well
        if busy, return, end
        busy = true;
        cleanup = onCleanup(@() setBusy(false));
        lastPixel = fig.CurrentPoint;
        moveTo(ax.CurrentPoint)
        if ~isempty(releaseRay), endDrag(), end  % released during this move
    end

    function stopDrag(~, ~)
        fig.WindowButtonMotionFcn = '';
        fig.WindowButtonUpFcn     = '';
        stopRestTimer()
        releaseRay = ax.CurrentPoint;
        mouseMoved = ~isequal(fig.CurrentPoint, lastPixel);
        if busy, return, end                     % doDrag ends the drag when it is done
        busy = true;
        cleanup = onCleanup(@() setBusy(false));
        endDrag()
    end

    function endDrag()
        % The last moves may have been dropped: finish where the mouse was
        if mouseMoved, moveTo(releaseRay), end
        if ~isempty(options.DragEndFcn), options.DragEndFcn(); end
    end

    function moveTo(cp)
        p0 = cp(1,:) + shift;                    % row 1 = front, row 2 = back
        d  = cp(2,:) - cp(1,:);                  % mouse ray direction
        pts = curvePoints();
        tv  = t;
        if isa(tv, 'function_handle'), tv = tv(); end
        if isempty(pts) || isempty(tv), return, end
        s = [1 1 1];
        if hasPoint, s = ax.DataAspectRatio; end % distances as seen on the screen
        [tNew, k, dist] = Nearest_Param_To_Ray(pts./s, p0./s, d./s, tv(:));
        if ~isempty(tLast)
            % Where the curve crosses itself on the screen, stay on this branch
            L   = tv(end) - tv(1);
            gap = abs(tv(:) - tLast);
            if norm(pts(end,:) - pts(1,:)) < 1e-6*boxSize(), gap = min(gap, L - gap); end
            near = find(gap <= L/8);
            [tNear, j, distNear] = Nearest_Param_To_Ray(pts(near,:)./s, p0./s, d./s, tv(near));
            if ~isempty(near) && distNear < dist + options.GrabRadius*boxSize()/4
                tNew = tNear;  k = near(j);
            end
            tLast = tNew;
        end
        if isempty(options.TLims)
            lims = [min(tv) max(tv)];
        else
            lims = options.TLims;
        end
        tNew = min(max(tNew, lims(1)), lims(2));
        moveFcn(tNew, k, p0, d)
        tMove  = tic;
        rested = false;
    end

    % Called by the timer while the button is held: once each time the mouse stops
    function mouseRests()
        if busy || rested || toc(tMove) < restTime || isClosed(), return, end
        rested = true;
        try
            options.RestFcn()
        catch err
            if ~isClosed(), rethrow(err), end    % (no error if the figure was closed)
        end
    end

    function startRestTimer()
        stopRestTimer()
        if isempty(options.RestFcn), return, end
        restTimer = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.05, ...
            'Name', 'Drag_Point_On_Curve', 'TimerFcn', @(~,~) mouseRests());
        start(restTimer)
    end

    function stopRestTimer()
        if isempty(restTimer), return, end
        stop(restTimer)
        delete(restTimer)
        restTimer = [];
    end

    function tf = isClosed()
        tf = ~isvalid(ax) || strcmp(fig.BeingDeleted, 'on');
    end

%% With 'Point': the diamond, grabbing it and turning the view
    function P = pointXYZ()
        P = [options.Point.XData(1), options.Point.YData(1), 0];
        if ~isempty(options.Point.ZData), P(3) = options.Point.ZData(1); end
    end

    % Diagonal of the axes box, equally long on the screen in x, y and z
    function b = boxSize()
        b = norm([diff(ax.XLim) diff(ax.YLim) diff(ax.ZLim)]./ax.DataAspectRatio);
    end

    % Moved toward the camera, which does not change where it appears
    function placeDiamond()
        if ~isvalid(ax) || ~isvalid(hDiamond) || ~isvalid(options.Point), return, end
        d = (ax.CameraPosition - ax.CameraTarget)./ax.DataAspectRatio;
        P = pointXYZ() + boxSize()*d/norm(d).*ax.DataAspectRatio;
        set(hDiamond, 'XData', P(1), 'YData', P(2), 'ZData', P(3))
    end

    function tf = grabPoint()
        s  = ax.DataAspectRatio;
        cp = ax.CurrentPoint./s;
        d  = cp(2,:) - cp(1,:);
        w  = pointXYZ()./s - cp(1,:);
        w  = w - (w*d.')/(d*d.')*d;              % from the mouse ray to the point
        tf = norm(w) < options.GrabRadius*boxSize();
        if ~tf, return, end
        shift = w.*s;                            % keep the grabbed spot under the mouse
        tv = t;
        if isa(tv, 'function_handle'), tv = tv(); end
        [~, k] = min(vecnorm((curvePoints() - pointXYZ())./s, 2, 2));
        tLast  = tv(k);
    end

    % Dragging across the whole window turns the view by 360 degrees
    function startRotate()
        mouse0 = fig.CurrentPoint./fig.Position(3:4);
        view0  = ax.View;
        arm0   = [];
        if strcmp(ax.CameraUpVectorMode, 'manual')   % tilted camera: turn about its up direction
            arm0 = (ax.CameraPosition - ax.CameraTarget)./ax.DataAspectRatio;
            up0  = ax.CameraUpVector./ax.DataAspectRatio;
            up0  = up0/norm(up0);
        end
        fig.WindowButtonMotionFcn = @doRotate;
        fig.WindowButtonUpFcn     = @stopRotate;
    end

    function doRotate(~, ~)
        turn = 360*(fig.CurrentPoint./fig.Position(3:4) - mouse0);
        if isempty(arm0)
            view(ax, view0(1) - turn(1), min(max(view0(2) - turn(2)/2, -90), 90))
        else
            R    = norm(arm0);
            el   = asind(arm0*up0.'/R);
            flat = arm0 - (arm0*up0.')*up0;  flat = flat/norm(flat);
            flat = cosd(turn(1))*flat - sind(turn(1))*cross(up0, flat);
            el   = min(max(el - turn(2)/2, -89), 89);
            ax.CameraPosition = ax.CameraTarget + R*(cosd(el)*flat + sind(el)*up0).*ax.DataAspectRatio;
        end
        drawnow limitrate
    end

    function stopRotate(~, ~)
        fig.WindowButtonMotionFcn = '';
        fig.WindowButtonUpFcn     = '';
        doRotate()
    end

    function setBusy(tf)
        busy = tf;
    end

    % Curve samples as an N x 3 array
    function P = curvePoints()
        if isa(curve, 'function_handle')
            P = curve();
        elseif isa(curve, 'matlab.graphics.Graphics')
            z = curve.ZData;
            if isempty(z), z = 0*curve.XData; end
            P = [curve.XData(:), curve.YData(:), z(:)];
        else
            P = curve;
        end
        if size(P, 2) ~= 3 && size(P, 1) == 3
            P = P.';                             % 3 x N given
        end
        if size(P, 2) == 2
            P(:, 3) = 0;                         % 2D curve in the plane z = 0
        end
    end
end
