function S14_1_Surface_Plots()
%% Displays five surf examples from Section 14.1, selectable via
%  Next/Previous buttons. Shows 3D surface plots of scalar functions
%  f(x,y) using surf with semi-transparent colour shading and a colorbar.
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
N          = 120; % grid points per direction
faceAlpha  = 0.8;
% Each example: name, function, x range, y range, centered colour (true =
% values of both signs), and an optional z range ([] = fit the surface).
k = 1;   % Coulomb constant 1/(4 pi eps0) in the units of Example 4
T = @(x,y) (sinh(pi*y) / sinh(pi)) .* sin(pi*x);   % heat equation solution
ex(1) = struct('name', 'Example 1: $f(x,y) = \sin(xy)$', ...
    'f', @(x,y) sin(x.*y), 'xr', [-pi pi], 'yr', [-pi pi], 'centered', true, 'zr', []);
ex(2) = struct('name', 'Example 2: $f(x,y) = e^{-x^2y^2}$', ...
    'f', @(x,y) exp(-x.^2.*y.^2), 'xr', [-4 4], 'yr', [-4 4], 'centered', false, 'zr', []);
ex(3) = struct('name', 'Example 3: $T(x,y)$ Heat Equation Solution', ...
    'f', T, 'xr', [0 1], 'yr', [0 1], 'centered', false, 'zr', []);
ex(4) = struct('name', 'Example 4: $\phi(x,y)$ Electric Potential', ...
    'f', @(x,y) k./sqrt(x.^2 + y.^2), 'xr', [-3 3], 'yr', [-3 3], 'centered', false, 'zr', [0 5]);
ex(5) = struct('name', 'Example 5: $l(x,y)$ Matlab Peaks function', ...
    'f', @(x,y) peaks(x,y), 'xr', [-3 3], 'yr', [-3 3], 'centered', true, 'zr', []);
%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')
%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure(ex(exampleIdx).name, 1);
firstDraw = true;   % only the first draw sets the camera
%% Optional math functions for plot computations
    function drawExample(idx)
        cla(app.ax)
        E = ex(idx);
        % Even N keeps a grid line off the origin, where Example 4 is singular
        [x, y] = meshgrid(linspace(E.xr(1), E.xr(2), N), linspace(E.yr(1), E.yr(2), N));
        Z = E.f(x, y);
        surf(app.ax, x, y, Z, 'FaceAlpha', faceAlpha, 'EdgeAlpha', 0.15);
        Pretty_Plot(app.ax)
        if ~isempty(E.zr)
            zlim(app.ax, E.zr)
            Zc = min(max(Z, E.zr(1)), E.zr(2));   % colour range matches what is visible
        else
            Zc = Z;
        end
        if E.centered
            Pretty_Color_Centered(app.ax, Zc);
        else
            Pretty_Color_Positive(app.ax, Zc);
        end
        if firstDraw
            view(app.ax, 45, 45)
            firstDraw = false;
        end
        title(app.ax, E.name)
        app.fig.Name = E.name;
    end
%% Make the initial plots
drawExample(exampleIdx)
%% Build UI
NumControls = 2;
app.addPrevNext(1, NumControls, numel(ex), @drawExample, 'colOrRow', 'row');
app.galleryIdx = exampleIdx;
end
