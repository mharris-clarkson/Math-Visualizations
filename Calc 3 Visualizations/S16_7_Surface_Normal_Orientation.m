function S16_7_Surface_Normal_Orientation()
%% Unit normal and orientation of the surface S: z = x^2 - y^2.
%  A red point sits on the saddle with its unit normal
%      n = <-f_x, -f_y, 1> / sqrt(1 + f_x^2 + f_y^2)
%  drawn as an arrow. Drag the point with the mouse (or use the sliders) to
%  watch n follow the surface; the normal changes continuously, which is
%  what makes the surface orientable.
%    x0, y0 sliders     - move the point
%    Orientation button - swap between the upward normal (blue) and the
%                         downward normal -n (red); the other choice is
%                         shown as a faint arrow
%  The faint arrows on a grid show the whole normal field n(x,y) of the
%  chosen orientation, so it is clear that one continuous choice exists.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
f = @(x,y) x.^2 - y.^2;   % surface z = f(x,y)

x0 = 0.0;                 % starting point
y0 = 0.0;
xlims = [-2 2]; ylims = [-2 2];
res      = 100;           % grid points per side for the surface
arrowLen = 0.75;          % length of the normal arrow
nRay     = 400;           % samples along the mouse ray when dragging
nGrid    = 9;             % faint normals per side showing the whole field
gridLen  = 0.5;           % length of the faint normals

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Surface normal and orientation', 1);
ax  = app.ax(1);

%% Optional math functions for plot computations
% Unit normal n = <-f_x, -f_y, 1>/|.| of the chosen orientation, one row per
% point (x and y may be arrays)
    function nv = computeNormal(x, y)
        nv = [-Diffx_f(f, x(:), y(:)), -Diffy_f(f, x(:), y(:)), ones(numel(x), 1)];
        nv = orientation * nv ./ vecnorm(nv, 2, 2);
    end

%% Make the initial plots
orientation = 1;          % +1 upward normal, -1 downward normal

[X, Y] = meshgrid(linspace(xlims(1), xlims(2), res), ...
                  linspace(ylims(1), ylims(2), res));
Z = f(X, Y);
surf(ax, X, Y, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
Pretty_Color_Centered(ax, Z, 'colorbar', 'off');

% Point (clickable: starts a drag)
ptHandle = plot3(ax, x0, y0, f(x0,y0), 'ro', ...
    'MarkerSize', 10, 'LineWidth', 2, 'MarkerFaceColor', 'r');

% Faint normals on a grid: the whole field n(x,y)
[XG, YG] = meshgrid(linspace(xlims(1), xlims(2), nGrid), linspace(ylims(1), ylims(2), nGrid));
nG = computeNormal(XG, YG);
fieldHandle = quiver3(ax, XG(:), YG(:), f(XG(:), YG(:)), ...
    gridLen*nG(:,1), gridLen*nG(:,2), gridLen*nG(:,3), 0, ...
    'Color', [0.6 0.7 1], 'LineWidth', 0.8);

n = computeNormal(x0, y0);
% The opposite normal -n, faint
ghostHandle = quiver3(ax, x0, y0, f(x0,y0), ...
    -arrowLen*n(1), -arrowLen*n(2), -arrowLen*n(3), 0, ...
    'LineWidth', 1, 'MaxHeadSize', 2, 'Color', [1 0.7 0.7], 'LineStyle', '--');
normalHandle = quiver3(ax, x0, y0, f(x0,y0), ...
    arrowLen*n(1), arrowLen*n(2), arrowLen*n(3), 0, ...
    'LineWidth', 2, 'MaxHeadSize', 2, 'Color', 'b');

%% Plot elements are done - Make pretty
xlim(ax, xlims); ylim(ax, ylims)
view(ax, -27, 63)

%% Build UI
NumControls = 3;
sX = app.addControl('slider', '$x_0 = $', 1, NumControls, @moveFromSliders, ...
    'Default', x0, 'Min', xlims(1), 'Max', xlims(2));
sY = app.addControl('slider', '$y_0 = $', 2, NumControls, @moveFromSliders, ...
    'Default', y0, 'Min', ylims(1), 'Max', ylims(2));
btnOrient = app.addControl('button', '', 3, NumControls, @toggleOrientation, ...
    'Toggle', ["Swap orientation", "Back to standard"], 'ColorChange', true);

% Click or drag on the surface to move the point (after all plots are made)
Drag_Point_On_Surface(ax, f, xlims, ylims, @dragPoint, 'nRay', nRay);

updatePlot()

%% Functions for UI elements
    function moveFromSliders(~, ~)
        x0 = sX.Value;
        y0 = sY.Value;
        updatePlot()
    end

    function toggleOrientation(~, ~)
        if btnOrient.Value
            orientation = -1;
        else
            orientation = 1;
        end
        updatePlot()
    end

    function dragPoint(x, y)
        sX.Value = x;   % sliders follow the mouse (labels update on Value change)
        sY.Value = y;
        moveFromSliders()
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        z0 = f(x0, y0);
        n  = computeNormal(x0, y0);

        if orientation == 1
            col = 'b';  colField = [0.6 0.7 1];  colGhost = [1 0.7 0.7];
            name = 'Upward';
        else
            col = 'r';  colField = [1 0.7 0.7];  colGhost = [0.6 0.7 1];
            name = 'Downward';
        end
        nG = computeNormal(XG, YG);
        set(fieldHandle, 'UData', gridLen*nG(:,1), 'VData', gridLen*nG(:,2), ...
            'WData', gridLen*nG(:,3), 'Color', colField);
        set(ghostHandle, 'XData', x0, 'YData', y0, 'ZData', z0, ...
            'UData', -arrowLen*n(1), 'VData', -arrowLen*n(2), 'WData', -arrowLen*n(3), ...
            'Color', colGhost);

        set(ptHandle, 'XData', x0, 'YData', y0, 'ZData', z0);
        set(normalHandle, 'XData', x0, 'YData', y0, 'ZData', z0, ...
            'UData', arrowLen*n(1), 'VData', arrowLen*n(2), 'WData', arrowLen*n(3), ...
            'Color', col);
        title(ax, {sprintf('%s unit normal at $(%.2f, %.2f, %.2f)$: $\\mathbf{n} = \\langle %.2f, %.2f, %.2f \\rangle$', ...
            name, x0, y0, z0, n(1), n(2), n(3)), ...
            sprintf('$S$ is orientable: the %s normal field is continuous on all of $S$', lower(name)), ...
            'Click or drag on the surface to move the red point'})
    end

end
