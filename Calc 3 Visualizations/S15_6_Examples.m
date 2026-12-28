function S15_6_Examples()
%% Triple Integrals: the solids of the examples in Section 15.6
% Shows the solid of every example and practice problem, with a point that
% has coordinates x, y and z.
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
w = linspace(0, 1, res);

% Example 1
a = 2;  b = 1;  c = 2;
add('Example 1: A Slice of Lemon Pound Cake', ...
    'The box $B=[0,\ 2]\times[0,\ 1]\times[0,\ 2]$', ...
    'cartesian', [0 a; 0 b; 0 c], [1.4 0.6 1.2], [1 1 1], [125 25], ...
    {[0 0 0 0], [0 b b 0], [0 0 c c], 'g', '$x = 0$'
     [a a a a], [0 b b 0], [0 0 c c], 'c', '$x = 2$'
     [0 a a 0], [0 0 0 0], [0 0 c c], 'm', '$y = 0$'
     [0 a a 0], [b b b b], [0 0 c c], 'r', '$y = 1$'
     [0 a a 0], [0 0 b b], [0 0 0 0], 'y', '$z = 0$ (bottom)'
     [0 a a 0], [0 0 b b], [c c c c], 'b', '$z = 2$ (top)'}, ...
    {[0 a a 0 0], [0 0 b b 0], [0 0 0 0 0]
     [0 a a 0 0], [0 0 b b 0], [c c c c c]
     [0 0], [0 0], [0 c]
     [a a], [0 0], [0 c]
     [a a], [b b], [0 c]
     [0 0], [b b], [0 c]})

% Example 2
add('Example 2: Volume Below a Plane', ...
    'The solid $E$ in the first octant below the plane $3x+2y+z=6$', ...
    'cartesian', [0 2; 0 3; 0 6], [0.6 0.8 1.6], [1 1 2], [65 25], ...
    {[2 0 0], [0 3 0], [0 0 6], 'c', '$3x + 2y + z = 6$ (top)'
     [0 0 0], [0 3 0], [0 0 6], 'g', '$x = 0$'
     [0 2 0], [0 0 0], [0 0 6], 'm', '$y = 0$'
     [0 2 0], [0 0 3], [0 0 0], 'y', '$z = 0$ (bottom)'}, ...
    {[0 2 0 0], [0 0 3 0], [0 0 0 0]
     [0 0 0], [0 0 3], [0 6 0]
     [2 0], [0 0], [0 6]})

% Example 3 and Practice Problem 1: the triangle 0 <= y <= x <= 1 has y = U*x
X = V;  Y = U.*X;
add('Example 3 and Practice Problem 1: The Six Orderings', ...
    'The solid $E$ in the first octant bounded by $z=6xy$, $y=x$ and $x=1$', ...
    'cartesian', [0 1; 0 1; 0 6], [0.8 0.5 1.2], [1 1 6], [35 30], ...
    {X, Y, 6*X.*Y, 'c', '$z = 6xy$ (top)'
     1 + 0*U, U, 6*U.*V, 'g', '$x = 1$'
     U, U, 6*U.^2.*V, 'm', '$y = x$'
     [0 1 1], [0 0 1], [0 0 0], 'y', '$z = 0$ (bottom)'}, ...
    {[0 1 1 0], [0 0 1 0], [0 0 0 0]
     w, w, 6*w.^2
     1 + 0*w, w, 6*w
     [1 1], [1 1], [0 6]})

% Example 4
R = 3*U;  T = 2*pi*V;  t = 2*pi*w;
add('Example 4: A Paraboloid on Its Side', ...
    'The region $E$ bounded by the paraboloid $x=y^2+z^2$ and the plane $x=9$', ...
    'cartesian', [0 9; -3 3; -3 3], [6 1 1.5], [1 1 1], [125 25], ...
    {R.^2, R.*cos(T), R.*sin(T), 'c', '$x = y^2 + z^2$'
     9 + 0*R, R.*cos(T), R.*sin(T), 'm', '$x = 9$'}, ...
    {9 + 0*t, 3*cos(t), 3*sin(t)})

% Example 5
X = 2*V;  Y = U.*(4 - X.^2);  x = 2*w;  y = 4 - x.^2;
add('Example 5: Changing the Ordering', ...
    'The solid $E$ with $0\leq x\leq 2$, $0\leq y\leq 4-x^2$ and $0\leq z\leq y$', ...
    'cartesian', [0 2; 0 4; 0 4], [0.8 2 1], [1 1 1], [50 30], ...
    {X, Y, Y, 'c', '$z = y$ (top)'
     X, 4 - X.^2, U.*(4 - X.^2), 'm', '$y = 4 - x^2$'
     [0 0 0], [0 4 4], [0 0 4], 'g', '$x = 0$'
     X, Y, 0*Y, 'y', '$z = 0$ (bottom)'}, ...
    {x, y, 0*x
     x, y, y
     [0 0 0 0], [0 4 4 0], [0 0 4 0]
     [0 2], [0 0], [0 0]})

% Practice Problem 2
add('Practice Problem 2: Between Two Slanted Planes', ...
    'The solid $E$ with $x\geq0$ and $z\geq0$ between the planes $y=x+z$ and $y=4-x-z$', ...
    'cartesian', [0 2; 0 4; 0 2], [0.6 2 0.7], [1 1 1], [105 25], ...
    {[0 2 0], [0 2 2], [0 0 2], 'c', '$y = x + z$'
     [0 2 0], [4 2 2], [0 0 2], 'm', '$y = 4 - x - z$'
     [0 0 0], [0 4 2], [0 0 2], 'g', '$x = 0$'
     [0 0 2], [0 4 2], [0 0 0], 'y', '$z = 0$ (bottom)'}, ...
    {[0 2 0 0], [0 2 4 0], [0 0 0 0]
     [0 0 0], [0 2 4], [0 2 0]
     [2 0], [2 2], [0 2]})

%% Draw them
Triple_Integral_Gallery(ex, 'Triple Integrals')

    function add(title, about, coords, range, start, aspect, viewAngle, faces, edges)
        ex(end+1) = struct('title', title, 'about', about, 'coords', coords, ...
            'range', range, 'start', start, 'aspect', aspect, 'view', viewAngle, ...
            'faces', {faces}, 'edges', {edges});
    end
end
