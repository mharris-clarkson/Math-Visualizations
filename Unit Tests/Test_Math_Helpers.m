classdef Test_Math_Helpers < matlab.unittest.TestCase
    %% Numeric checks for the functions in Helper/Math Computations
    % Test_All_Visualizations only checks that scripts start and that their
    % controls do not error. This class checks that the helper math is
    % right, by comparing against answers known in closed form. It also
    % covers the helpers factored out of the visualizations (Gauss_Legendre,
    % div_f, curl2_f, Field_Arrow_Grid, Nearest_Control_Point,
    % Nearest_Param_To_Ray, Volume_Render, Stokes_Sides,
    % Region_Boundary_From_Curve). The only figure it opens is an invisible
    % one for a smoke test of the mouse helpers, deleted at the end.
    %
    %% Syntax
    %
    % results = runtests('Test_Math_Helpers');
    % table(results)
    %
    %% Author Info
    %
    % Written by Claude for Dr Matthew Harris, assistant professor at
    % Clarkson University, for MA 231: Calculus 3, following the style of his
    % Math-Visualizations scripts.
    %
    methods (TestClassSetup)
        function addHelpers(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            oldPath = addpath(genpath(fullfile(root, 'Helper')));
            testCase.addTeardown(@() path(oldPath));
        end
    end

    methods (Test)
        %% One-variable derivatives
        function firstDerivative(testCase)
            t = linspace(-2, 2, 11);
            testCase.verifyEqual(Diff_f(@sin, t), cos(t), 'AbsTol', 1e-8);
        end

        function secondDerivative(testCase)
            t = linspace(-2, 2, 11);
            testCase.verifyEqual(Diff2_f(@sin, t), -sin(t), 'AbsTol', 1e-5);
        end

        function forwardDerivative(testCase)
            t = 0.7;
            testCase.verifyEqual(Diff_f_forward(@exp, t), exp(t), 'AbsTol', 1e-6);
        end

        function unitTangentIsUnitPerSample(testCase)
            % Helix sampled at a row of times: 3 x n, one column per sample
            r = @(t) [cos(t); sin(t); 2*t];
            t = linspace(0, 2*pi, 7);
            T = Diff_f_unit(r, t);
            testCase.verifyEqual(vecnorm(T, 2, 1), ones(1, numel(t)), 'AbsTol', 1e-8);
            % Exactly 3 samples given as a column (3 x 3 result, rows = samples)
            rc = @(t) [cos(t), sin(t), 2*t];
            tc = [0; 1; 2];
            Tc = Diff_f_unit(rc, tc);
            testCase.verifyEqual(vecnorm(Tc, 2, 2), ones(3, 1), 'AbsTol', 1e-8);
        end

        function forwardUnitTangentPerSample(testCase)
            r = @(t) [cos(t); sin(t); 2*t];
            t = linspace(0, 2*pi, 7);
            T = Diff_f_forward(r, t, 'unit', true);
            testCase.verifyEqual(vecnorm(T, 2, 1), ones(1, numel(t)), 'AbsTol', 1e-6);
        end

        %% Partial derivatives
        function partialsOfTwoVariables(testCase)
            f = @(x,y) x.^3.*y + sin(y);
            [x, y] = meshgrid(linspace(-1, 1, 5));
            testCase.verifyEqual(Diffx_f(f, x, y),  3*x.^2.*y,        'AbsTol', 1e-7);
            testCase.verifyEqual(Diffy_f(f, x, y),  x.^3 + cos(y),    'AbsTol', 1e-7);
            testCase.verifyEqual(Diffxx_f(f, x, y), 6*x.*y,           'AbsTol', 1e-5);
            testCase.verifyEqual(Diffyy_f(f, x, y), -sin(y),          'AbsTol', 1e-5);
            testCase.verifyEqual(Diffxy_f(f, x, y), 3*x.^2,           'AbsTol', 1e-5);
        end

        function partialsOfThreeVariables(testCase)
            f = @(x,y,z) x.*y.*z.^2;
            x = 0.3; y = -0.4; z = 1.1;
            testCase.verifyEqual(Diffx_f(f, x, y, z),  y*z^2,   'AbsTol', 1e-7);
            testCase.verifyEqual(Diffz_f(f, x, y, z),  2*x*y*z, 'AbsTol', 1e-7);
            testCase.verifyEqual(Diffzz_f(f, x, y, z), 2*x*y,   'AbsTol', 1e-5);
        end

        function gradientBothForms(testCase)
            f = @(x,y) x.^2 + 3*y;
            testCase.verifyEqual(Grad_f(f, [1; 2]), [2; 3], 'AbsTol', 1e-7);
            [X, Y] = meshgrid(-1:1);
            [fx, fy] = Grad_f(f, X, Y);
            testCase.verifyEqual(fx, 2*X, 'AbsTol', 1e-7);
            testCase.verifyEqual(fy, 3*ones(size(Y)), 'AbsTol', 1e-7);
        end

        function curlOfRotation(testCase)
            % F = <-y, x, 0> has curl <0, 0, 2> everywhere
            [cx, cy, cz] = curl_f(@(x,y,z) -y, @(x,y,z) x, @(x,y,z) 0*x, 0.5, -1, 2);
            testCase.verifyEqual([cx cy cz], [0 0 2], 'AbsTol', 1e-7);
        end

        %% Arc length, limits, extrema
        function arcLengthOfHelix(testCase)
            % r(t) = <cos t, sin t, t>, 0 <= t <= 2 pi has length 2 pi sqrt(2)
            L = arc_length(@cos, @sin, @(t) t, [0, 2*pi]);
            testCase.verifyEqual(L, 2*pi*sqrt(2), 'AbsTol', 1e-6);
        end

        function limitAlongPath(testCase)
            t  = linspace(-1, 1, 401);           % includes t = 0, which is skipped
            zp = 5 + t.^2;
            testCase.verifyEqual(Limit_Along_Path(zp, t), 5, 'AbsTol', 1e-3);
        end

        function localExtrema(testCase)
            [X, Y] = meshgrid(linspace(-3, 3, 301));
            Z = exp(-(X - 1).^2 - Y.^2);         % one interior max at (1, 0)
            [isMax, isMin] = Local_Extrema_2D(Z);
            testCase.verifyEqual(nnz(isMax), 1);
            testCase.verifyEqual(nnz(isMin), 0);
            testCase.verifyEqual([X(isMax), Y(isMax)], [1, 0], 'AbsTol', 1e-9);
        end

        %% Regions bounded by polygons
        function insidePolygonGridMatchesInpolygon(testCase)
            % Same answer as inpolygon on meshgrids: random star-shaped and
            % self-crossing polygons, and grids through vertices and edges
            rng(1);
            for k = 1:60
                nv = randi([3 40]);
                if k <= 30
                    th = sort(rand(1, nv))*2*pi;  r = 0.3 + rand(1, nv);
                    xv = r.*cos(th);  yv = r.*sin(th);
                else
                    xv = round(2*randn(1, nv))/2;  yv = round(2*randn(1, nv))/2;
                end
                [X, Y] = meshgrid(-3:0.25:3, -3:0.5:3);
                testCase.verifyEqual(Inside_Polygon_Grid(X, Y, xv, yv), inpolygon(X, Y, xv, yv), ...
                    sprintf('polygon %d', k));
            end
        end

        function insidePolygonGridOtherInputs(testCase)
            % Points that are not a meshgrid fall back to inpolygon
            xv = [0 1 1 0];  yv = [0 0 1 1];
            x = [0.5 2 1 -0.1];  y = [0.5 0.5 0.5 0.2];
            testCase.verifyEqual(Inside_Polygon_Grid(x, y, xv, yv), inpolygon(x, y, xv, yv));
        end

        function polygonIntegralKnownValues(testCase)
            % Unit square: area 1, integral of x*y is 1/4
            sq = {[0 1 1 0], [0 0 1 1]};
            testCase.verifyEqual(Polygon_Integral(@(x,y) 1 + 0*x, sq{:}), 1, 'AbsTol', 1e-10);
            testCase.verifyEqual(Polygon_Integral(@(x,y) x.*y, sq{:}), 1/4, 'AbsTol', 1e-10);
            % Non-convex L shape (area 3); integral of x is 2.5 (closed polygon given)
            Lx = [0 2 2 1 1 0 0];  Ly = [0 0 1 1 2 2 0];
            testCase.verifyEqual(Polygon_Integral(@(x,y) 1 + 0*x, Lx, Ly), 3, 'AbsTol', 1e-10);
            testCase.verifyEqual(Polygon_Integral(@(x,y) x, Lx, Ly), 2.5, 'AbsTol', 1e-10);
        end

        function polygonIntegralMatchesGreen(testCase)
            % Polygon approximating a circle: area against polyarea, and the
            % integral of x^2 against Green's theorem (1/3) oint x^3 dy,
            % which is exact for straight edges
            th = linspace(0, 2*pi, 400);  xv = cos(th) - 1;  yv = sin(th);
            testCase.verifyEqual(Polygon_Integral(@(x,y) 1 + 0*x, xv, yv), polyarea(xv, yv), 'AbsTol', 1e-9);
            x1 = xv(1:end-1);  x2 = xv(2:end);  dy = diff(yv);
            green = sum(dy/12 .* (x1.^3 + x1.^2.*x2 + x1.*x2.^2 + x2.^3));
            testCase.verifyEqual(Polygon_Integral(@(x,y) x.^2, xv, yv), green, 'AbsTol', 1e-9);
        end

        %% Mesh and labels
        function prismMeshSizes(testCase)
            [V, bottomF, topF, sideF] = buildPrismMesh([0 1], [0 0], [2 3], 1, 1);
            testCase.verifySize(V, [16 3]);
            testCase.verifySize(bottomF, [2 4]);
            testCase.verifySize(topF, [2 4]);
            testCase.verifySize(sideF, [8 4]);
            testCase.verifyEqual(max(V(:,3)), 3);
        end

        function piLabels(testCase)
            testCase.verifyEqual(Pi_Label(0),        '$0$');
            testCase.verifyEqual(Pi_Label(pi/4),     '$\frac{\pi}{4}$');
            testCase.verifyEqual(Pi_Label(-3*pi/2),  '$-\frac{3\pi}{2}$');
            testCase.verifyEqual(Pi_Label(2*pi),     '$2\pi$');
            testCase.verifyEqual(Pi_Label(17*pi/12, 'Style', "inline"), '$17\pi/12$');
        end

        %% ---- Helpers factored out of the visualizations ----
        %% Gauss-Legendre quadrature
        function gaussLegendreExactForPolynomials(testCase)
            % n nodes integrate x^p exactly on [a, b] for p <= 2n - 1
            a = -0.5;  b = 2;
            for n = [1 2 5 10]
                [x, w] = Gauss_Legendre(n, a, b);
                testCase.verifySize(x, [n 1]);
                testCase.verifySize(w, [n 1]);
                for p = 0:2*n-1
                    exact = (b^(p+1) - a^(p+1))/(p+1);
                    testCase.verifyEqual(sum(w .* x.^p), exact, 'RelTol', 1e-12, 'AbsTol', 1e-12, ...
                        sprintf('n = %d, p = %d', n, p));
                end
            end
            % Degree 2n is not exact (here n = 3, x^6 on [-1, 1])
            [x, w] = Gauss_Legendre(3);
            testCase.verifyGreaterThan(abs(sum(w .* x.^6) - 2/7), 1e-3);
        end

        function gaussLegendreSymmetry(testCase)
            [x, w] = Gauss_Legendre(7);
            testCase.verifyEqual(x, -flipud(x), 'AbsTol', 1e-14);
            testCase.verifyEqual(w, flipud(w), 'AbsTol', 1e-14);
            testCase.verifyTrue(issorted(x) && all(w > 0) && all(abs(x) < 1));
            testCase.verifyEqual(sum(w), 2, 'AbsTol', 1e-14);
            % On [a, b] the nodes are symmetric about the middle
            [x2, w2] = Gauss_Legendre(6, 1, 4);
            testCase.verifyEqual(x2 - 2.5, -flipud(x2 - 2.5), 'AbsTol', 1e-13);
            testCase.verifyEqual(sum(w2), 3, 'AbsTol', 1e-13);
        end

        function gaussLegendreSmoothFunction(testCase)
            [x, w] = Gauss_Legendre(20, 0, pi);
            testCase.verifyEqual(sum(w .* sin(x)), 2, 'AbsTol', 1e-13);
        end

        %% Divergence and 2D curl
        function divergenceThreeD(testCase)
            [X, Y, Z] = ndgrid(linspace(-1, 1, 4));
            d = div_f(@(x,y,z) x, @(x,y,z) y, @(x,y,z) z, X, Y, Z);
            testCase.verifyEqual(d, 3*ones(size(X)), 'AbsTol', 1e-7);
            % F = <x^2 - y, y^2 - z, z^2 - x> has div F = 2x + 2y + 2z
            d = div_f(@(x,y,z) x.^2 - y, @(x,y,z) y.^2 - z, @(x,y,z) z.^2 - x, X, Y, Z);
            testCase.verifyEqual(d, 2*X + 2*Y + 2*Z, 'AbsTol', 1e-7);
        end

        function divergenceTwoD(testCase)
            [X, Y] = meshgrid(linspace(-1, 1, 5));
            d = div_f(@(x,y) x.^2.*y, @(x,y) sin(y), X, Y);
            testCase.verifyEqual(d, 2*X.*Y + cos(Y), 'AbsTol', 1e-7);
        end

        function curlTwoD(testCase)
            [X, Y] = meshgrid(linspace(-1, 1, 5));
            testCase.verifyEqual(curl2_f(@(x,y) -y, @(x,y) x, X, Y), 2*ones(size(X)), 'AbsTol', 1e-7);
            % P = x y^2, Q = x^2 y + sin x: Q_x - P_y = 2 x y + cos x - 2 x y = cos x
            c = curl2_f(@(x,y) x.*y.^2, @(x,y) x.^2.*y + sin(x), X, Y);
            testCase.verifyEqual(c, cos(X), 'AbsTol', 1e-7);
            % Agrees with the z-component of curl_f
            [~, ~, cz] = curl_f(@(x,y,z) x.*y.^2, @(x,y,z) x.^2.*y + sin(x), @(x,y,z) 0*x, X, Y, 0*X);
            testCase.verifyEqual(c, cz, 'AbsTol', 1e-9);
        end

        %% Arrow grid on screen
        function fieldArrowGridScaling(testCase)
            % Uneven pixels per unit: rows are spaced so the screen spacing
            % matches the columns, and arrows point the way F does on screen
            P = @(x,y) -y;  Q = @(x,y) x;
            ppuX = 200;  ppuY = 100;
            [X, Y, U, V, k] = Field_Arrow_Grid(P, Q, [-1 1], [-1 1], 5, ppuX, ppuY, 'ArrowFrac', 0.9);
            dxPix = (X(1,2) - X(1,1))*ppuX;
            dyPix = (Y(2,1) - Y(1,1))*ppuY;
            testCase.verifyEqual(dyPix, dxPix, 'AbsTol', 1e-9);
            testCase.verifyTrue(any(abs(Y(:,1)) < 1e-12));            % a row on y = 0
            testCase.verifyTrue(all(Y(:) >= -1 - 1e-12 & Y(:) <= 1 + 1e-12));
            % Longest arrow on screen = ArrowFrac * spacing on screen
            lenPix = hypot(U*ppuX, V*ppuY);
            testCase.verifyEqual(max(lenPix(:)), 0.9*dxPix, 'RelTol', 1e-12);
            % On-screen arrows are k * F (same direction as F)
            testCase.verifyEqual(U*ppuX, k*P(X, Y), 'AbsTol', 1e-9);
            testCase.verifyEqual(V*ppuY, k*Q(X, Y), 'AbsTol', 1e-9);
        end

        function fieldArrowGridMaskAndConstant(testCase)
            [X, Y, U, V] = Field_Arrow_Grid(@(x,y) 1, @(x,y) 0, [-1 1], [-1 1], 9, 100, 100, ...
                'Mask', @(x,y) x.^2 + y.^2 <= 0.5);
            testCase.verifyTrue(iscolumn(X) && all(X.^2 + Y.^2 <= 0.5));
            testCase.verifySize(U, size(X));
            testCase.verifyEqual(V, zeros(size(X)));
            % A zero field does not divide by zero
            [~, ~, U0, V0] = Field_Arrow_Grid(@(x,y) 0*x, @(x,y) 0*x, [-1 1], [-1 1], 3, 50, 50);
            testCase.verifyEqual([U0(:); V0(:)], zeros(2*numel(U0), 1));
        end

        %% Picking points with the mouse
        function nearestControlPoint(testCase)
            px = [0 1 2];  py = [0 0 1];
            testCase.verifyEqual(Nearest_Control_Point(px, py, [0.9 0.1]), 2);
            % Distances in fractions of the plot: x span 10, y span 1
            [idx, d] = Nearest_Control_Point(px, py, [1.2 0], [10 1], 0.05);
            testCase.verifyEqual(idx, 2);
            testCase.verifyEqual(d, 0.02, 'AbsTol', 1e-12);
            testCase.verifyEmpty(Nearest_Control_Point(px, py, [1.5 0.5], [1 1], 0.05));
        end

        function nearestParamOnLine(testCase)
            % Line r(t) = <t, 0, 0>; a vertical ray through x = 0.3 picks t = 0.3
            t = linspace(-1, 1, 201).';
            pts = [t, 0*t, 0*t];
            [tN, k, dist] = Nearest_Param_To_Ray(pts, [0.3 0 5], [0 0 -1], t);
            testCase.verifyEqual(tN, 0.3, 'AbsTol', 1e-12);
            testCase.verifyEqual(t(k), tN);
            testCase.verifyEqual(dist, 0, 'AbsTol', 1e-12);
            % Ray along a slanted direction, offset from the line by 2 in y
            [tN, ~, dist] = Nearest_Param_To_Ray(pts, [-0.5 2 3], [1 0 -1], t);
            testCase.verifyEqual(tN, 1, 'AbsTol', 1e-12);   % nearest point x = 2.5 is past the end
            testCase.verifyGreaterThan(dist, 2 - 1e-12);
            % Index form without t
            testCase.verifyEqual(Nearest_Param_To_Ray(pts, [0.3 0 5], [0 0 -1]), 131);
        end

        function nearestParamOnCircle(testCase)
            % Unit circle in z = 0; a ray from above through (cos a, sin a)
            t = linspace(0, 2*pi, 3601).';
            pts = [cos(t), sin(t), 0*t];
            a = 2.1;
            tN = Nearest_Param_To_Ray(pts, [cos(a) sin(a) 4], [0 0 -1], t);
            testCase.verifyEqual(tN, a, 'AbsTol', pi/3600);
            % Tilted ray through the point at angle a
            d = [0.3 -0.4 -1];
            p0 = [cos(a) sin(a) 0] - 3*d;
            tN = Nearest_Param_To_Ray(pts, p0, d, t);
            testCase.verifyEqual(tN, a, 'AbsTol', pi/3600);
            % N x 2 points with no direction: nearest to the point itself
            tN = Nearest_Param_To_Ray(pts(:,1:2), [cos(a) sin(a)], [0 0], t);
            testCase.verifyEqual(tN, a, 'AbsTol', pi/3600);
        end

        %% Volume picture
        function volumeRenderSizeAndRange(testCase)
            vol = Volume_Render_Field(@(x,y,z) 2*x + 2*y + 2*z, 'N', 24);
            testCase.verifyEqual(vol.N, 24);
            % Scaled over the cube, then 0 outside the ball: inside [-1, 1]
            testCase.verifyTrue(all(abs(vol.CLim) <= 1) && vol.CLim(1) < 0 && vol.CLim(2) > 0);
            [img, alpha, F] = Volume_Render(vol, pi/4, pi/9, 40);
            testCase.verifySize(img, [40 40 3]);
            testCase.verifySize(alpha, [40 40]);
            testCase.verifyTrue(all(img(:) >= -1e-12 & img(:) <= 1 + 1e-12));
            testCase.verifyTrue(all(alpha(:) >= 0 & alpha(:) <= 1 + 1e-12));
            % Corner pixels are outside the disk: plain background
            testCase.verifyEqual(squeeze(img(1,1,:)).', [0.8 0.8 0.8], 'AbsTol', 1e-12);
            % The camera frame is orthonormal and right-handed
            M = [F.u; F.w; F.c];
            testCase.verifyEqual(M*M.', eye(3), 'AbsTol', 1e-12);
            testCase.verifyEqual(cross(F.u, F.w), F.c, 'AbsTol', 1e-12);
            % Some pixels show color
            testCase.verifyGreaterThan(max(alpha(:)), 0.05);
        end

        function volumeRenderTrivialField(testCase)
            % A zero field is fully transparent: the background everywhere
            vol = Volume_Render_Field(@(x,y,z) 0*x, 'N', 10, 'CLim', [-1 1]);
            bg = [0.2 0.3 0.4];
            [img, alpha] = Volume_Render(vol, 0.3, 0.2, 16, 'Background', bg);
            testCase.verifyEqual(alpha, zeros(16));
            testCase.verifyEqual(img, repmat(reshape(bg, 1, 1, 3), 16, 16), 'AbsTol', 1e-14);
            % Rays at given screen points: output takes their shape
            [a, b] = meshgrid(linspace(-0.5, 0.5, 3), linspace(-0.5, 0.5, 4));
            col = Volume_Render(@(x,y,z) x, 0, 0, a, b);
            testCase.verifySize(col, [4 3 3]);
        end

        function volumeRenderColorBySign(testCase)
            % f = x seen from the front (az = 0, el = 0: screen right = +x):
            % right half reddish (high), left half bluish (low)
            vol = Volume_Render_Field(@(x,y,z) x, 'N', 30, 'CLim', [-1 1]);
            img = Volume_Render(vol, 0, 0, 0.5, 0, 'Opacity', 1);
            testCase.verifyGreaterThan(img(1,1,1), img(1,1,3));
            img = Volume_Render(vol, 0, 0, -0.5, 0, 'Opacity', 1);
            testCase.verifyLessThan(img(1,1,1), img(1,1,3));
        end

        %% Stokes' theorem
        function stokesRotationOnUnitDisk(testCase)
            % F = <-y, x, 0> around the unit circle: both sides are 2 pi
            F1 = @(x,y,z) -y;  F2 = @(x,y,z) x;  F3 = @(x,y,z) 0*x;
            rC = @(t) [cos(t(:)), sin(t(:)), 0*t(:)];
            [L, S] = Stokes_Sides(F1, F2, F3, rC, @(x,y) 0*x, 1);
            testCase.verifyEqual(L, 2*pi, 'AbsTol', 1e-8);
            testCase.verifyEqual(S, 2*pi, 'AbsTol', 1e-6);
            % Flat disk given as []
            [~, S0] = Stokes_Sides(F1, F2, F3, rC, [], 1);
            testCase.verifyEqual(S0, 2*pi, 'AbsTol', 1e-6);
            % Radius 2: 2 * area = 8 pi
            rC2 = @(t) [2*cos(t(:)), 2*sin(t(:)), 0*t(:)];
            [L2, S2] = Stokes_Sides(F1, F2, F3, rC2, [], 2);
            testCase.verifyEqual([L2 S2], 8*pi*[1 1], 'AbsTol', 1e-5);
        end

        function stokesSidesAgreeOnCurvedSurfaces(testCase)
            % The field and surfaces of S16_8_Stokes_Theorem: every surface
            % with the unit circle as edge gives the line integral (2 pi)
            F1 = @(x,y,z) -y + 0.8*x;
            F2 = @(x,y,z)  x - 0.8*y;
            F3 = @(x,y,z)  0.4*(x.^2 - y.^2);
            rC = @(t) [cos(t(:)), sin(t(:)), 0*t(:)];
            surfs = {@(x,y) 1 - x.^2 - y.^2, @(x,y) 0*x, @(x,y) -0.6*(1 - x.^2 - y.^2)};
            for j = 1:numel(surfs)
                [L, S] = Stokes_Sides(F1, F2, F3, rC, surfs{j}, 1);
                testCase.verifyEqual(L, 2*pi, 'AbsTol', 1e-8, sprintf('surface %d', j));
                testCase.verifyEqual(S, L, 'AbsTol', 1e-6, sprintf('surface %d', j));
            end
        end

        %% Boundary of a curvy region
        function regionBoundaryCircle(testCase)
            theta = linspace(0, 2*pi, 300);
            [Xb, Yb, xl, yl] = Region_Boundary_From_Curve(cos(theta) - 1, sin(theta));
            testCase.verifyEqual([Xb(1) Yb(1)], [0 0], 'AbsTol', 1e-15);   % starts at the origin
            testCase.verifyEqual([Xb(end) Yb(end)], [Xb(1) Yb(1)], 'AbsTol', 1e-12);   % closed
            testCase.verifyEqual(numel(Xb), 300);   % already closed: no point added
            testCase.verifyEqual(xl, [-2 0], 'AbsTol', 1e-4);
            testCase.verifyEqual(yl, [-1 1], 'AbsTol', 1e-4);
            % ForceClose always appends, and Pad widens the box
            [Xf, ~, xlp] = Region_Boundary_From_Curve(cos(theta) - 1, sin(theta), ...
                'ForceClose', true, 'Pad', 0.25);
            testCase.verifyEqual(numel(Xf), 301);
            testCase.verifyEqual(xlp, xl + [-0.25 0.25], 'AbsTol', 1e-12);
        end

        function regionBoundaryLeafEvenlySpaced(testCase)
            % The leaf of S15_2: the x >= 0 half is re-spaced evenly from 0
            theta = linspace(0, pi, 300);
            Xc = (theta - pi/2)/pi/2;
            Yc = sin(theta) + 0.3*sin(2*theta);
            [Xb, Yb] = Region_Boundary_From_Curve(Xc, Yc);
            testCase.verifyEqual(numel(Xb), 301);                          % closed by adding a point
            testCase.verifyEqual([Xb(end) Yb(end)], [Xb(1) Yb(1)]);
            testCase.verifyEqual([Xb(1) Yb(1)], [0 0]);
            pos = Xc >= 0;
            xs = Xb([pos false]) + Xc(1);                                  % undo the shift
            testCase.verifyEqual(xs(1), 0, 'AbsTol', 1e-15);
            testCase.verifyEqual(xs(end), max(Xc), 'AbsTol', 1e-15);
            testCase.verifyEqual(diff(xs), mean(diff(xs))*ones(1, numel(xs)-1), 'AbsTol', 1e-14);
            % Same result as the original inline code
            Xr = Xc;  Xr(pos) = linspace(0, max(Xc), nnz(pos));
            Xo = Xr - Xr(1);  Yo = Yc - Yc(1);
            Xo(end+1) = Xo(1);  Yo(end+1) = Yo(1);
            testCase.verifyEqual(Xb, Xo);
            testCase.verifyEqual(Yb, Yo);
        end

        %% Mouse helpers (invisible figure, no interaction)
        function mouseHelpersSmoke(testCase)
            fig = figure('Visible', 'off');
            testCase.addTeardown(@() delete(fig));
            ax = axes(fig);
            hold(ax, 'on')
            xlim(ax, [-1.5 1.5]);  ylim(ax, [-1 1]);
            drawnow

            % Arrows: made once, then updated in place
            [h, k, ppu] = Field_Arrows_On_Screen(ax, @(x,y) -y, @(x,y) x, [-1.3 1.3], [-1 1], 7);
            testCase.verifyTrue(isgraphics(h, 'quiver'));
            testCase.verifyGreaterThan(k, 0);
            testCase.verifyTrue(all(ppu > 0));
            h2 = Field_Arrows_On_Screen(ax, @(x,y) x, @(x,y) y, [-1.3 1.3], [-1 1], 5, 'Handle', h);
            testCase.verifyEqual(h2, h);
            testCase.verifyEqual(numel(findobj(ax, 'Type', 'quiver')), 1);
            testCase.verifyEqual(size(h.XData, 2), 5);

            % Drag helpers only install callbacks
            hCP = plot(ax, [0 0.5], [0 0.5], 'd');
            Drag_Control_Points(ax, hCP, @(i, x, y) []);
            testCase.verifyClass(ax.ButtonDownFcn, 'function_handle');
            t = linspace(0, 1, 50).';
            Drag_Point_On_Curve(ax, [t, t, 0*t], t, @(tt, kk, p0, d) []);
            testCase.verifyClass(ax.ButtonDownFcn, 'function_handle');
            testCase.verifyEqual(h.HitTest, matlab.lang.OnOffSwitchState.off);
        end
    end
end
