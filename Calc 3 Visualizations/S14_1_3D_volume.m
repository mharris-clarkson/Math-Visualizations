function S14_1_3D_volume()
%% Visualizes nested isosurfaces of a 3D scalar field made of inverse-distance
%  potentials f = sum_i 1/|r - c_i|^2 centered at the rows of 'centers'
%  (by default (1,0,0), (0,1,0) and (0,0,1)). Semi-transparent shells
%  reveal the volumetric structure; a slider highlights one shell.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
centers   = [1 0 0; 0 1 0; 0 0 1];   % one potential per row [cx cy cz]
maxRadius = 5;
fValues   = (1:maxRadius).^2;        % isosurface level values (f = k^2 each)
h         = 0.2;                     % grid spacing (smaller = smoother, slower)
alphaAll  = 0.2;                     % shell opacity with all shells shown
alphaSel  = 0.6;                     % opacity of the highlighted shell
alphaDim  = 0.05;                    % opacity of the other shells

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build the field and its title from the list of centers
nC = size(centers, 1);
terms = strings(1, nC);
for i = 1:nC
    sq = strings(1, 3);
    for d = 1:3
        v = ["x" "y" "z"];
        c = centers(i, d);
        if c == 0
            sq(d) = v(d) + "^2";
        elseif c > 0
            sq(d) = sprintf('(%s-%g)^2', v(d), c);
        else
            sq(d) = sprintf('(%s+%g)^2', v(d), -c);
        end
    end
    terms(i) = "\frac{1}{" + strjoin(sq, '+') + "}";
end
titleStr = char("Plot of $f = " + strjoin(terms, '+') + "$");

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Isosurfaces of a 3D Scalar Field', 1);

%% Precompute math for updates
% Grid shifted by half a step so no node lands on (and divides by zero at)
% a center
g = (-maxRadius + h/2):h:(maxRadius - h/2);
[X, Y, Z] = meshgrid(g, g, g);
F = zeros(size(X));
for i = 1:nC
    F = F + 1./((X-centers(i,1)).^2 + (Y-centers(i,2)).^2 + (Z-centers(i,3)).^2);
end

%% Make the initial plots
nF     = numel(fValues);
colors = Pretty_Colormap('thermal', nF + 1);
colors = colors(1:nF, :);                 % skip the palest end
shells = gobjects(1, nF);
for k = 1:nF
    shells(k) = patch(app.ax, isosurface(X, Y, Z, F, fValues(k)), ...
        'FaceColor', colors(k,:), 'EdgeColor', 'none', 'FaceAlpha', alphaAll, ...
        'DisplayName', sprintf('$f = %g$', fValues(k)));
end
legend(app.ax, shells, 'Interpreter', 'latex', 'Location', 'northeastoutside')

camlight(app.ax, 'headlight'); lighting(app.ax, 'gouraud')
Pretty_Plot(app.ax)
axis(app.ax, [-maxRadius maxRadius -maxRadius maxRadius -maxRadius maxRadius])
axis(app.ax, 'equal')
view(app.ax, 3)
title(app.ax, titleStr)

%% Build UI
NumControls = 1;

% Slider at its lowest end shows every shell
app.addControl('slider', 'Shell $k = $', 1, NumControls, @highlight, ...
    'colOrRow', 'row', 'Default', 0, 'Min', 0, 'Max', nF, 'Number_format', '%d', ...
    'Step', 1, 'LimitAt', "min", 'LimitLabel', '$\mathrm{all\ shells}$', 'LimitValue', 0);

%% Functions for UI elements
    function highlight(src, ~)
        sel = app.getValue(src);          % 0 = all shells
        if sel == 0
            set(shells, 'FaceAlpha', alphaAll)
        else
            set(shells, 'FaceAlpha', alphaDim)
            shells(sel).FaceAlpha = alphaSel;
        end
    end
end
