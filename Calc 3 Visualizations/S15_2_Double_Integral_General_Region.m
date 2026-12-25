function S15_2_Double_Integral_General_Region()
%% Double Integral over a General (Curvy) Region
% Visualizes a Riemann-sum approximation to the double integral of a bump
% function over a leaf-shaped region bounded by a closed curve through the
% origin, compared against the exact integral over the region. A slider
% controls grid resolution; a button shows the surface f only over
% the region (as in the S15_3 double-integral demos). Shares
% DoubleIntegralCurvyEngine with the S15_3 demos.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

%% User parameters for math objects
r2 = @(x,y) x.^2 + y.^2;
f  = @(x,y) 2*exp(1)*exp(1 ./ (r2(x,y)-1 + (r2(x,y)>=1)));
f  = @(x,y) (r2(x,y)<1) .* f(x,y);

N0   = 1;    % initial number of subdivisions per side
Nmax = 25;   % slider upper bound

%% Load libraries (before the first helper, Region_Boundary_From_Curve, is used)
run('setup.m')

%% Region boundary: leaf-like closed curve passing through the origin
theta = linspace(0, pi, 300);
Xc = (theta - pi/2)/pi/2;
Yc = sin(theta) + 0.3*sin(2*theta);
[Xb, Yb, xlims, ylims] = Region_Boundary_From_Curve(Xc, Yc);

%% Run the shared engine (exact value from Polygon_Integral)
DoubleIntegralCurvyEngine('Double Integral over Curvy Region', ...
    f, Xb, Yb, xlims, ylims, [57, 60], N0, Nmax, '$N = $', @buildCells, ...
    'MaskButton', true)

%% Cell builder: axis-aligned prisms whose centres are inside the region
function [layers, X, Y, Z, titleStr] = buildCells(Nside, exactIntegral)
    dx = (xlims(2)-xlims(1))/Nside;
    dy = (ylims(2)-ylims(1))/Nside;
    [x, y] = meshgrid(linspace(xlims(1)+dx/2, xlims(2)-dx/2, Nside), ...
                       linspace(ylims(1)+dy/2, ylims(2)-dy/2, Nside));
    inside = Inside_Polygon_Grid(x, y, Xb, Yb);
    X = x(inside); Y = y(inside); Z = f(X, Y);

    [V, bottomFaces, topFaces, sideFaces] = buildPrismMesh(X, Y, Z, dx, dy);
    layers = struct('Faces', {bottomFaces, sideFaces, topFaces}, ...
                     'Vertices', {V, V, V}, ...
                     'FaceAlpha', {0.25, 0.6, 0.9});

    titleStr = splitlines(sprintf(['Double Integral Approximation over Curvy Region\n' ...
        'Number cubes = %d   Cubes inside region = %d\n' ...
        'Riemann Approx = %.6f   $|$   Exact = %.6f'], ...
        Nside^2, numel(X), sum(Z)*dx*dy, exactIntegral));
end

end
