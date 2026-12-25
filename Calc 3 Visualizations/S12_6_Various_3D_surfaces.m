function S12_6_Various_3D_surfaces()
%% Plots the 3D surfaces of Lecture 5 alongside their contour plots,
%  introducing the connection between surface geometry and level curves.
%  The same contour has the same colour in both plots.
%  Cycles through the seven examples with Previous/Next buttons.
%  Complements Lecture 5 for MA 231.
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
exampleIdx = 1; % Starting example (1-7)

green = [0 0.5 0];  red = [0.9 0 0];  blue = [0 0 0.9];  black = [0 0 0];

% One struct per example: the type of surface, the LaTeX of the equation, a
% function that builds the surface data [X,Y,Z], a function that builds the
% contour at level k, the contours as rows of {levels k, colour, label}, the
% two variables in the contour plot, the length of the axis arrows, the data
% aspect ratio ([1 1 2] draws z at half height) and the view. Everything else is shared by drawExample.
ex = struct('name', {}, 'tex', {}, 'grid', {}, 'curve', {}, 'contours', {}, 'plane', {}, 'axisLen', {}, 'aspect', {}, 'view', {});
ex(1) = struct('name', 'Parabolic Cylinder', 'tex', 'y = x^2', ...
    'grid', @gridSideways, 'curve', @curveSideways, ...
    'contours', {{-2:2, blue, 'every $z = k$'}}, ...
    'plane', [1 2], 'axisLen', [3 3.5 3.5], 'aspect', [1 1 1], 'view', [120 20]);
ex(2) = struct('name', 'Parabolic Cylinder', 'tex', 'z = 4 - x^2', ...
    'grid', @gridSheet, 'curve', @curveSheet, ...
    'contours', {{0, green, '$z = 0$'; 3, red, '$z = 3$'; 4, blue, '$z = 4$'}}, ...
    'plane', [1 2], 'axisLen', [3.5 3.5 6], 'aspect', [1 1 2], 'view', [120 25]);
ex(3) = struct('name', 'Elliptic Paraboloid', 'tex', 'z = x^2 + 4y^2', ...
    'grid', @gridParaboloid, 'curve', @curveParaboloid, ...
    'contours', {{0, black, '$z = 0$'; 1, red, '$z = 1$'; 4, green, '$z = 4$'}}, ...
    'plane', [1 2], 'axisLen', [3 3 6], 'aspect', [1 1 2], 'view', [120 25]);
ex(4) = struct('name', 'Paraboloid on its Side', 'tex', 'x = 4 - y^2 - z^2', ...
    'grid', @gridSideParaboloid, 'curve', @curveSideParaboloid, ...
    'contours', {{0, green, '$x = 0$'; 3, red, '$x = 3$'; 4, black, '$x = 4$'}}, ...
    'plane', [2 3], 'axisLen', [6 3.5 3.5], 'aspect', [1 1 1], 'view', [150 20]);
ex(5) = struct('name', 'Hyperbolic Paraboloid (Saddle)', 'tex', 'z = x^2 - y^2', ...
    'grid', @gridSaddle, 'curve', @curveSaddle, ...
    'contours', {{-1, red, '$z = -1$'; 0, black, '$z = 0$'; 1, green, '$z = 1$'}}, ...
    'plane', [1 2], 'axisLen', [3.5 3.5 6], 'aspect', [1 1 2], 'view', [120 25]);
ex(6) = struct('name', 'Hyperboloid of One Sheet', 'tex', 'x^2 + y^2 - z^2 = 4', ...
    'grid', @gridHyperboloid, 'curve', @curveHyperboloid, ...
    'contours', {{0, red, '$z = 0$'; [-2 2], green, '$z = \pm 2$'}}, ...
    'plane', [1 2], 'axisLen', [6 6 6], 'aspect', [1 1 1], 'view', [120 25]);
ex(7) = struct('name', 'Cone', 'tex', 'x^2 + y^2 - z^2 = 0', ...
    'grid', @gridCone, 'curve', @curveCone, ...
    'contours', {{0, black, '$z = 0$'; [-1 1], red, '$z = \pm 1$'; [-2 2], green, '$z = \pm 2$'}}, ...
    'plane', [1 2], 'axisLen', [5 5 5], 'aspect', [1 1 1], 'view', [120 25]);

nPts = 101;   % grid points per side (odd, so the tip of the cone is a grid point)

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
% Two side-by-side panels: surface (left) and contour plot (right)
app = uiFigure(ex(exampleIdx).name, 2);
ax_left  = app.ax(1);
ax_right = app.ax(2);

