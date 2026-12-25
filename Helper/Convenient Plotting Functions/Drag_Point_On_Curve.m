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
end

fig = ancestor(ax, 'figure');

% Every plotted object ignores clicks so they reach the axes' ButtonDownFcn
set(ax.Children, 'HitTest', 'off', 'PickableParts', 'none')
disableDefaultInteractivity(ax)
ax.ButtonDownFcn = @startDrag;

    busy       = false;    % true while a mouse move is handled
    lastPixel  = [];       % mouse position the last move was drawn for
    releaseRay = [];       % ax.CurrentPoint at the release ([] = still down)
    mouseMoved = false;    % the mouse was elsewhere at the release

    function startDrag(~, ~)
        if busy, return, end
        releaseRay = [];
        fig.WindowButtonMotionFcn = @doDrag;
        fig.WindowButtonUpFcn     = @stopDrag;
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
        p0 = cp(1,:);                            % row 1 = front, row 2 = back
        d  = cp(2,:) - cp(1,:);                  % mouse ray direction
        pts = curvePoints();
        tv  = t;
        if isa(tv, 'function_handle'), tv = tv(); end
        if isempty(pts) || isempty(tv), return, end
        [tNew, k] = Nearest_Param_To_Ray(pts, p0, d, tv(:));
        if isempty(options.TLims)
            lims = [min(tv) max(tv)];
        else
            lims = options.TLims;
        end
        tNew = min(max(tNew, lims(1)), lims(2));
        moveFcn(tNew, k, p0, d)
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
