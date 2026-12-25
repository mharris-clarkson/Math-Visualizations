function S15_9_Jacobian_Motivation()
%% Jacobian Motivation: Area Distortion Under a Coordinate Transformation
% Shows a small rectangle in the (x,y) plane and its image under the
% transformation u(x,y), v(x,y) in the (u,v) plane. Toggles reveal the
% rectangle's edge vectors, the parallelogram spanned by the straight-line
% image of those edges, and the tangent-plane (Jacobian) approximation of
% that image.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
u = @(x,y) y./sqrt(x);
v = @(x,y) y.*sqrt(x);

x0 = 0.2; y0 = 0.3;
Dx = 0.5; Dy = 0.5;

xyMin  = 0.05;      % smallest x0, y0 on the sliders (u, v blow up at 0)
xyLims = [0 2];     % window of the (x,y) axes
N_plot = 30;        % points per curved edge of the image
limitDelta = 1e-4;  % Delta x, Delta y used at the "-> 0" slider end

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Jacobian Motivation', 2);
ax1 = app.ax(1);
ax2 = app.ax(2);

xlabel(ax1, '$x$'); ylabel(ax1, '$y$'); xlim(ax1, xyLims); ylim(ax1, xyLims);

% The (u,v) window holds the image of the whole (x,y) window, so it never
% has to change while the sliders move or the rectangle is dragged
[Xg, Yg] = meshgrid(linspace(xyMin, xyLims(2), 200));
uvLims = [0, 1.05*max(u(Xg, Yg), [], 'all'); 0, 1.05*max(v(Xg, Yg), [], 'all')];
xlabel(ax2, '$u$'); ylabel(ax2, '$v$'); xlim(ax2, uvLims(1,:)); ylim(ax2, uvLims(2,:));

%% Static graphics
rect1 = patch(ax1, [x0 x0+Dx x0+Dx x0], [y0 y0 y0+Dy y0+Dy], 'b', 'FaceAlpha', 0.4);
pt1   = plot(ax1, x0, y0, '.k', 'MarkerSize', 20);
edge1 = quiver(ax1, x0, y0, Dx, 0, 0, 'r', 'LineWidth', 2, 'Visible', 'off');
edge2 = quiver(ax1, x0, y0, 0, Dy, 0, 'r', 'LineWidth', 2, 'Visible', 'off');

rect2  = patch(ax2, NaN, NaN, 'b', 'FaceAlpha', 0.4);
pt2    = plot(ax2, NaN, NaN, '.k', 'MarkerSize', 20);
edge2a = quiver(ax2, 0, 0, 0, 0, 0, 'r', 'LineWidth', 2, 'Visible', 'off');
edge2b = quiver(ax2, 0, 0, 0, 0, 0, 'r', 'LineWidth', 2, 'Visible', 'off');

edgeParaPatch = patch(ax2, NaN, NaN, 'g', 'FaceAlpha', 0.4, 'Visible', 'off');
tangent1      = quiver(ax2, 0, 0, 0, 0, 0, 'b', 'LineWidth', 2, 'Visible', 'off');
tangent2      = quiver(ax2, 0, 0, 0, 0, 0, 'b', 'LineWidth', 2, 'Visible', 'off');
tanParaPatch  = patch(ax2, NaN, NaN, 'k', 'FaceAlpha', 0.4, 'Visible', 'off');

%% Build UI
NumControls = 7;
sx0 = app.addControl('slider', '$x_0 = $', 1, NumControls, @updatePlot, ...
'Default', x0, 'Min', xyMin, 'Max', xyLims(2), 'Number_format', '%.2f');
sy0 = app.addControl('slider', '$y_0 = $', 2, NumControls, @updatePlot, ...
'Default', y0, 'Min', xyMin, 'Max', xyLims(2), 'Number_format', '%.2f');
sDx = app.addControl('slider', '$\Delta x = $', 3, NumControls, @updatePlot, ...
'Default', Dx, 'Min', 0.01, 'Max', 1, 'Number_format', '%.2f', ...
    'LimitLabel', '$\Delta x \to 0$', 'LimitAt', "min", 'LimitValue', limitDelta);
sDy = app.addControl('slider', '$\Delta y = $', 4, NumControls, @updatePlot, ...
'Default', Dy, 'Min', 0.01, 'Max', 1, 'Number_format', '%.2f', ...
    'LimitLabel', '$\Delta y \to 0$', 'LimitAt', "min", 'LimitValue', limitDelta);
btnEdgeVec  = app.addControl('button', 'Show Edge Vectors', 5, NumControls, @toggleEdgeVec, 'ColorChange', true);
btnEdgePara = app.addControl('button', 'Show Edge Parallelogram', 6, NumControls, @toggleEdgePara, 'ColorChange', true);
btnTanPara  = app.addControl('button', 'Show Tangent Parallelogram', 7, NumControls, @toggleTanPara, 'ColorChange', true);

