function S12_6_3D_surface_contours()
%% Visualizes the level surfaces (isosurfaces) of f(x,y,z) = x^2+y^2+z^2
%  as the level value is changed. Illustrates how a 3D function produces
%  a family of nested spherical surfaces.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
maxRadius  = 8;       % maximum sphere radius (sqrt of max level value)
n0         = 1;       % initial level
dx         = 0.32;    % grid spacing for the isosurfaces (smaller is smoother but starts slower)
levels     = 1:maxRadius^2;  % level values on the slider (equally spaced)

% The function whose level surfaces are drawn, and its LaTeX text. Both
% the title and the figure name are built from fTeX.
f    = @(x,y,z) x.^2 + y.^2 + z.^2;
fTeX = 'x^2+y^2+z^2';

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure(['3D Isosurface of $f(x,y,z) = ' fTeX '$'], 1);
axis(app.ax, [-maxRadius maxRadius -maxRadius maxRadius -maxRadius maxRadius])
axis(app.ax, 'equal')
view(app.ax, 3)
camlight(app.ax, 'headlight'); lighting(app.ax, 'gouraud')
title(app.ax, app.fig.Name)

%% Precompute math for updates
g = -maxRadius:dx:maxRadius;
[X, Y, Z] = meshgrid(g, g, g);
F = f(X, Y, Z);
% Every level surface is computed once here, so moving the slider is fast
S = arrayfun(@(level) isosurface(X, Y, Z, F, level), levels);

%% Make the initial plots
isoH = patch(app.ax, S(1));
set(isoH, 'FaceColor', 'red', 'EdgeColor', 'none', 'FaceAlpha', 0.5, 'FaceLighting', 'gouraud');
Pretty_Plot(app.ax)
xlim(app.ax, [-maxRadius, maxRadius])
ylim(app.ax, [-maxRadius, maxRadius])
zlim(app.ax, [-maxRadius, maxRadius])

%% Build UI
NumControls = 1;

nSlider = app.addControl('slider', '$f = $', 1, NumControls, @updatePlot, ...
    'Default', n0, 'Min', levels(1), 'Max', levels(end), 'Step', levels(2) - levels(1));

updatePlot();

%% Main Draw update function.
    function updatePlot(~, ~)
        n = app.getValue(nSlider);
        [~, k] = min(abs(levels - n));
        set(isoH, 'Vertices', S(k).vertices, 'Faces', S(k).faces);
        title(app.ax, sprintf('Isosurface of $f(x,y,z)=%s$,  $f = %g$ (radius $\\sqrt{f} = %.2f$)', fTeX, n, sqrt(n)))
        drawnow limitrate
    end
end
