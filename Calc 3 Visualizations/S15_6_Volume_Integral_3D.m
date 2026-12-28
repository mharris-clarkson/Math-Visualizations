function S15_6_Volume_Integral_3D()
%% 3D Volume Integral with Voxels
% Approximates the triple integral of f over a 3D region E by a Riemann
% sum: f is sampled at the center of every N x N x N voxel whose center
% lies inside E and multiplied by the voxel volume. The title compares
%   - the Riemann sum with the (high-resolution) value of the integral, and
%   - the total volume of the voxels with the volume of E.
%
% When the slider reaches its maximum the plot jumps to the limit
% N -> infinity: the voxels are replaced by the region E itself and the
% Riemann sum by the value of the integral. Both are computed numerically
% for whatever `region` is, from a fine grid, so the region can be changed
% freely (it only has to lie inside the bounding box).
% Buttons at the bottom turn to the 3D view or to the xy, yz or xz plane.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
f        = @(x,y,z) exp(-x.^2 - y.^2 - z.^2);          % Gaussian 3D
semiAxes = [1, 2, 1.5];                                 % ellipsoid semi-axes (x, y, z)
region   = @(x,y,z) (x/semiAxes(1)).^2 + (y/semiAxes(2)).^2 + (z/semiAxes(3)).^2 <= 1;

xlims = semiAxes(1)*[-1 1];   % bounding box of the region
ylims = semiAxes(2)*[-1 1];
zlims = semiAxes(3)*[-1 1];

N0       = 1;     % initial voxels per dimension
Nmax     = 100;   % slider maximum. Reaching it shows the limit N -> infinity
NdotsMax = 15;    % the voxel center dots are only drawn up to this N
NrefGrid = 300;   % fine grid (per dimension) for the reference values
NisoGrid = 70;    % grid (per dimension) used to draw the region itself
cacheMax = 25;    % number of voxel meshes kept for fast revisits

voxelColor = [0.7 0.7 0.7];
viewAngle  = [45, 30];   % [azimuth, elevation] of the 3D view

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('3D Volume Integral', 1);
ax = app.ax(1);

axis(ax, 'equal')
view(ax, viewAngle(1), viewAngle(2))
xlim(ax, xlims); ylim(ax, ylims); zlim(ax, zlims)
xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')

%% Reference values over the region E (fine midpoint grid, one x-slice at a time)
boxSize = [diff(xlims) diff(ylims) diff(zlims)];
[exactVolume, exactIntegral] = referenceValues(f, region, xlims, ylims, zlims, NrefGrid);

%% Static graphics
% The region E itself: isosurface of its (smoothed) indicator on a grid that
% reaches one cell past the bounding box so the surface closes
dIso = boxSize/(NisoGrid - 1);
[Xg, Yg, Zg] = meshgrid(linspace(xlims(1) - 2*dIso(1), xlims(2) + 2*dIso(1), NisoGrid + 4), ...
                        linspace(ylims(1) - 2*dIso(2), ylims(2) + 2*dIso(2), NisoGrid + 4), ...
                        linspace(zlims(1) - 2*dIso(3), zlims(2) + 2*dIso(3), NisoGrid + 4));
Vg = smooth3(double(region(Xg, Yg, Zg)), 'gaussian', 3, 0.7);
hRegion = patch(ax, isosurface(Xg, Yg, Zg, Vg, 0.5), 'FaceColor', 'cyan', ...
    'FaceAlpha', 0.5, 'EdgeColor', 'none');
isonormals(Xg, Yg, Zg, Vg, hRegion)
camlight(ax)
lighting(ax, 'gouraud')

% Voxel faces and centre dots
voxPatch = patch(ax, 'Faces', zeros(0,4), 'Vertices', zeros(0,3), ...
    'FaceColor', voxelColor, 'EdgeColor', 'k', 'FaceAlpha', 0.8);
voxDots  = plot3(ax, NaN, NaN, NaN, 'ko', 'MarkerFaceColor', 'k', ...
    'MarkerSize', 6, 'LineStyle', 'none');

% Corner offsets of one voxel face, in units of the voxel size
quad = [-1 -1; 1 -1; 1 1; -1 1]/2;

%% Build UI
NumControls = 1;
sN = app.addControl('slider', 'Voxels per dimension $N = $', 1, NumControls, @updatePlot, ...
    'Default', N0, 'Min', 1, 'Max', Nmax, 'Number_format', '%d', ...
    'colOrRow', 'row', 'Step', 1, ...
    'LimitLabel', 'Voxels per dimension $N \to \infty$');

setappdata(app.fig, 'ViewButtonsMinY', 0.09)          % above the N slider
View_Buttons(app, ax, viewAngle);

lastN    = NaN;
isBusy   = false;
cache    = containers.Map('KeyType', 'double', 'ValueType', 'any');   % N -> voxel mesh
cacheKeys = [];
redraw(N0)

%% Callback
% Moves made while a redraw runs are skipped; the redraw then jumps to the
% newest slider value, so dragging stays responsive at large N
function updatePlot(~, ~)
    if isBusy, return, end
    isBusy = true;
    try
        N = max(1, round(sN.Value));
        while N ~= lastN && isvalid(app.fig)
            redraw(N)
            drawnow
            N = max(1, round(sN.Value));
        end
    catch err
        isBusy = false;
        rethrow(err)
    end
    isBusy = false;
