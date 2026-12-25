function S15_1_Iterated_Integral_Definition()
%% Iterated Integral Definition
% Visualizes the iterated-integral idea: a moving plane sweeps across the
% surface in x. Each black curve (one per fixed y) is the inner integral
% accumulated so far, int_{x_min}^{x} f(s,y) ds. On the far wall the red
% curve is the full inner integral g(y) = int f(x,y) dx and the green area
% under it is the outer integral int g(y) dy, i.e. the double integral.
%
% Drag the diamond on the plane to sweep it by hand (the slider follows).
% Dragging anywhere else turns the view.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
r2 = @(x,y) x.^2 + y.^2;
f  = @(x,y) 2*exp(1)*exp(1 ./ (r2(x,y)-1 + (r2(x,y)>=1)));
f  = @(x,y) (r2(x,y)<1) .* f(x,y);
% f = @(x,y) sin(pi*x.^2.*(y+1).^2);   % alternative "bumpy" function

xlims = [-1, 1]; Nx = 80;
ylims = [-1, 1]; Ny = 25;

NyHighRes = 500;   % resolution of the red curve / green area on the far wall
NxHighRes = 1000;  % x samples used to integrate that curve

titleIdea  = 'Iterated Integral Idea: drag the diamond to sweep the plane';
titleGreen = 'Iterated integral is the green area';

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Interactive Double Integral Definition', 1);
axis(app.ax, 'equal')
view(app.ax, 3)
title(app.ax, titleIdea)
zlabel(app.ax, '$f(x,y)$')

%% Precompute math
xvec = linspace(xlims(1), xlims(2), Nx);
yvec = linspace(ylims(1), ylims(2), Ny);
dx   = xvec(2) - xvec(1);

[X, Y] = meshgrid(xvec, yvec);
Z = f(X, Y);

% Zint(j,i) = running integral along x up to xvec(i) at yvec(j)
Zint = [zeros(Ny, 1), cumsum(Z(:, 2:end), 2)*dx];

% Full inner integral g(y) = int f(x,y) dx evaluated directly on a fine grid
yvecHigh    = linspace(ylims(1), ylims(2), NyHighRes);
[XH, YH]    = meshgrid(linspace(xlims(1), xlims(2), NxHighRes), yvecHigh);
gHigh       = trapz(XH(1,:), f(XH, YH), 2);          % NyHighRes x 1
zPlaneMax   = max(gHigh);

%% Static graphics
surf(app.ax, X, Y, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.75)
colormap(app.ax, Pretty_Colormap('amp'))
Pretty_Plot(app.ax)

ypoints = [ylims(1), ylims(1), ylims(2), ylims(2)];
zpoints = [0, zPlaneMax, zPlaneMax, 0];
hPlane  = patch(app.ax, NaN, NaN, NaN, 'k', 'FaceAlpha', 0.25, 'EdgeColor', 'k');

% All Ny running-integral curves as one NaN-separated line
hCurves = plot3(app.ax, NaN, NaN, NaN, 'k', 'LineWidth', 1.5);

hRedCurve = plot3(app.ax, xvec(end)*ones(size(yvecHigh)), yvecHigh, gHigh, ...
    'r', 'LineWidth', 3, 'Visible', 'off');

Yfill = [yvecHigh, fliplr(yvecHigh)];
Zfill = [zeros(size(gHigh')), fliplr(gHigh')];
Xfill = xvec(end)*ones(size(Yfill));
hGreenArea = patch(app.ax, Xfill, Yfill, Zfill, 'g', ...
    'FaceAlpha', 0.35, 'EdgeColor', 'none', 'Visible', 'off');

redraw(1)

%% Build UI
NumControls = 4;
xSlider  = app.addControl('slider', '$x = $', 1, NumControls, @updatePlot, ...
'colOrRow', 'row', 'Default', xvec(1), 'Min', xlims(1), 'Max', xlims(2), 'Number_format', '%.3f');
app.addControl('button', 'View Collapsed Plane', 2, NumControls, @rotateToSideView, 'colOrRow', 'row');
btnRed   = app.addControl('button', 'Show Red Curve', 3, NumControls, @toggleRedCurve, ...
'ColorChange', true, 'colOrRow', 'row');
btnGreen = app.addControl('button', 'Show Green Area', 4, NumControls, @toggleGreenArea, ...
'ColorChange', true, 'colOrRow', 'row');

%% Draggable diamond on the top edge of the plane (sticks near multiples of 0.25)
axis(app.ax, 'manual')
hDrag = Drag_Handles_On_Curves(app.ax, xSlider, @diamondPoint, @diamondCurve, ...
    @updatePlot, 'Snap', 0.25);

%% Callbacks
function updatePlot(~, ~)
    i = round((xSlider.Value - xvec(1))/dx) + 1;
    redraw(min(max(i, 1), Nx))
    hDrag.update()
end

function P = diamondPoint()
    P = [hPlane.XData(1), mean(ylims), zPlaneMax];
    % Seen face on, the plane does not move on screen: put the diamond out
    % of sight (more than about 10 degrees away it is back)
    [az, el] = view(app.ax);
    if abs(sind(az)*cosd(el)) > 0.985
        P(2) = 1e3;
    end
end

% The line the diamond moves on and its slider values
function [C, t] = diamondCurve(~)
    t = linspace(xlims(1), xlims(2), 401)';
    C = [t, mean(ylims) + 0*t, zPlaneMax + 0*t];
end

function redraw(i)
    xi = xvec(i);
    set(hPlane, 'XData', xi*[1 1 1 1], 'YData', ypoints, 'ZData', zpoints)

    Xmat = [repmat(xvec(1:i), Ny, 1), nan(Ny, 1)];
    Ymat = [yvec(:).*ones(1, i), nan(Ny, 1)];
    Zmat = [Zint(:, 1:i), nan(Ny, 1)];
    set(hCurves, 'XData', reshape(Xmat.', 1, []), ...
                 'YData', reshape(Ymat.', 1, []), ...
                 'ZData', reshape(Zmat.', 1, []))
end

function toggleRedCurve(~, ~)
    tf = logical(btnRed.Value);
    set(hRedCurve, 'Visible', onoff(tf))
    btnRed.String = toggleLabel(tf, 'Red Curve');
end

function toggleGreenArea(~, ~)
    tf = logical(btnGreen.Value);
    set(hGreenArea, 'Visible', onoff(tf))
    btnGreen.String = toggleLabel(tf, 'Green Area');
    if tf
        title(app.ax, titleGreen)
    else
        title(app.ax, titleIdea)
    end
end

function rotateToSideView(~, ~)
    Animate_View(app.ax, 90, 0)
end

end
