function S15_3_Double_Integral_polar()
%% Double Integral over a Curvy Region -- Cartesian vs Polar Riemann Cells
% Approximates the double integral of a bump function over a circular
% leaf-shaped region, keeping only the cells whose center lies inside the
% region. A toggle button switches the cells between axis-aligned (x,y)
% prisms and solid polar wedges (centered at (xc,yc)); the region, f and the
% exact value are shared. Other buttons hide/show the center dots and show
% the surface f only over the region. Built on DoubleIntegralCurvyEngine.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

%% User parameters for math objects
xc = -1; yc = 0; R = 1;   % disk center (also the polar center) and radius

r2 = @(x,y) x.^2 + y.^2;
f  = @(x,y) 2*exp(1)*exp(1 ./ (r2(x,y)-1 + (r2(x,y)>=1)));
f  = @(x,y) (r2(x,y)<1) .* f(x,y);

N0 = 1; Nmax = 25;   % Cartesian: subdivisions per side; polar: radial bins (angular = 4x)
nFace = 8;           % most points per polar wedge arc

%% Load libraries (before the first helper, Region_Boundary_From_Curve, is used)
run('setup.m')

%% Region boundary: circle of radius R centered at (xc,yc), passing through the origin
t = linspace(0, 2*pi, 400);
[Xb, Yb, xlims, ylims] = Region_Boundary_From_Curve(R*cos(t) + xc, R*sin(t) + yc, ...
    'ForceClose', true, 'Pad', 0.25);

Rmax      = max(hypot(Xb-xc, Yb-yc));
thetaLims = [0, 2*pi];

% Polar cell centres inside the region, cached per N_r
insideCache = cell(1, Nmax);

% Exact integral over the disk, in polar coordinates about its centre
exactDisk = integral2(@(r,th) f(xc + r.*cos(th), yc + r.*sin(th)).*r, 0, R, 0, 2*pi, ...
    'AbsTol', 1e-12, 'RelTol', 1e-10);

%% Run the shared engine
DoubleIntegralCurvyEngine('Riemann Approximation over Curvy Region', ...
    f, Xb, Yb, xlims, ylims, [150, 75], N0, Nmax, '$N = $', @buildCells, ...
    'ModeButton', ["Cartesian cells", "Polar cells"], ...
    'DotsButton', true, 'MaskButton', true, 'Exact', exactDisk)

%% Cell builder: picks the cell family from the toggle
function [layers, X, Y, Z, titleStr] = buildCells(N, exactIntegral, usePolar)
    if usePolar
        [layers, X, Y, Z, titleStr] = buildPolarCells(N, exactIntegral);
    else
        [layers, X, Y, Z, titleStr] = buildCartesianCells(N, exactIntegral);
    end
end

%% Cartesian: axis-aligned prisms whose centres are inside the region
function [layers, X, Y, Z, titleStr] = buildCartesianCells(Nside, exactIntegral)
    dx = (xlims(2)-xlims(1))/Nside;
    dy = (ylims(2)-ylims(1))/Nside;
    [x, y] = meshgrid(linspace(xlims(1)+dx/2, xlims(2)-dx/2, Nside), ...
                       linspace(ylims(1)+dy/2, ylims(2)-dy/2, Nside));
    inside = inpolygon(x, y, Xb, Yb);
    X = x(inside); Y = y(inside); Z = f(X, Y);

    [V, bottomFaces, topFaces, sideFaces] = buildPrismMesh(X, Y, Z, dx, dy);
    layers = struct('Faces', {bottomFaces, sideFaces, topFaces}, ...
                     'Vertices', {V, V, V}, ...
                     'FaceAlpha', {0.25, 0.6, 0.9});

    titleStr = splitlines(sprintf(['Cartesian Riemann Approximation\n' ...
        'Number cubes = %d   Cubes inside region = %d\n' ...
        'Riemann Approx = %.6f   $|$   Exact = %.6f'], ...
        Nside^2, numel(X), sum(Z)*dx*dy, exactIntegral));
end

%% Polar: solid wedges whose centres are inside the region
function [layers, X, Y, Z, titleStr] = buildPolarCells(Nr, exactIntegral)
    Ntheta = 4*Nr;
    dr  = Rmax/Nr;
    dth = diff(thetaLims)/Ntheta;

    r  = ((1:Nr)-0.5)*dr;
    th = thetaLims(1) + ((1:Ntheta)-0.5)*dth;
    [RR, TT] = meshgrid(r, th);        % Ntheta x Nr: rows=theta, cols=radius
    Xs = xc + RR.*cos(TT);
    Ys = yc + RR.*sin(TT);
    Zs = f(Xs, Ys);

    if isempty(insideCache{Nr})
        insideCache{Nr} = find(inpolygon(Xs(:), Ys(:), Xb, Yb));
    end
    linIdx      = insideCache{Nr};
    [jIdx, iIdx] = ind2sub(size(RR), linIdx);   % jIdx=theta bin, iIdx=radial bin
    n = numel(linIdx);

    X = Xs(linIdx); Y = Ys(linIdx); Z = Zs(linIdx);
    integral_approx = sum(Z.*RR(linIdx))*dr*dth;

    % Top face: inner arc at rIn, then outer arc at rOut reversed
    % (not named r2: that would overwrite the parent's r2 handle)
    rIn  = (iIdx-1)*dr;
    rOut = iIdx*dr;
    th1 = thetaLims(1) + (jIdx-1)*dth;
    % About one point per 6 degrees of arc, between 2 and nFace
    nArc  = min(nFace, max(2, ceil(rad2deg(dth)/6) + 1));
    thLoc = th1 + dth*linspace(0, 1, nArc);    % n x nArc

    Xin  = xc + rIn.*cos(thLoc);   Yin  = yc + rIn.*sin(thLoc);
    Xout = xc + rOut.*cos(thLoc);  Yout = yc + rOut.*sin(thLoc);
    Xp = [Xin, fliplr(Xout)];                  % n x 2*nArc
    Yp = [Yin, fliplr(Yout)];
    Zp = repmat(Z, 1, 2*nArc);

    % Same outline at the top (height Z) and bottom (z = 0), joined by walls
    m = 2*nArc;                                % outline points per wedge
    M = m*n;                                   % top vertices in total
    Vtop = [reshape(Xp.', [], 1), reshape(Yp.', [], 1), reshape(Zp.', [], 1)];
    V    = [Vtop; Vtop(:,1:2), zeros(M, 1)];   % rows M+1..2M: bottom copy
    topFaces    = reshape(1:M, m, n).';
    bottomFaces = topFaces + M;
    % Side wall between outline points j and j+1 (wrapping to 1) of each wedge
    a = (0:n-1).'*m + (1:m);                   % n x m
    b = (0:n-1).'*m + [2:m, 1];
    sideFaces = [a(:), b(:), b(:) + M, a(:) + M];
    layers = struct('Faces',     {bottomFaces, sideFaces, topFaces}, ...
                    'Vertices',  {V, V, V}, ...
                    'FaceAlpha', {0.25, 0.6, 0.85});

    titleStr = splitlines(sprintf(['Polar Riemann Approximation\n' ...
        'Radial bins = %d   Wedges inside = %d\nApprox = %.6f   $|$   Exact = %.6f'], ...
        Nr, n, integral_approx, exactIntegral));
end

end
