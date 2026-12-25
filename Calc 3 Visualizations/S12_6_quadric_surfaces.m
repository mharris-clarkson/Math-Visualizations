function S12_6_quadric_surfaces()
%% This function plots the quadratic surface of Lecture 5,
%   A x^2 + B y^2 + C z^2 + D xy + E yz + F xz + G x + H y + I z = J
% with sliders for all coefficients, and names the type of surface.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% Coefficients:  A  B  C  D  E  F  G  H  I  J
start      = [   1 -1  0  0  0  0  0  0 -1  0];  % z = x^2 - y^2
cone       = [   1  1 -1  0  0  0  0  0  0  0];  % x^2 + y^2 - z^2 = 0
SliderMax  = [   4  4  4  4  4  4  4  4  4 10];  % sliders run from -SliderMax to SliderMax
coefStep   = 0.25;       % slider step, so special values (such as J = 0) are hit exactly
boxSize    = 5;          % the box is [-boxSize, boxSize] in x, y and z
Resolution = 61;         % grid points in each direction of the surface
viewAngle  = [120, 25];  % same view as the lecture

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Quadratic Surface: $Ax^2+By^2+Cz^2+Dxy+Eyz+Fxz+Gx+Hy+Iz=J$', 1);

%% Optional math functions for plot computations
% Method: the eigenvectors of the squared terms give axes w1, w2, w3 with no
% mixed terms. After completing the square the equation is
%       lam1 w1^2 + lam2 w2^2 + lam3 w3^2 + s w3 = K
% (s is only needed when lam3 = 0, and then K = 0). The type depends only on
% the number of positive and negative lam, the sign of K (-, 0, +) and s.
types = {'30+' 'Ellipsoid';                 '300' 'Point';       '30-' 'No points'
         '21+' 'Hyperboloid of one sheet';  '210' 'Cone';        '21-' 'Hyperboloid of two sheets'
         '20+' 'Elliptic cylinder';         '200' 'Line';        '20-' 'No points'
         '11+' 'Hyperbolic cylinder';       '110' 'Two planes';  '10-' 'No points'
         '10+' 'Two parallel planes';       '100' 'Plane';       '00-' 'No points'
         '20s' 'Elliptic paraboloid';       '00s' 'Plane';       '00+' 'No points'
         '11s' 'Hyperbolic paraboloid';     '000' 'Every point'; '10s' 'Parabolic cylinder'};