%% Mouse dragging in the (x,y) axes: black dot moves (x0,y0), red dot moves the
% opposite corner (sets Delta x, Delta y). Sliders are kept in sync.
corner1 = plot(ax1, x0+Dx, y0+Dy, 'o', 'MarkerSize', 9, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
set(rect1, 'ButtonDownFcn', @(~,~) startDrag('base'))
set(pt1,   'ButtonDownFcn', @(~,~) startDrag('base'))
set(corner1, 'ButtonDownFcn', @(~,~) startDrag('corner'))
set([edge1 edge2], 'PickableParts', 'none')
% Nothing but the three draggable objects reacts to the mouse, and the axes
% have no built-in rotate/pan to compete with the drag
set([rect2 pt2 edge2a edge2b edgeParaPatch tangent1 tangent2 tanParaPatch], ...
    'HitTest', 'off', 'PickableParts', 'none')
disableDefaultInteractivity(ax1)
disableDefaultInteractivity(ax2)
dragMode = ''; grabOffset = [0 0];
dragSliders = [sx0 sy0 sDx sDy];
tSlow = tic;            % throttles the slow LaTeX titles / slider labels while dragging
busy  = false;          % true while a mouse move is handled
lastPixel  = [];        % mouse position the last move was drawn for
releasePt  = [];        % ax1 position at the release ([] = still down)
mouseMoved = false;     % the mouse was elsewhere at the release
redraw(x0, y0, Dx, Dy, true)

function startDrag(mode)
    if busy, return, end
    dragMode = mode;
    releasePt = [];
    lastPixel = app.fig.CurrentPoint;
    cp = ax1.CurrentPoint(1,1:2);
    if strcmp(mode, 'base')
        grabOffset = [sx0.Value sy0.Value] - cp;   % keep grab spot under the mouse
    else
        grabOffset = [0 0];
    end
    for s = dragSliders, s.UserData.holdLabel = true; end
    app.fig.WindowButtonMotionFcn = @dragMove;
    app.fig.WindowButtonUpFcn     = @stopDrag;
end

function dragMove(~, ~)
    if busy || isempty(dragMode), return, end   % extra motion events are skipped
    busy = true;
    cleanup = onCleanup(@() releaseBusy());
    lastPixel = app.fig.CurrentPoint;
    moveTo(ax1.CurrentPoint(1,1:2))
    if ~isempty(releasePt), endDrag(), end      % released during this move
end

function moveTo(cp)
    cp = cp + grabOffset;
    % Set the values directly (UpdateUISlider parks the slider and calls drawnow)
    if strcmp(dragMode, 'base')
        setSlider(sx0, cp(1));
        setSlider(sy0, cp(2));
    else
        setSlider(sDx, cp(1) - sx0.Value);
        setSlider(sDy, cp(2) - sy0.Value);
    end
    % Titles and slider labels (LaTeX) are slow: at most 10 times a second
    slow = toc(tSlow) > 0.1;
    redraw(sx0.Value, sy0.Value, app.getValue(sDx), app.getValue(sDy), slow)
    if slow
        refreshLabels()
        tSlow = tic;
    end
    drawnow limitrate
end

function releaseBusy()
    busy = false;
end

function setSlider(s, val)
    s.Value = min(max(val, s.Min), s.Max);
end

function refreshLabels()
    for s = dragSliders, s.UserData.updateLabel(true), end
end

function stopDrag(~, ~)
    app.fig.WindowButtonMotionFcn = '';
    app.fig.WindowButtonUpFcn     = '';
    releasePt  = ax1.CurrentPoint(1,1:2);
    mouseMoved = ~isequal(app.fig.CurrentPoint, lastPixel);
    if busy, return, end                 % dragMove ends the drag when it is done
    busy = true;
    cleanup = onCleanup(@() releaseBusy());
    endDrag()
end

function endDrag()
    if mouseMoved, moveTo(releasePt), end
    dragMode = '';
    for s = dragSliders, s.UserData.holdLabel = false; end
    refreshLabels()
    updatePlot()                         % full redraw: titles and exact values
end

%% Callbacks
% The toggles only flip visibility and the button text; redraw always keeps
% every object's data current
function toggleEdgeVec(~, ~)
    tf = logical(btnEdgeVec.Value);
    set([edge1, edge2, edge2a, edge2b], 'Visible', onoff(tf))
    btnEdgeVec.String = toggleLabel(tf, 'Edge Vectors');
end

function toggleEdgePara(~, ~)
    tf = logical(btnEdgePara.Value);
    set(edgeParaPatch, 'Visible', onoff(tf))
    btnEdgePara.String = toggleLabel(tf, 'Edge Parallelogram');
end

function toggleTanPara(~, ~)
    tf = logical(btnTanPara.Value);
    set([tangent1, tangent2, tanParaPatch], 'Visible', onoff(tf))
    btnTanPara.String = toggleLabel(tf, 'Tangent Parallelogram');
end

function updatePlot(~, ~)
    % getValue returns limitDelta when a Delta slider is at its -> 0 end
    redraw(sx0.Value, sy0.Value, app.getValue(sDx), app.getValue(sDy), true)
end

%% Main Draw update function.
% full = false (while dragging) only moves the geometry; true also updates
% the LaTeX titles and areas.
function redraw(x0, y0, Dx, Dy, full)
    % Ax1: rectangle, point, edge vectors
    set(rect1, 'XData', [x0 x0+Dx x0+Dx x0], 'YData', [y0 y0 y0+Dy y0+Dy])
    set(pt1, 'XData', x0, 'YData', y0)
    set(corner1, 'XData', x0+Dx, 'YData', y0+Dy)
    set(edge1, 'XData', x0, 'YData', y0, 'UData', Dx, 'VData', 0)
    set(edge2, 'XData', x0, 'YData', y0, 'UData', 0, 'VData', Dy)

    % Ax2: curved image of the rectangle's boundary under (u,v)
    x_plot = [x0+zeros(1,N_plot), linspace(x0,x0+Dx,N_plot), x0+Dx+zeros(1,N_plot), linspace(x0+Dx,x0,N_plot)];
    y_plot = [linspace(y0,y0+Dy,N_plot), y0+Dy+zeros(1,N_plot), linspace(y0+Dy,y0,N_plot), y0+zeros(1,N_plot)];
    U_img = u(x_plot,y_plot);  V_img = v(x_plot,y_plot);
    set(rect2, 'XData', U_img, 'YData', V_img)
    set(pt2, 'XData', u(x0,y0), 'YData', v(x0,y0))

    % The three areas: curved image, edge parallelogram, tangent
    % parallelogram (= |det J| Dx Dy). Their ratio to Dx Dy tends to
    % |det J(x0,y0)| as Dx, Dy -> 0.
    vec1 = [u(x0+Dx,y0)-u(x0,y0); v(x0+Dx,y0)-v(x0,y0)];
    vec2 = [u(x0,y0+Dy)-u(x0,y0); v(x0,y0+Dy)-v(x0,y0)];
    % The Jacobian (numerical gradients) and the LaTeX titles are the slow
    % parts: only when full, or when the tangent parallelogram is shown
    needJ = full || strcmp(tanParaPatch.Visible, 'on');
    if needJ
        J = jacob_mat(x0, y0, u, v);
    end
    if full
        detJ     = abs(det(J));
        imgArea  = polyarea(U_img, V_img);
        edgeArea = abs(det([vec1, vec2]));
        title(ax1, {sprintf('Rectangle: area $\\Delta x\\,\\Delta y = %.4g$', Dx*Dy), ...
            'Drag the black dot to move $(x_0,y_0)$, the red dot to change $\Delta x,\Delta y$'})
        title(ax2, {sprintf('Areas: image $%.4g$, edge par. $%.4g$, tangent par. $%.4g$', ...
                            imgArea, edgeArea, detJ*Dx*Dy), ...
                    sprintf('image$/(\\Delta x\\,\\Delta y) = %.3f \\;\\to\\; |\\det J(x_0,y_0)| = %.3f$', ...
                            imgArea/(Dx*Dy), detJ)})
    end

    set(edge2a, 'XData', u(x0,y0), 'YData', v(x0,y0), ...
        'UData', u(x0+Dx,y0)-u(x0,y0), 'VData', v(x0+Dx,y0)-v(x0,y0))
    set(edge2b, 'XData', u(x0,y0), 'YData', v(x0,y0), ...
        'UData', u(x0,y0+Dy)-u(x0,y0), 'VData', v(x0,y0+Dy)-v(x0,y0))

    % Edge parallelogram: straight-line image of the two straight edges
    base = [u(x0,y0); v(x0,y0)];
    pts  = [base, base+vec1, base+vec1+vec2, base+vec2];
    set(edgeParaPatch, 'XData', pts(1,:), 'YData', pts(2,:))

    % Tangent parallelogram: the Jacobian's linear approximation of the image
    if needJ
        t1 = Dx*J(:,1); t2 = Dy*J(:,2);
        set(tangent1, 'XData', base(1), 'YData', base(2), 'UData', t1(1), 'VData', t1(2))
        set(tangent2, 'XData', base(1), 'YData', base(2), 'UData', t2(1), 'VData', t2(2))
        pts = [base, base+t1, base+t1+t2, base+t2];
        set(tanParaPatch, 'XData', pts(1,:), 'YData', pts(2,:))
    end
end

end

%% Stateless helpers
function J = jacob_mat(x, y, funx, funy)
% Jacobian matrix [u_x u_y; v_x v_y]
J = [Grad_f(funx, [x; y]).'; Grad_f(funy, [x; y]).'];
end

