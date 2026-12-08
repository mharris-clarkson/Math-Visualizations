function S12_6_Various_3D_surfaces()
%% Plots various 3D surfaces alongside their contour plots, introducing
%  the connection between surface geometry and level curves.
%  Cycles through four examples with Previous/Next buttons.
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
exampleIdx = 1; % Starting example (1-4)

% One struct per example: the title, the LaTeX of the surface, a function
% that builds the surface data [X,Y,Z], the contour levels, whether the
% colors are centered at 0, the length of the axis arrows and the view.
% Everything else is shared by drawExample.
ex = struct('name', {}, 'tex', {}, 'grid', {}, 'levels', {}, 'centered', {}, 'axisLen', {}, 'view', {});
ex(1) = struct('name', 'Example 2: Parabolic Sheet $z = x^2$', 'tex', 'z = x^2', ...
    'grid', @gridSheet, 'levels', [], 'centered', false, 'axisLen', [5 5 24], 'view', [-25 15]);
ex(2) = struct('name', 'Example 3: Paraboloid $z = x^2 + 4y^2$', 'tex', 'z = x^2 + 4y^2', ...
    'grid', @gridParaboloid, 'levels', 0:5:45, 'centered', false, 'axisLen', [2 2 25], 'view', [-72 20]);
ex(3) = struct('name', 'Example 4: Saddle $z = x^2 - y^2$', 'tex', 'z = x^2 - y^2', ...
    'grid', @gridSaddle, 'levels', [-100:10:-10, -5, 0, 5, 10:10:100], 'centered', true, 'axisLen', [5 5 24], 'view', [-25 15]);
ex(4) = struct('name', 'Example 5: Hyperboloid $x^2 + y^2 - z^2 = 4$', 'tex', 'x^2 + y^2 - z^2 = 4', ...
    'grid', @gridHyperboloid, 'levels', -10:2:10, 'centered', true, 'axisLen', [5 5 5], 'view', [-25 15]);

nPts = 100;   % grid points per side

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
        [X, Y, Z] = E.grid();
        levels = E.levels;
        if isempty(levels)
            levels = round(linspace(min(Z(:)), max(Z(:)), 12));
        end

        % Surface with its level curves lifted onto it
        surf(ax_left, X, Y, Z)
        shading(ax_left, 'flat')
        contour3(ax_left, X, Y, Z, levels, 'k', 'LineWidth', 1.5)
        if E.centered
            Pretty_Color_Centered(ax_left, Z);
        else
            Pretty_Color_Positive(ax_left, Z);
        end
        plot_xyz_axis(ax_left, E.axisLen(1), E.axisLen(2), E.axisLen(3))
        view(ax_left, E.view)
        Pretty_Plot(ax_left)
        title(ax_left, ['Surface: $' E.tex '$'])

        % Contour plot. Levels of both signs get red (positive), black (zero)
        % and blue (negative); otherwise every level is black.
        if any(levels > 0) && any(levels < 0)
            groups = {levels(levels > 0), 'r'; 0, 'k'; levels(levels < 0), 'b'};
        else
            groups = {levels, 'k'};
        end
        for g = 1:size(groups, 1)
            lv = groups{g,1}(:).';
            if isempty(lv), continue, end
            if isscalar(lv), lv = [lv lv]; end   % one level needs a repeated value
            [C, hc] = contour(ax_right, X, Y, Z, lv, groups{g,2}, 'LineWidth', 1.5);
            clabel(C, hc, 'FontSize', 14, 'Color', groups{g,2})
        end
        Pretty_Plot(ax_right)
        title(ax_right, 'Contour Plot')

        app.fig.Name = E.name;
    end

% Surface data for each example
    function [X, Y, Z] = gridSheet()
        [X, Y] = meshgrid(linspace(-5, 5, nPts));
        Z = X.^2;
    end

    function [X, Y, Z] = gridParaboloid()
        [X, Y] = meshgrid(linspace(-3, 3, nPts));
        Z = X.^2 + 4*Y.^2;
    end

    function [X, Y, Z] = gridSaddle()
        [X, Y] = meshgrid(linspace(-10, 10, nPts));
        Z = X.^2 - Y.^2;
    end

    function [X, Y, Z] = gridHyperboloid()
        [u, v] = meshgrid(linspace(-8, 8, nPts), linspace(0, 2*pi, nPts));
        X = sqrt(u.^2 + 4) .* cos(v);
        Y = sqrt(u.^2 + 4) .* sin(v);
        Z = u;
    end

%% Make the initial plots
drawExample(exampleIdx)

%% Build UI
NumControls = 2;
app.addPrevNext(1, NumControls, numel(ex), @drawExample);
app.galleryIdx = exampleIdx;
end
