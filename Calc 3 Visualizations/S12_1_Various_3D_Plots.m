function S12_1_Various_3D_Plots()
%% Plots various surfaces and regions in 3D for exploring the connection
%  between equations and the regions they describe. Cycles through five
%  examples with Previous/Next buttons.
%  Complements Lecture 1 for MA 231.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
exampleIdx = 1; % Starting example (1-5)

nGrid   = 30;   % points per side for planes
nSphere = 100;  % sphere resolution
nCirc   = 200;  % points around circles and cylinders

% One struct per example: title, legend entries, the size of the x/y/z axis
% arrows, whether the axes are equal, optional x/y limits and the function
% that draws the surfaces on a given axes. The camera light, labels and
% title are shared and handled in drawExample.
ex = struct('name', {}, 'legend', {}, 'axisLen', {}, 'equal', {}, 'xyLim', {}, 'draw', {});
ex(1) = struct('name', 'Example 1A: Plane $z = 5$', ...
    'legend', {{'$z = 5$'}}, 'axisLen', [5 5 8], 'equal', false, 'xyLim', [], ...
    'draw', @drawPlaneZ);
ex(2) = struct('name', 'Example 1B: Plane $x = y$ in 3D', ...
    'legend', {{'$x = y$ in 3D'}}, 'axisLen', [5 5 8], 'equal', false, 'xyLim', [], ...
    'draw', @drawPlaneXY);
ex(3) = struct('name', 'Example 2: Intersection of $x^2+z^2=4$ and $y=3$', ...
    'legend', {{'$x^2+z^2 = 4$', '$y = 3$', 'Intersection'}}, 'axisLen', [3 4 3], 'equal', true, 'xyLim', [], ...
    'draw', @drawCylinderPlane);
ex(4) = struct('name', 'Example 3: Solid Bounded by Two Cylinders', ...
    'legend', {{'$x^2+y^2 = 4$', '$x^2+y^2 = 1$', 'Caps'}}, 'axisLen', [3 3 3], 'equal', true, 'xyLim', [], ...
    'draw', @drawTwoCylinders);
ex(5) = struct('name', 'Example 4: Solid Bounded by Spheres and a Plane', ...
    'legend', {{'$x^2+y^2+z^2 = 1$', '$x^2+y^2+z^2 = 4$', '$z = 0$'}}, 'axisLen', [3 3 1], 'equal', true, 'xyLim', [-3 3], ...
    'draw', @drawSpheres);

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure(ex(exampleIdx).name, 1);
view(app.ax, 100, 40)

%% Optional math functions for plot computations
% Shared drawing routine: clear, draw the example's surfaces, then the
% labels, axes, legend and light that every example uses
    function drawExample(idx)
        cla(app.ax)
        view(app.ax, 100, 40)

        E = ex(idx);
        E.draw(app.ax)
        plot_xyz_axis(app.ax, E.axisLen(1), E.axisLen(2), E.axisLen(3))
        if E.equal
            axis(app.ax, 'equal')
        end
        if ~isempty(E.xyLim)
            xlim(app.ax, E.xyLim); ylim(app.ax, E.xyLim)
        end
        legend(app.ax, E.legend{:})

        Pretty_Plot(app.ax)
        % cla removes the old light, so add one headlight per redraw
        camlight(app.ax, 'headlight'); lighting(app.ax, 'gouraud')
        title(app.ax, E.name)
        app.fig.Name = E.name;
    end

% Plane z = 5
    function drawPlaneZ(ax)
        [x, y] = meshgrid(linspace(-5, 5, nGrid));
        surf(ax, x, y, 0*x + 5, ...
            'EdgeColor', 'k', 'EdgeAlpha', 0.3, 'FaceColor', 'b', 'FaceAlpha', 0.5);
    end

% Plane y = x
    function drawPlaneXY(ax)
        [x, z] = meshgrid(linspace(-2, 5, nGrid));
        surf(ax, x, x, z, ...
            'EdgeColor', 'k', 'EdgeAlpha', 0.3, 'FaceColor', 'b', 'FaceAlpha', 0.5);
    end

% Cylinder x^2+z^2=4 and plane y=3, and their intersection circle
    function drawCylinderPlane(ax)
        [theta, Y] = meshgrid(linspace(0, 2*pi, nCirc), linspace(-1, 4, 2));
        surf(ax, 2*sin(theta), Y, 2*cos(theta), ...
            'FaceAlpha', 0.3, 'EdgeAlpha', 0.3, ...
            'FaceColor', 'b', 'EdgeColor', 'b');
        [x, z] = meshgrid(linspace(-3, 3, nGrid));
        surf(ax, x, 3*ones(size(x)), z, ...
            'EdgeColor', 'k', 'FaceColor', 'g', ...
            'EdgeAlpha', 0, 'FaceAlpha', 0.5);
        th = linspace(0, 2*pi, nCirc);
        plot3(ax, 2*cos(th), 3*ones(size(th)), 2*sin(th), ...
            '.-k', 'LineWidth', 4)
    end

% Solid between two cylinders with annular caps
    function drawTwoCylinders(ax)
        [theta, Z_cyl] = meshgrid(linspace(0, 2*pi, nCirc), linspace(-2, 2, 2));
        surf(ax, 2*cos(theta), 2*sin(theta), Z_cyl, ...
            'FaceColor', 'b', 'FaceAlpha', 0.5, 'EdgeAlpha', 0.5);
        surf(ax, cos(theta), sin(theta), Z_cyl, ...
            'FaceColor', 'r', 'FaceAlpha', 0.5, 'EdgeAlpha', 0.5);
        [r, th_cap] = meshgrid(linspace(1, 2, 50), linspace(0, 2*pi, nCirc));
        Xc = r .* cos(th_cap);
        Yc = r .* sin(th_cap);
        for zc = [2 -2]
            surf(ax, Xc, Yc, zc*ones(size(Xc)), ...
                'FaceColor', 'k', 'FaceAlpha', 0.5, 'EdgeAlpha', 0.5);
        end
    end

% Solid bounded by the lower halves of two spheres and the plane z = 0
    function drawSpheres(ax)
        [xs, ys, zs] = sphere(nSphere);
        lower = (zs <= 0);
        colors = {'b', 'r'};
        for k = 1:2    % radius 1 and radius 2
            xk = k*xs; yk = k*ys; zk = k*zs;
            xk(~lower) = NaN; yk(~lower) = NaN; zk(~lower) = NaN;
            surf(ax, xk, yk, zk, ...
                'EdgeColor', 'k', 'FaceColor', colors{k}, ...
                'FaceAlpha', 0.5, 'EdgeAlpha', 0.2);
        end
        [r, th] = meshgrid(linspace(1, 2, 20), linspace(0, 2*pi, nCirc));
        surf(ax, r.*cos(th), r.*sin(th), zeros(size(r)), ...
            'EdgeColor', 'k', 'FaceColor', 'k', ...
            'FaceAlpha', 0.5, 'EdgeAlpha', 0.5);
    end

%% Make the initial plots
drawExample(exampleIdx)

%% Build UI
NumControls = 2;

app.addPrevNext(1, NumControls, numel(ex), @drawExample);
app.galleryIdx = exampleIdx;
end