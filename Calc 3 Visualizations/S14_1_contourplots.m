function S14_1_contourplots()
%% Displays some contour plot examples from Section 14.1, selectable via
%  Next/Previous buttons. Each example shows a different function and its
%  labeled level curves.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
exampleIdx = 1;
N = 200;   % grid points per direction

% Each example: title, function, x range, y range, contour levels (a
% number or a vector of levels) and whether the axes are drawn equal.
% Example 2 lives on the unit disk, so its grid is a polar one (r < 1 keeps
% the function finite) and is converted to x and y below.
T = @(x,y) (sinh(pi*y) / sinh(pi)) .* sin(pi*x);   % heat equation solution
ex(1) = struct('title', '$f(x,y) = -3y/(x^2+y^2+1)$', ...
    'f', @(x,y) -3*y ./ (x.^2 + y.^2 + 1), 'xr', [-5 5], 'yr', [-5 5], ...
    'levels', 11, 'equal', false, 'polar', false);
ex(2) = struct('title', '$h(x,y) = e^{-1/(1-\sqrt{x^2+y^2})}$', ...
    'f', @(x,y) exp(-1 ./ (1 - sqrt(x.^2 + y.^2))), 'xr', [0 0.98], 'yr', [0 2*pi], ...
    'levels', 8, 'equal', true, 'polar', true);
ex(3) = struct('title', '$T(x,y) = \frac{\sinh(\pi y)}{\sinh(\pi)}\sin(\pi x)$', ...
    'f', T, 'xr', [0 1], 'yr', [0 1], 'levels', 20, 'equal', false, 'polar', false);
ex(4) = struct('title', '$\ell(x,y) = \mathrm{peaks}(x,y)$', ...
    'f', @(x,y) peaks(x,y), 'xr', [-3 3], 'yr', [-3 3], 'levels', -10:1:10, ...
    'equal', false, 'polar', false);

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Contour Plots', 1);
view(app.ax, 0, 90)

%% Optional math functions for plot computations
    function drawExample(idx)
        cla(app.ax)
        axis(app.ax, 'normal')   % cla keeps axis equal from example 2
        E = ex(idx);
        [u, v] = meshgrid(linspace(E.xr(1), E.xr(2), N), linspace(E.yr(1), E.yr(2), N));
        if E.polar            % u = r, v = theta
            x = u .* cos(v);
            y = u .* sin(v);
        else
            x = u;
            y = v;
        end
        Z = E.f(x, y);
        [C, h] = contour(app.ax, x, y, Z, E.levels, 'k');
        clabel(C, h, 'FontSize', 14, 'Color', 'r')
        Pretty_Plot(app.ax)
        if E.equal
            axis(app.ax, 'equal')
        end
        title(app.ax, E.title)
    end

%% Make the initial plots
drawExample(exampleIdx)

%% Build UI
NumControls = 2;

app.addPrevNext(1, NumControls, numel(ex), @drawExample, 'colOrRow', 'row');
app.galleryIdx = exampleIdx;

end