end

%% Main Draw update function.
function redraw(N)
    if N == lastN, return, end
    lastN = N;
    if N >= Nmax
        showLimit()
        return
    end

    set(hRegion, 'FaceColor', 'cyan', 'FaceAlpha', 0.5)
    set(voxPatch, 'Visible', 'on')

    m = getVoxels(N);
    set(voxPatch, 'Faces', m.F, 'Vertices', m.V)
    if N <= NdotsMax
        set(voxDots, 'XData', m.C(:,1), 'YData', m.C(:,2), 'ZData', m.C(:,3))
    else
        set(voxDots, 'XData', NaN, 'YData', NaN, 'ZData', NaN)
    end

    title(ax, splitlines(sprintf(['Riemann sum of $f$ over the voxels = %.6f   $|$   Integral of $f$ $\\approx$ %.4f\n' ...
        'Voxels inside region = %d of %d   $|$   Volume of voxels = %.4f   $|$   Volume of region $\\approx$ %.4f'], ...
        m.riemann, exactIntegral, m.n, N^3, m.voxelVolume, exactVolume)))
    app.fig.Name = sprintf('3D Volume Integral: Riemann sum = %.6f, N = %d', m.riemann, N);
    drawnow limitrate
end

% Voxel mesh for N voxels per dimension (cached: revisiting an N is free)
function m = getVoxels(N)
    if isKey(cache, N)
        m = cache(N);
        return
    end
    dxyz = boxSize/N;
    [X, Y, Z] = ndgrid(centers(xlims, N), centers(ylims, N), centers(zlims, N));
    inside = region(X, Y, Z);
    C = [X(inside), Y(inside), Z(inside)];
    fC = f(C(:,1), C(:,2), C(:,3));
    m.C = C;
    m.n = size(C, 1);
    m.riemann     = sum(fC) * prod(dxyz);   % Riemann sum of f
    m.voxelVolume = m.n * prod(dxyz);       % total volume of the voxels

    % Only the voxel faces that touch the outside are drawn
    P = false(N+2, N+2, N+2);                  % inside mask with an outside border
    P(2:end-1, 2:end-1, 2:end-1) = inside;
    V = zeros(0, 3);
    for a = 1:3                                % axis the face is perpendicular to
        others = setdiff(1:3, a);              % the two axes spanning the face
        for sgn = [-1 1]                       % face on the -a side or the +a side
            shift = [0 0 0];
            shift(a) = sgn;
            neighbor = P((2:N+1)+shift(1), (2:N+1)+shift(2), (2:N+1)+shift(3));
            exposed  = inside & ~neighbor;
            Cf = [X(exposed), Y(exposed), Z(exposed)];
            nf = size(Cf, 1);

            off = zeros(4, 3);
            off(:, a)      = sgn/2;
            off(:, others) = quad;

            Vf = reshape(Cf, nf, 1, 3) + reshape(off.*dxyz, 1, 4, 3);
            V  = [V; reshape(permute(Vf, [2 1 3]), 4*nf, 3)]; %#ok<AGROW>
        end
    end
    m.V  = V;
    m.F  = reshape(1:size(V, 1), 4, []).';

    % Keep only the most recent cacheMax meshes
    cache(N) = m;
    cacheKeys(end+1) = N; %#ok<AGROW>
    if numel(cacheKeys) > cacheMax
        remove(cache, cacheKeys(1));
        cacheKeys(1) = [];
    end
end

%% The limit N -> infinity: the voxels become the region itself
function showLimit()
    set(voxPatch, 'Visible', 'off')
    set(voxDots, 'XData', NaN, 'YData', NaN, 'ZData', NaN)

    set(hRegion, 'FaceColor', voxelColor, 'FaceAlpha', 1)

    title(ax, splitlines(sprintf(['$N \\rightarrow \\infty$:   Riemann sum $\\rightarrow$ Integral of $f$ $\\approx$ %.4f\n' ...
        'Volume of voxels $\\rightarrow$ Volume of region $\\approx$ %.4f'], ...
        exactIntegral, exactVolume)))
    app.fig.Name = sprintf('3D Volume Integral: limit N -> infinity, integral = %.4f', exactIntegral);
    drawnow limitrate
end

end

%% Stateless helper
function c = centers(lims, N)
% Midpoints of N equal cells spanning lims
d = diff(lims)/N;
c = linspace(lims(1) + d/2, lims(2) - d/2, N);
end

function [vol, integ] = referenceValues(f, region, xlims, ylims, zlims, N)
% Volume of the region and integral of f over it from an N^3 midpoint grid,
% one x-slice at a time (N^3 points never sit in memory together).
xs = centers(xlims, N);
[Y, Z] = meshgrid(centers(ylims, N), centers(zlims, N));
dV    = diff(xlims)*diff(ylims)*diff(zlims)/N^3;
vol   = 0;  integ = 0;
for i = 1:N
    X  = xs(i)*ones(size(Y));
    in = region(X, Y, Z);
    fv = f(X(in), Y(in), Z(in));
    vol   = vol   + nnz(in);
    integ = integ + sum(fv);
end
vol   = vol*dV;
integ = integ*dV;
end