%% Optional math functions for plot computations
% Shared drawing routine for every example
    function drawExample(idx)
        cla(ax_left);  cla(ax_right)
        hold(ax_left,  'on'); hold(ax_right, 'on')

        E = ex(idx);
        xyz = 'xyz';
        [X, Y, Z] = E.grid();

        % Solid shaded surface: a see-through mesh can be read two ways
        surf(ax_left, X, Y, Z, 'FaceColor', [0.55 0.7 1], 'EdgeColor', 'none', ...
            'FaceLighting', 'gouraud', 'AmbientStrength', 0.45, ...
            'DiffuseStrength', 0.65, 'SpecularStrength', 0.1)
        plot_xyz_axis(ax_left, E.axisLen(1), E.axisLen(2), E.axisLen(3))

        % Axis lines of the contour plot
        xline(ax_right, 0, 'k', 'LineWidth', 1.5, 'Layer', 'bottom');
        yline(ax_right, 0, 'k', 'LineWidth', 1.5, 'Layer', 'bottom');

        % Every contour, on the surface and in the contour plot
        h = gobjects(1, size(E.contours, 1));
        for g = 1:numel(h)
            [levels, col] = E.contours{g, 1:2};
            for k = levels
                P = cell(1, 3);
                [P{:}] = E.curve(k);
                style = {'Color', col, 'LineWidth', 4};
                if all(cellfun(@(p) max(p) - min(p), P) < 1e-9)
                    style = [style, {'Marker', '.', 'MarkerSize', 35}]; %#ok<AGROW> % a single point
                end
                plot3(ax_left, P{:}, style{:})
                h(g) = plot(ax_right, P{E.plane}, style{:});
            end
        end

        view(ax_left, E.view)
        camlight(ax_left, 'headlight')
        Pretty_Plot(ax_left)
        daspect(ax_left, E.aspect)
        % Leave room around the plot, so the axis letters miss the tick labels
        axis(ax_left, axis(ax_left) + 0.5*[-1 1 -1 1 -1 1])
        title(ax_left, {sprintf('Example %d: $%s$', idx, E.tex), E.name})

        Pretty_Plot(ax_right)
        axis(ax_right, 'equal')
        axis(ax_right, 3*[-1 1 -1 1])
        xlabel(ax_right, ['$' xyz(E.plane(1)) '$'])
        ylabel(ax_right, ['$' xyz(E.plane(2)) '$'])
        title(ax_right, ['Contours $' xyz(setdiff(1:3, E.plane)) ' = k$'])
        legend(ax_right, h, E.contours(:,3), 'Interpreter', 'latex', ...
            'Location', 'southoutside', 'Orientation', 'horizontal')

        app.fig.Name = sprintf('Example %d: %s', idx, E.name);
    end

% Surface data and contours for each example. Contours with two pieces have
% a NaN between them.
    function [X, Y, Z] = gridSideways()
        [X, Z] = meshgrid(linspace(-1.5, 1.5, nPts), linspace(-2, 2, nPts));
        Y = X.^2;
    end
    function [X, Y, Z] = curveSideways(k)
        X = linspace(-1.5, 1.5, nPts);
        Y = X.^2;
        Z = k + 0*X;
    end

    function [X, Y, Z] = gridSheet()
        [X, Y] = meshgrid(linspace(-2, 2, nPts));
        Z = 4 - X.^2;
    end
    function [X, Y, Z] = curveSheet(k)
        X = sqrt(4 - k)*[1 1 NaN -1 -1];
        Y = [-2 2 NaN -2 2];
        Z = k + 0*X;
    end

    function [X, Y, Z] = gridParaboloid()
        [r, t] = meshgrid(linspace(0, 2, nPts), linspace(0, 2*pi, nPts));
        X = r.*cos(t);
        Y = r.*sin(t)/2;
        Z = r.^2;
    end
    function [X, Y, Z] = curveParaboloid(k)
        [X, Y] = circle(sqrt(k));
        Y = Y/2;
        Z = k + 0*X;
    end

    function [X, Y, Z] = gridSideParaboloid()
        [r, t] = meshgrid(linspace(0, 2, nPts), linspace(0, 2*pi, nPts));
        X = 4 - r.^2;
        Y = r.*cos(t);
        Z = r.*sin(t);
    end
    function [X, Y, Z] = curveSideParaboloid(k)
        [Y, Z] = circle(sqrt(4 - k));
        X = k + 0*Y;
    end

    function [X, Y, Z] = gridSaddle()
        [X, Y] = meshgrid(linspace(-2, 2, nPts));
        Z = X.^2 - Y.^2;
    end
    function [X, Y, Z] = curveSaddle(k)
        s = linspace(-1, 1, nPts)*sqrt(4 - abs(k));
        X = [sqrt(s.^2 + abs(k)), NaN, -sqrt(s.^2 + abs(k))];
        Y = [s, NaN, s];
        if k < 0, [X, Y] = deal(Y, X); end   % crosses the y axis instead
        Z = k + 0*X;
    end

    function [X, Y, Z] = gridHyperboloid()
        [Z, t] = meshgrid(linspace(-3, 3, nPts), linspace(0, 2*pi, nPts));
        X = sqrt(Z.^2 + 4) .* cos(t);
        Y = sqrt(Z.^2 + 4) .* sin(t);
    end
    function [X, Y, Z] = curveHyperboloid(k)
        [X, Y] = circle(sqrt(k^2 + 4));
        Z = k + 0*X;
    end

    function [X, Y, Z] = gridCone()
        [Z, t] = meshgrid(linspace(-3, 3, nPts), linspace(0, 2*pi, nPts));
        X = abs(Z) .* cos(t);
        Y = abs(Z) .* sin(t);
    end
    function [X, Y, Z] = curveCone(k)
        [X, Y] = circle(abs(k));
        Z = k + 0*X;
    end

    function [U, V] = circle(r)
        t = linspace(0, 2*pi, nPts);
        U = r*cos(t);
        V = r*sin(t);
    end

%% Make the initial plots
drawExample(exampleIdx)

%% Build UI
NumControls = 2;
app.addPrevNext(1, NumControls, numel(ex), @drawExample);
app.galleryIdx = exampleIdx;
end
