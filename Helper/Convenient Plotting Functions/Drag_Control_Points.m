function Drag_Control_Points(ax, hPts, onMove, options)
%% Click near a control point in an axes and drag it with the mouse
% After this call, pressing the mouse in ax grabs the point of hPts nearest
% the click (if it is within GrabRadius, measured in fractions of the plot
% size, see Nearest_Control_Point). While the button is held the point
% follows the mouse, kept inside a box, and onMove(idx, x, y) is called on
% every move with its new position. Releasing the button lets go.
%
% The mouse position is where the mouse ray meets the plane z = PlaneZ, so
% it works both in 2D axes and for points on the floor of a 3D axes.
%
% Call it AFTER all plots are made: it turns off clicks on every object in
% ax (so the clicks reach the axes) and turns off the built-in rotate/pan
% on drag, which would compete with moving the point.
%
%% Syntax
%
% hCP = plot(ax, px, py, 'd');
% Drag_Control_Points(ax, hCP, @(i, x, y) movePoint(i, x, y))
% Drag_Control_Points(ax, hCP, onMove, 'GrabRadius', 0.04, 'Margin', 0.02)
% Drag_Control_Points(ax, hCP, onMove, 'XLims', [-1.45 1.65], 'YLims', [-0.25 1.5])
%
% where, for example,
%   function movePoint(i, x, y)
%       px(i) = x;  py(i) = y;      % keep the script's copy in step
%       updatePlot()
%   end
%
% Inputs:
%
% ax            - axes holding the control points.
% hPts          - line (markers) whose XData/YData are the control points.
%                 Positions are read from it at every click, so the
%                 script may move the points itself too.
% onMove        - called as onMove(idx, x, y) while a point is dragged.
% 'GrabRadius'  - grab distance in fractions of the plot size (default 0.05).
% 'XLims'       - [xmin xmax] box the point is kept in (default: the axes
%                 x limits at the time of the click, moved in by Margin).
% 'YLims'       - [ymin ymax] likewise.
% 'Margin'      - fraction of the axes size the default box is moved in
%                 from each edge (default 0).
% 'PlaneZ'      - height of the plane the mouse ray is cut with (default 0).
% 'UpdatePoints'- move the marker in hPts as well (default true).
% 'OnRelease'   - optional function called as OnRelease(idx) on release.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    ax
    hPts
    onMove                 function_handle
    options.GrabRadius     (1,1) double = 0.05
    options.XLims          double = []
    options.YLims          double = []
    options.Margin         (1,1) double = 0
    options.PlaneZ         (1,1) double = 0
    options.UpdatePoints   (1,1) logical = true
    options.OnRelease      = []
end

fig = ancestor(ax, 'figure');
dragIdx = [];
box = [0 1 0 1];

% Every plotted object ignores clicks so they reach the axes' ButtonDownFcn
set(ax.Children, 'HitTest', 'off', 'PickableParts', 'none')
disableDefaultInteractivity(ax)
ax.ButtonDownFcn = @startDrag;

    function startDrag(~, ~)
        P = mousePoint();
        if isempty(P), return, end
        xl = xlim(ax);  yl = ylim(ax);
        idx = Nearest_Control_Point(hPts.XData, hPts.YData, P, ...
            [diff(xl) diff(yl)], options.GrabRadius);
        if isempty(idx), return, end
        dragIdx = idx;
        box = [xl + options.Margin*diff(xl)*[1 -1], yl + options.Margin*diff(yl)*[1 -1]];
        if ~isempty(options.XLims), box(1:2) = options.XLims; end
        if ~isempty(options.YLims), box(3:4) = options.YLims; end
        fig.WindowButtonMotionFcn = @doDrag;
        fig.WindowButtonUpFcn     = @stopDrag;
    end

    function doDrag(~, ~)
        if isempty(dragIdx), return, end
        P = mousePoint();
        if isempty(P), return, end
        x = min(max(P(1), box(1)), box(2));
        y = min(max(P(2), box(3)), box(4));
        if options.UpdatePoints && isgraphics(hPts)
            hPts.XData(dragIdx) = x;
            hPts.YData(dragIdx) = y;
        end
        onMove(dragIdx, x, y)
    end

    function stopDrag(~, ~)
        idx = dragIdx;
        dragIdx = [];
        fig.WindowButtonMotionFcn = '';
        fig.WindowButtonUpFcn     = '';
        if ~isempty(options.OnRelease) && ~isempty(idx)
            options.OnRelease(idx)
        end
    end

    % Where the mouse ray meets the plane z = PlaneZ ([] if parallel to it)
    function P = mousePoint()
        cp = ax.CurrentPoint;                    % row 1 = front, row 2 = back
        dz = cp(2,3) - cp(1,3);
        if abs(dz) < 1e-12
            if is2D(ax)
                P = cp(1,1:2);
            else
                P = [];
            end
        else
            P = cp(1,1:2) + (options.PlaneZ - cp(1,3))/dz*(cp(2,1:2) - cp(1,1:2));
        end
    end
end

function tf = is2D(ax)
[~, el] = view(ax);
tf = abs(el) == 90;
end
