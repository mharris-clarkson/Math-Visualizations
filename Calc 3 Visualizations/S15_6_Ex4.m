function S15_6_Ex4()
%% Region of Integration for a Triple Integral
% Plots the top surface z = 12xy over the part of the unit square with
% y <= x, i.e. the solid E in the first octant bounded by z = 12xy and the
% planes y = x, x = 1, to help write the 6 possible iterated integrals of:
%
% \begin{example}{}{}
%   Evaluate $\iiint_E z dV$ where $E$ is the solid in the first octant
%   bounded by the surface $z=12xy$ and the planes $y=x, x=1$.
%
%   Before evaluating the integral, write all 6 possible iterated integrals.
%
%   See L23\_Ex4 for a plot.
% \end{example}
%
%% Author Info
%
% Cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
z    = @(x,y) 12*x.*y;
xMax = 1;      % the plane x = xMax
res  = 120;    % grid points per side
viewAngle = [125, 25];   % [azimuth, elevation] of the 3D view

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Region of Integration for a Triple Integral', 1);
ax = app.ax(1);
view(ax, viewAngle(1), viewAngle(2))

%% Top surface over the triangle 0 <= y <= x <= xMax (y = s*x, so no masking)
[S, T] = meshgrid(linspace(0, 1, res));
X = xMax*T;  Y = X.*S;
Z = z(X, Y);

%% Side walls x = xMax and y = x, from z = 0 up to the top surface
Xr = xMax*ones(size(S));  Yr = xMax*S;  Zr = T .* z(Xr, Yr);
Xd = xMax*S;              Yd = Xd;      Zd = T .* z(Xd, Yd);

%% Plot
hTop   = surf(ax, X, Y, Z, 'FaceColor', 'c', 'FaceAlpha', 0.8, 'EdgeColor', 'none', 'DisplayName', '$z = 12xy$ (top)');
hRight = surf(ax, Xr, Yr, Zr, 'FaceColor', 'g', 'FaceAlpha', 0.6, 'EdgeColor', 'none', 'DisplayName', sprintf('$x = %g$', xMax));
hDiag  = surf(ax, Xd, Yd, Zd, 'FaceColor', 'm', 'FaceAlpha', 0.6, 'EdgeColor', 'none', 'DisplayName', '$y = x$');
hBot   = patch(ax, [0 xMax xMax], [0 0 xMax], [0 0 0], 'y', 'FaceAlpha', 0.6, 'EdgeColor', 'k', 'DisplayName', '$z = 0$ (bottom)');

xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')
legend(ax, [hTop hRight hDiag hBot], 'Location', 'northeast')

%% Build UI
NumControls = 3;
app.addControl('button', '3D View',  1, NumControls, @(~,~) Animate_View(ax, viewAngle(1), viewAngle(2)), 'colOrRow', 'row');
app.addControl('button', 'Top View', 2, NumControls, @(~,~) Animate_View(ax, 0, 90), 'colOrRow', 'row');
app.addControl('button', 'Side View', 3, NumControls, @(~,~) Animate_View(ax, 90, 0), 'colOrRow', 'row');

end
