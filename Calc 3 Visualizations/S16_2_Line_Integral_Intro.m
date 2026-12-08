function S16_2_Line_Integral_Intro()
%% Line Integral of a Scalar Function: 2D "Normal Integral" vs 3D Picture
% Evaluates  int_C f ds  along a curve C in the xy-plane. Two views, with a
% button to switch between them:
%   2D (start): f along the curve plotted against arc length s; the line
%               integral looks like an ordinary integral over its domain.
%   3D:         the surface z = f(x,y), the curve C on it, and the "curtain"
%               under the curve, whose area is what the integral computes.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
f = @(x,y) x.^2+y.^2;             % surface z = f(x,y)
t = linspace(0, 1, 200);          % curve parameter
xC = @(t) t;                      % curve C: (xC(t), yC(t))
yC = @(t) t;
nGrid = 80;
pad   = 0.1;                      % surface extends this fraction beyond the curve

%% Values along the curve, arc length and the line integral
x = xC(t);  y = yC(t);
z = f(x, y);
s = [0, cumsum(hypot(diff(x), diff(y)))];    % arc length along C
lineIntegral = trapz(s, z);                  % int_C f ds

% Plot window from the curve (a little padding, and never zero width)
xr = [min(x) max(x)];  yr = [min(y) max(y)];
xr = xr + max(diff(xr), 1e-3)*pad*[-1 1];
yr = yr + max(diff(yr), 1e-3)*pad*[-1 1];

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Area Under a Curve', 1);
ax = app.ax(1);

axis(ax, 'equal')
colormap(ax, parula)

%% 3D graphics (surface, curve on it, curtain, reference plane)
[xg, yg] = meshgrid(linspace(xr(1), xr(2), nGrid), linspace(yr(1), yr(2), nGrid));
Xc = [x; x];  Yc = [y; y];  Zc = [zeros(size(z)); z];   % curtain down to z = 0

g3 = [ ...
    surf(ax, xg, yg, f(xg, yg), 'EdgeColor', 'none', 'FaceAlpha', 0.6), ...
    plot3(ax, x, y, z, 'k', 'LineWidth', 2), ...
    surf(ax, Xc, Yc, Zc, 'FaceColor', [1 0.6 0.6], 'FaceAlpha', 0.8, 'EdgeColor', 'none'), ...
    surf(ax, xg, yg, zeros(size(xg)), 'FaceColor', [0.9 0.9 0.9], 'EdgeColor', 'none', 'FaceAlpha', 0.4)];

%% 2D graphics: f along the curve vs arc length
g2 = [ ...
    patch(ax, [s fliplr(s)], [zeros(size(s)) fliplr(z)], [1 0.6 0.6], 'FaceAlpha', 0.8, 'EdgeColor', 'none'), ...
    plot(ax, s, z, 'k', 'LineWidth', 2)];

%% Build UI
app.addControl('button', 'Switch 2D / 3D View', 1, 1, @toggleView);

is3D = false;  kNow = 0;
Zs = f(xg, yg);
zlim(ax, [min(0, min(f(xg(:), yg(:)))), max(f(xg(:), yg(:)))])   % fixed once
showView(false)

%% Callback
function toggleView(~, ~)
    is3D = ~is3D;
    showView()
end

%% Main draw update: one loop moves camera, limits and 3D/2D content together.
function showView(animate)
    if nargin < 1, animate = true; end
    k1 = double(is3D);                       % target blend: 0 = 2D, 1 = 3D
    if is3D, xl1 = xr; yl1 = yr; v1 = [45 25];
    else,    xl1 = [0 s(end)]; yl1 = [0 1.05*max(z)]; v1 = [0 90]; end
    nF = 50*animate + 1*(~animate);
    [az0, el0] = view(ax);  xl0 = xlim(ax);  yl0 = ylim(ax);  k0 = kNow;
    set([g3 g2], 'Visible', 'on')
    for j = 1:nF
        if ~isvalid(ax), return, end
        u = j/nF;  u = u*u*(3 - 2*u);        % smoothstep easing
        xlim(ax, xl0 + u*(xl1 - xl0));  ylim(ax, yl0 + u*(yl1 - yl0))
        view(ax, az0 + u*(v1(1) - az0), el0 + u*(v1(2) - el0))
        setBlend(k0 + u*(k1 - k0))
        if animate, drawnow limitrate, pause(1/nF), end
    end
    set(g3, 'Visible', onoff(is3D))
    set(g2, 'Visible', onoff(~is3D))
    if is3D
        xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')
        title(ax, sprintf('Area Under a Curve: $\\int_C f\\,ds = %.4f$', lineIntegral))
    else
        xlabel(ax, 'Arc length $s$'); ylabel(ax, '$f(s)$'); zlabel(ax, '')
        title(ax, sprintf('$\\int_C f(s)\\,ds = %.4f$', lineIntegral))
    end
end

%% Blend 3D content (height and opacity) in/out: k = 0 is flat/invisible 3D, 1 is full
function setBlend(k)
    kNow = k;
    set(g3(1), 'ZData', k*Zs,  'FaceAlpha', 0.6*k)
    set(g3(2), 'ZData', k*z,   'Color', [0 0 0 k])
    set(g3(3), 'ZData', k*Zc,  'FaceAlpha', 0.8*k)
    set(g3(4), 'FaceAlpha', 0.4*k)
    set(g2(1), 'FaceAlpha', 0.8*(1 - k))
    set(g2(2), 'Color', [0 0 0 1-k])
end

end
