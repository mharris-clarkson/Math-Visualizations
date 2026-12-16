function S15_6_Ex5()
%% Region of Integration for a Triple Integral
% Plots the surfaces bounding the solid E: the paraboloid x = y^2 + z^2
% and the plane x = 9, to help set up:
%
% \begin{example}{}{}
%   Evaluate $\iiint_E x\,dV$ where $E$ is the region bounded by
%   the paraboloid $x=y^2+z^2$ and the plane $x=9$.
%
%   See S15\_6\_Ex5.m for a plot.
% \end{example}
%
%% Author Info
%
% Cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
x   = @(y,z) y.^2 + z.^2;
top = 9;     % plane x = top
res = 120;   % grid points per direction
viewAngle = [125, 25];   % [azimuth, elevation] of the 3D view

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Region of Integration for a Triple Integral', 1);
ax = app.ax(1);
view(ax, viewAngle(1), viewAngle(2))

% Paraboloid (radius sqrt(top) where it meets the plane) and the disk cap at x = top
[r, th] = meshgrid(linspace(0, 1, res), linspace(0, 2*pi, res));
Yp = sqrt(top)*r.*cos(th);  Zp = sqrt(top)*r.*sin(th);  Xp = x(Yp, Zp);
Xc = top*ones(size(Yp));

hPar = surf(ax, Xp, Yp, Zp, 'FaceColor', 'c', 'FaceAlpha', 0.8, 'EdgeColor', 'none', 'DisplayName', '$x = y^2 + z^2$');
hCap = surf(ax, Xc, Yp, Zp, 'FaceColor', 'm', 'FaceAlpha', 0.6, 'EdgeColor', 'none', 'DisplayName', sprintf('$x = %g$', top));
xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')
legend(ax, [hPar hCap], 'Location', 'northeast')
axis(ax, 'equal')

end
