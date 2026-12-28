function S15_8_Examples()
%% Spherical Coordinates: the solids of the examples in Section 15.8
% Shows the solid of every example, with a point that has coordinates rho,
% theta and phi.
%
% Previous/Next change the example. Move the point with the sliders, or drag
% a diamond to change one coordinate. Dragging anywhere else turns the view,
% the scroll wheel zooms. Triple_Integral_Gallery.m draws the pictures.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

close all
run('setup.m')                             % Load libraries

%% The solids
% add(title, description, coordinates, their ranges, starting point, aspect
%     ratio, view, faces {X, Y, Z, colour, name}, edges {x, y, z})
ex  = struct('title', {}, 'about', {}, 'coords', {}, 'range', {}, 'start', {}, ...
    'aspect', {}, 'view', {}, 'faces', {}, 'edges', {});
res = 60;                                   % grid points per direction
[V, U] = meshgrid(linspace(0, 1, res));     % from 0 to 1 in both directions
T = 2*pi*V;  P = pi*U;                      % the angles theta and phi
t = linspace(0, 2*pi, res);
full = [0 2*pi];

% Example 1
R = 1;
add('Example 1: Volume of a Sphere', ...
    'A sphere of radius $R$ with its center at the origin', ...
    'spherical', [0 R; full; 0 pi], [0.8 pi/3 pi/4], [1 1 1], [40 25], ...
    {R*sin(P).*cos(T), R*sin(P).*sin(T), R*cos(P), 'c', '$x^2 + y^2 + z^2 = R^2$'}, ...
    {R*cos(t), R*sin(t), 0*t})

% Example 2
add('Example 2: An Integral Over a Ball', ...
    'The ball $B$ of radius $2$ centered at the origin', ...
    'spherical', [0 2; full; 0 pi], [1.5 pi/3 pi/4], [1 1 1], [40 25], ...
    {2*sin(P).*cos(T), 2*sin(P).*sin(T), 2*cos(P), 'c', '$x^2 + y^2 + z^2 = 4$'}, ...
    {2*cos(t), 2*sin(t), 0*t})

% Example 3: theta from 0 to pi gives y >= 0
R = 1 + U;
add('Example 3: Mass of Half of a Shell', ...
    'The half $E$ of the shell $1\leq x^2+y^2+z^2\leq4$ where $y\geq0$', ...
    'spherical', [0 2; full; 0 pi], [1.5 pi/6 pi/3], [1 1 1], [-35 20], ...
    {2*sin(P).*cos(T/2), 2*sin(P).*sin(T/2), 2*cos(P), 'c', '$x^2 + y^2 + z^2 = 4$'
     sin(P).*cos(T/2), sin(P).*sin(T/2), cos(P), 'm', '$x^2 + y^2 + z^2 = 1$'
     R.*cos(T), 0*R, R.*sin(T), 'g', '$y = 0$'}, ...
    {cos(t), 0*t, sin(t)
     2*cos(t), 0*t, 2*sin(t)})

% Example 4: the flat faces are quarter disks
c = [0 2*cos(t/4) 0];  d = [0 2*sin(t/4) 0];  o = 0*c;
add('Example 4: From Cartesian to Spherical Limits', ...
    'The solid $E$ under $z=\sqrt{4-x^2-y^2}$ in the first octant', ...
    'spherical', [0 2; full; 0 pi], [1.4 pi/4 pi/4], [1 1 1], [125 25], ...
    {2*sin(P/2).*cos(T/4), 2*sin(P/2).*sin(T/4), 2*cos(P/2), 'c', '$z = \sqrt{4 - x^2 - y^2}$'
     o, c, d, 'g', '$x = 0$'
     c, o, d, 'm', '$y = 0$'
     c, d, o, 'y', '$z = 0$ (bottom)'}, ...
    {o, c, d
     c, o, d
     c, d, o})

% Example 5: the sphere is rho = 2cos(phi) and the cone is phi = pi/6
P = pi/6*U;  S = 2*cos(P);  z = 1.5*U;  r = z/sqrt(3);
add('Example 5: Between a Cone and a Sphere', ...
    'The solid $E$ above $z=\sqrt{3(x^2+y^2)}$ and below $x^2+y^2+(z-1)^2=1$', ...
    'spherical', [0 2; full; 0 pi/2], [1.4 pi/3 pi/12], [1 1 1], [40 15], ...
    {S.*sin(P).*cos(T), S.*sin(P).*sin(T), S.*cos(P), 'm', '$x^2 + y^2 + (z-1)^2 = 1$'
     r.*cos(T), r.*sin(T), z, 'c', '$z = \sqrt{3(x^2 + y^2)}$'}, ...
    {sqrt(3)/2*cos(t), sqrt(3)/2*sin(t), 1.5 + 0*t})

%% Draw them
Triple_Integral_Gallery(ex, 'Spherical Coordinates')

    function add(title, about, coords, range, start, aspect, viewAngle, faces, edges)
        ex(end+1) = struct('title', title, 'about', about, 'coords', coords, ...
            'range', range, 'start', start, 'aspect', aspect, 'view', viewAngle, ...
            'faces', {faces}, 'edges', {edges});
    end
end
