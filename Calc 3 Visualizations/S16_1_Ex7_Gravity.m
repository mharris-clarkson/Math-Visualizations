function S16_1_Ex7_Gravity()
%% Newton's Law of Gravity Vector Field
% Plots the gravitational force on a test mass m at points around a mass M
% at the origin:  F = -G*M*m * r_vec / |r|^3  (magnitude G*M*m/|r|^2).
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
G = 1;     % gravitational constant
M = 1;     % mass at the origin
m = 1;     % test mass
gridPts = -5:1:5;   % grid points along each axis
nBins   = 8;        % arrows are colored in this many bands of log10|F|

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Gravitational Vector Field', 1);
ax = app.ax(1);

%% Force field as function handles (F = 0 at the origin)
r3 = @(x,y,z) (x.^2 + y.^2 + z.^2).^(3/2);
Fx = @(x,y,z) -G*M*m .* x ./ max(r3(x,y,z), eps);
Fy = @(x,y,z) -G*M*m .* y ./ max(r3(x,y,z), eps);
Fz = @(x,y,z) -G*M*m .* z ./ max(r3(x,y,z), eps);

%% Arrows: every arrow has the same length (so the field stays readable),
% and the magnitude |F| is shown by color.
[x, y, z] = meshgrid(gridPts, gridPts, gridPts);
u = Fx(x,y,z);  v = Fy(x,y,z);  w = Fz(x,y,z);
mag  = sqrt(u.^2 + v.^2 + w.^2);
keep = mag > 0;                               % drop the origin
x = x(keep); y = y(keep); z = z(keep);
u = u(keep); v = v(keep); w = w(keep); mag = mag(keep);

spacing = min(diff(gridPts));
len = 0.8*spacing;
logMag = log10(mag);
edges  = linspace(min(logMag), max(logMag) + eps, nBins+1);
bin    = discretize(logMag, edges);
cmap   = Pretty_Colormap('solar', nBins);
for b = 1:nBins
    idx = bin == b;
    if any(idx)
        quiver3(ax, x(idx), y(idx), z(idx), len*u(idx)./mag(idx), ...
            len*v(idx)./mag(idx), len*w(idx)./mag(idx), 0, ...
            'Color', cmap(b,:), 'AutoScale', 'off');
    end
end
plot3(ax, 0, 0, 0, 'k.', 'MarkerSize', 25)   % the mass M

%% Limits from the grid, colorbar showing |F|
lim = [min(gridPts) max(gridPts)] + spacing*[-1 1];
axis(ax, [lim lim lim])
axis(ax, 'equal')
view(ax, 3)
xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')
title(ax, 'Gravitational Vector Field (color = $|\mathbf{F}|$)')
colormap(ax, cmap)
clim(ax, edges([1 end]))
cb = colorbar(ax, 'eastoutside');
cb.Label.String = '$\log_{10}|\mathbf{F}|$';
cb.Label.Interpreter = 'latex';

end
