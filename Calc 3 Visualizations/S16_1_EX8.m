function S16_1_EX8()
%% Example of a Conservative Vector Field
% Plots the conservative field F = -grad(phi) for any potential phi(x,y),
% together with contour lines of phi. The gradient is computed numerically,
% so any elementwise phi in the user parameters works.
%
% The field is perpendicular to every contour line of phi. Drag the diamond
% to check it at any point: the blue arrow is F there and the green curve is
% the contour through the point, with its tangent line (dashed).
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
phi     = @(x,y) 0.5*(x.^2 + y.^2);   % potential
%phi     = @(x,y) sin(x).*cos(y);
lims    = [-2 2];                      % plot limits for both x and y
sgn     = -1;    % -1: F = -grad(phi) ("downhill"); +1: F = +grad(phi)
nGrid   = 21;    % arrows per side
nContours = 10;  % number of contour levels
probe      = [1.2 0.7];   % starting position of the diamond
probeScale = 0.4;         % length of the blue arrow is probeScale*|F|

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Conservative Vector Field', 1);
ax = app.ax(1);

axis(ax, [lims lims])
axis(ax, 'equal')
xlabel(ax, '$x$ \quad (drag the diamond: $\vec{F}$ is always perpendicular to the contour)')
ylabel(ax, '$y$')
title(ax, 'Conservative vector field with potential contours')

%% Vector field F = sgn*grad(phi)
[X, Y] = meshgrid(linspace(lims(1), lims(2), nGrid));
[Fx, Fy] = Grad_f(phi, X, Y);
quiver(ax, X, Y, sgn*Fx, sgn*Fy)

%% Contours of the potential, with their values labeled
[Xc, Yc] = meshgrid(linspace(lims(1), lims(2), 200));
[C, hC] = contour(ax, Xc, Yc, phi(Xc, Yc), nContours, 'r', 'LineWidth', 2);
clabel(C, hC, 'Color', 'r')

%% Probe point: F, the contour through the point, its tangent and a right angle
axis(ax, 'manual')             % the plot limits stay put while dragging
blue  = [0 0.2 0.9];
green = [0 0.5 0];
PhiC  = phi(Xc, Yc);
hLevel   = plot(ax, NaN, NaN, 'Color', green, 'LineWidth', 3);
hTangent = plot(ax, NaN, NaN, '--', 'Color', green, 'LineWidth', 2);
hCorner  = plot(ax, NaN, NaN, 'k', 'LineWidth', 1.5);
hF       = quiver(ax, NaN, NaN, NaN, NaN, 'AutoScale', 'off', 'Color', blue, ...
    'LineWidth', 3, 'MaxHeadSize', 0.6);
tF       = text(ax, 0, 0, '', 'Color', blue, 'FontSize', 22, 'HorizontalAlignment', 'center');
hProbe   = plot(ax, NaN, NaN, 'kd', 'MarkerFaceColor', 'm', 'MarkerSize', 7);
smallF   = 1e-3*max(hypot(Fx(:), Fy(:)));      % below this F counts as 0

moveProbe(1, probe(1), probe(2))
Drag_Control_Points(ax, hProbe, @moveProbe, 'XLims', lims, 'YLims', lims, 'UpdatePoints', false)

function moveProbe(~, x, y)
    % Stick to nearby multiples of 0.5, so that F = 0 at the origin is easy to hit
    near = round([x y]/0.5)*0.5;
    if norm([x y] - near) < 0.05
        x = near(1);  y = near(2);
    end
    set(hProbe, 'XData', x, 'YData', y)

    [gx, gy] = Grad_f(phi, x, y);
    F    = sgn*[gx gy];
    lenF = norm(F);
    isZero = lenF < smallF;
    set([hLevel hTangent hCorner hF], 'Visible', onoff(~isZero))
    if isZero                                  % no direction, so no right angle
        set(tF, 'String', '$\vec{F} = \vec{0}$', 'Position', [x, y + 0.25])
        return
    end

    n = F/lenF;                                % direction of F
    T = [-n(2) n(1)];                          % tangent of the contour
    L = probeScale*lenF;                       % length of the drawn arrow
    a = min(0.15, L/2);                        % size of the right-angle mark
    P = [[NaN; NaN], contourc(Xc(1,:), Yc(:,1), PhiC, phi(x, y)*[1 1])];
    k = 2;
    while k <= size(P, 2)                      % each piece starts with a [level; count] column
        count  = P(2,k);
        P(:,k) = NaN;
        k      = k + count + 1;
    end
    set(hLevel,   'XData', P(1,:), 'YData', P(2,:))
    set(hTangent, 'XData', x + 0.6*T(1)*[-1 1], 'YData', y + 0.6*T(2)*[-1 1])
    set(hCorner,  'XData', x + a*[n(1), n(1) + T(1), T(1)], ...
                  'YData', y + a*[n(2), n(2) + T(2), T(2)])
    set(hF, 'XData', x, 'YData', y, 'UData', L*n(1), 'VData', L*n(2))
    set(tF, 'String', '$\vec{F}$', 'Position', [x y] + (L + 0.17)*n)
end

end
