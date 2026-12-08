function S15_3_Polar_Jacobian()
%% Cartesian vs Polar Area Elements (Draggable)
% Shows a small Cartesian rectangle and a small polar "wedge" element,
% both draggable with the mouse, each displaying its own area as it
% moves -- a hands-on comparison of dA = dx*dy vs dA = r*dr*dtheta.
% Sliders set Delta x, Delta y, Delta r and Delta theta. The title compares the wedge's exact
% area 1/2((r+Delta r)^2 - r^2) Delta theta with r Delta r Delta theta:
% their ratio 1 + Delta r/(2r) goes to 1 as the wedge shrinks, which is
% why dA = r dr dtheta.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
x0 = 2; dx = 1;
y0 = 2; dy = 1;
dtheta = 1; dr = 1;
dMin = 0.05;   % smallest side length on the sliders
dMax = 2;      % largest side length on the sliders

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Cartesian vs Polar (Draggable)', 1);
ax = app.ax(1);
axis(ax, 'equal')
Pretty_Plot(app.ax)
xlim(ax, [-4 4]); ylim(ax, [-4 4]);

%% Cartesian patch
xC = [x0 x0+dx x0+dx x0];
yC = [y0 y0 y0+dy y0+dy];
hCart = patch(ax, xC, yC, 'b', 'FaceAlpha', 0.4, 'ButtonDownFcn', @startDragCartesian);
hCartText = text(ax, 0, 0, '', 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', 'FontSize', 14, 'FontWeight', 'bold', ...
    'PickableParts', 'none');   % clicks pass through to the patch

%% Polar patch
[theta0, r0] = cart2pol(x0, y0);
hPolar = patch(ax, NaN, NaN, 'r', 'FaceAlpha', 0.4, 'ButtonDownFcn', @startDragPolar);
hPolarText = text(ax, 0, 0, '', 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', 'FontSize', 14, 'FontWeight', 'bold', ...
    'PickableParts', 'none');

%% Build UI
NumControls = 4;
sDx  = app.addControl('slider', '$\Delta x = $', 1, NumControls, @changeSize, ...
    'Default', dx, 'Min', dMin, 'Max', dMax);
sDy  = app.addControl('slider', '$\Delta y = $', 2, NumControls, @changeSize, ...
    'Default', dy, 'Min', dMin, 'Max', dMax);
sDr  = app.addControl('slider', '$\Delta r = $', 3, NumControls, @changeSize, ...
    'Default', dr, 'Min', dMin, 'Max', dMax);
sDth = app.addControl('slider', '$\Delta\theta = $', 4, NumControls, @changeSize, ...
    'Default', dtheta, 'Min', dMin, 'Max', dMax);

drawPolar()

%% Shared drag state
dragging    = '';
startPoint  = [0 0];
startParams = struct;

%% Callbacks
function changeSize(~, ~)
    dx     = sDx.Value;
    dy     = sDy.Value;
    dr     = sDr.Value;
    dtheta = sDth.Value;
    drawCartesian()
    drawPolar()
end

function startDragCartesian(~, ~)
    dragging   = 'cart';
    startPoint = ax.CurrentPoint(1,1:2);
    startParams.x0 = x0;
    startParams.y0 = y0;
    app.fig.WindowButtonMotionFcn = @draggingMotion;
    app.fig.WindowButtonUpFcn     = @stopDrag;
end

function startDragPolar(~, ~)
    dragging   = 'polar';
    startPoint = ax.CurrentPoint(1,1:2);
    startParams.r0     = r0;
    startParams.theta0 = theta0;
    app.fig.WindowButtonMotionFcn = @draggingMotion;
    app.fig.WindowButtonUpFcn     = @stopDrag;
end

function draggingMotion(~, ~)
    cp = ax.CurrentPoint(1,1:2);
    dp = cp - startPoint;

    switch dragging
        case 'cart'
            x0 = startParams.x0 + dp(1);
            y0 = startParams.y0 + dp(2);
            drawCartesian()
        case 'polar'
            cx = startParams.r0*cos(startParams.theta0) + dp(1);
            cy = startParams.r0*sin(startParams.theta0) + dp(2);
            [theta0, r0] = cart2pol(cx, cy);
            drawPolar()
    end
end

function stopDrag(~, ~)
    app.fig.WindowButtonMotionFcn = '';
    app.fig.WindowButtonUpFcn     = '';
    dragging = '';
end

%% Main Draw update functions.
% The rectangle x0 <= x <= x0 + dx, y0 <= y <= y0 + dy
function drawCartesian()
    set(hCart, 'XData', [x0 x0+dx x0+dx x0], 'YData', [y0 y0 y0+dy y0+dy])
    updateAreaText()
end

% The wedge r0 <= r <= r0 + dr, theta0 <= theta <= theta0 + dtheta
function drawPolar()
    theta = linspace(theta0, theta0+dtheta, 200);
    [xt1, yt1] = pol2cart(theta, r0);
    [xt2, yt2] = pol2cart(fliplr(theta), r0+dr);
    set(hPolar, 'XData', [xt1 xt2], 'YData', [yt1 yt2])
    updateAreaText()
end

% Both areas, written at the centroid of each element, and the comparison
% of the wedge's exact area with r dr dtheta in the title
function updateAreaText()
    A_cart  = dx*dy;
    A_polar = 0.5*((r0+dr)^2 - r0^2)*dtheta;
    A_jac   = r0*dr*dtheta;

    xc = x0 + dx/2;
    yc = y0 + dy/2;

    r1 = r0; r2 = r0 + dr;
    rc = (2/3)*(r2^3 - r1^3)/(r2^2 - r1^2);
    tc = theta0 + dtheta/2;
    [xp, yp] = pol2cart(tc, rc);

    set(hCartText, 'Position', [xc yc], 'String', sprintf('%.3f', A_cart))
    set(hPolarText, 'Position', [xp yp], 'String', sprintf('%.3f', A_polar))
    title(ax, {sprintf(['Wedge: exact area $\\frac{1}{2}\\left((r+\\Delta r)^2 - r^2\\right)\\Delta\\theta = %.4f$, ' ...
        '$\\quad$ $r\\,\\Delta r\\,\\Delta\\theta = %.4f$'], A_polar, A_jac), ...
        sprintf('ratio $= 1 + \\frac{\\Delta r}{2r} = %.4f \\to 1$ as $\\Delta r, \\Delta\\theta \\to 0$ $\\quad$ (drag the blue rectangle or red wedge)', ...
        A_polar/A_jac)})
end

end