corners = boxSize*(2*(dec2bin(0:7).' == '1') - 1);   % corners of the box, one per column

    function [P, type] = quadratic_surface(coef)
        % P = {X, Y, Z} is a grid on the surface (one row for a point or line)
        tol = 1e-9;
        b = coef(7:9).';  J = coef(10);
        [V, lam] = eig([coef(1)    coef(4)/2  coef(6)/2
                        coef(4)/2  coef(2)    coef(5)/2
                        coef(6)/2  coef(5)/2  coef(3)], 'vector');
        lam(abs(lam) < tol) = 0;
        if sum(sign(lam)) < 0                   % want more + than - signs
            lam = -lam;  b = -b;  J = -J;
        end
        [~, k] = sort((lam < 0) + 2*(lam == 0));   % order: +, -, 0
        lam = lam(k);  V = V(:,k);
        free = lam == 0;
        if any(free)                            % put the linear term on w3 only
            [Q, ~] = qr(V(:,free).'*b);
            V(:,free) = fliplr(V(:,free)*Q);
        end
        g = V.'*b;
        s = g(3)*(free(3) && abs(g(3)) > tol);

        % Complete the square: c is the centre (or tip) of the surface
        c = zeros(3,1);
        c(~free) = -g(~free)./(2*lam(~free));
        K = J + sum(lam.*c.^2);
        if abs(K) <= tol*(1 + abs(J) + sum(abs(lam).*c.^2)), K = 0; end
        if s ~= 0, c(3) = K/s;  K = 0; end
        np = sum(lam > 0);  nn = sum(lam < 0);
        if np == 1 && nn == 1 && K < 0          % want K >= 0 here
            lam(1:2) = -lam([2 1]);  V(:,1:2) = V(:,[2 1]);  c(1:2) = c([2 1]);  K = -K;
        end

        % Name of the surface
        signs = '-0+';
        last  = signs(sign(K) + 2);
        if s ~= 0, last = 's'; end
        type = types{strcmp(types(:,1), sprintf('%d%d%s', np, nn, last)), 2};
        if strcmp(type, 'Ellipsoid') && max(lam) - min(lam) < tol
            type = 'Sphere';
        elseif strcmp(type, 'Elliptic cylinder') && abs(lam(1) - lam(2)) < tol
            type = 'Circular cylinder';
        end

        % Range of w1, w2, w3 needed to fill the box
        W  = V.'*corners - c;
        lo = min(W, [], 2);  hi = max(W, [], 2);
        m  = max(abs(lo), abs(hi));
        T  = abs(lam).*m.^2;
        m  = sqrt((sum(T) - T + abs(K) + abs(s)*m(3))./abs(lam));
        m(free) = Inf;
        lo = max(lo, -m);  hi = max(lo, min(hi, m));

        switch type
            case {'No points', 'Every point'}
                W = NaN(3,1);
            case 'Point'
                W = zeros(3,1);
            case 'Line'
                W = [0 0; 0 0; lo(3) hi(3)];
            otherwise
                if np >= 2
                    [W1, W2, W3] = ellipse_slices(lam, s, K, lo, hi);
                elseif s ~= 0                   % solve for w3
                    [W1, W2] = meshgrid(samples(lo(1), hi(1)), samples(lo(2), hi(2)));
                    W3 = -(lam(1)*W1.^2 + lam(2)*W2.^2)/s;
                else                            % solve for w1: two sheets
                    [W2, W3] = meshgrid(samples(lo(2), hi(2)), samples(lo(3), hi(3)));
                    if K == 0
                        W1 = sqrt(-lam(2)/lam(1))*W2;
                    else
                        W1 = sqrt((K - lam(2)*W2.^2)/lam(1));
                    end
                    if lam(2) ~= 0 || K ~= 0    % otherwise both sheets are the same
                        gap = NaN(1, Resolution);
                        W1 = [W1; gap; -W1];  W2 = [W2; gap; W2];  W3 = [W3; gap; W3];
                    end
                end
                W = [W1(:) W2(:) W3(:)].';
        end

        % Rotate and shift back to x, y, z
        XYZ = V*(W + c);
        if exist('W1', 'var'), sz = size(W1); else, sz = [1, size(W,2)]; end
        P = {reshape(XYZ(1,:), sz), reshape(XYZ(2,:), sz), reshape(XYZ(3,:), sz)};
    end

    function [W1, W2, W3] = ellipse_slices(lam, s, K, lo, hi)
        % lam1, lam2 > 0: each slice w3 = h is the ellipse
        %       lam1 w1^2 + lam2 w2^2 = r(h)^2 = K - lam3 h^2 - s h
        r2   = @(h) K - lam(3)*h.^2 - s*h;
        tips = roots([-lam(3), -s, K]);         % heights where the ellipse is a point
        tips = tips(imag(tips) == 0 & tips > lo(3) & tips < hi(3));
        ends = sort([lo(3); tips; hi(3)]);
        th   = linspace(0, 2*pi, Resolution).';
        [W1, W2, W3] = deal(zeros(Resolution, 0));
        for i = 1:numel(ends)-1
            mid = (ends(i) + ends(i+1))/2;  half = (ends(i+1) - ends(i))/2;
            if half == 0 || r2(mid) <= 0, continue, end
            % Equal steps along the profile curve, so tips are drawn well
            h = mid - half*cos(linspace(0, pi, 400));
            d = [0, cumsum(hypot(diff(h), diff(sqrt(max(r2(h), 0)/lam(1)))))];
            h = interp1(d, h, linspace(0, d(end), Resolution));
            r = sqrt(max(r2(h), 0));
            gap = NaN(Resolution, 1);
            W1 = [W1, gap, cos(th)*r/sqrt(lam(1))]; %#ok<AGROW>
            W2 = [W2, gap, sin(th)*r/sqrt(lam(2))]; %#ok<AGROW>
            W3 = [W3, gap, repmat(h, Resolution, 1)]; %#ok<AGROW>
        end
        if isempty(W1), [W1, W2, W3] = deal(NaN(2)); end   % not in the box
    end

    function w = samples(a, b)
        % Equally spaced points, with 0 (the tip of a curve) as one of them
        w = linspace(a, b, Resolution);
        [~, k] = min(abs(w));
        if a < 0 && b > 0, w(k) = 0; end
    end

    function str = equation_text(coef)
        % LaTeX text of the equation without the zero terms
        vars = {'x^2','y^2','z^2','xy','yz','xz','x','y','z'};
        str = '';
        for k = find(coef(1:9))
            num = sprintf('%+g', coef(k));
            if abs(coef(k)) == 1, num = num(1); end
            str = [str num vars{k}]; %#ok<AGROW>
        end
        if isempty(str), str = '0'; end
        if str(1) == '+', str(1) = ''; end
        str = sprintf('$%s=%g$', str, coef(10));
    end

%% Make the initial plots
Surface = surf(app.ax, NaN(2), NaN(2), NaN(2), 'FaceColor', 'interp', 'EdgeAlpha', 0.3);
Thin    = plot3(app.ax, NaN, NaN, NaN, 'r.-', 'LineWidth', 4, 'MarkerSize', 40);  % point or line
Pretty_Color_Centered(app.ax, boxSize, 'colorbar', 'off');   % color = height z
daspect(app.ax, [1 1 1])
axis(app.ax, boxSize*[-1 1 -1 1 -1 1])
view(app.ax, viewAngle)
app.ax.TitleFontSizeMultiplier = 1;   % the equation can be long

%% Build UI
names = 'ABCDEFGHIJ';
NumControls = numel(names) + 1;
sliders = gobjects(1, numel(names));
for n = 1:numel(names)     % A at the top, J at the bottom
    sliders(n) = app.addControl('slider', ['$' names(n) ' = $'], NumControls + 1 - n, NumControls, @update,...
        'Default',start(n), 'Min',-SliderMax(n), 'Max',SliderMax(n), 'Step',coefStep);
end

% The cone of the lecture, x^2 + y^2 - z^2 = 0
app.addControl('button', 'Cone preset', 1, NumControls, @presetCone);
    function presetCone(~,~)
        for i = 1:numel(sliders)
            if sliders(i).Value ~= cone(i), app.UpdateUISlider(sliders(i), cone(i)); end
        end
        update();
    end

update();
Fit_Axes_To_Titles(app)

%% Main Draw update function.
    function update(~,~)
        coef = arrayfun(@(h) app.getValue(h), sliders);
        [P, type] = quadratic_surface(coef);
        inBox = max(abs([P{1}(:), P{2}(:), P{3}(:)]), [], 2) <= boxSize*(1 + 1e-9);
        if ~any(inBox) && ~any(strcmp(type, {'No points', 'Every point'}))
            type = [type ' (outside the box)'];
        end
        if isvector(P{1})      % a point, a line or nothing
            marker = '.';
            if numel(P{1}) > 1, marker = 'none'; end   % a line has no end points
            set(Thin, 'XData',P{1}, 'YData',P{2}, 'ZData',P{3}, 'Marker',marker)
            P = {NaN(2), NaN(2), NaN(2)};
        else
            set(Thin, 'XData',NaN, 'YData',NaN, 'ZData',NaN)
        end
        set(Surface, 'XData',P{1}, 'YData',P{2}, 'ZData',P{3}, 'CData',P{3})
        title(app.ax, {app.fig.Name, [type ': ' equation_text(coef)]})
    end
end
