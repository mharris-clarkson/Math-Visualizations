function S15_7_Examples()
%% Cylindrical Coordinates: the solids of the examples in Section 15.7
% Shows the solid of every example, with a point that has coordinates r,
% theta and z (x, y and z in Example 1, which is a recap).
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
T = 2*pi*V;  t = 2*pi*w;                    % the angle theta, all the way around

% Example 1
X = 5*V;  Y = 5*U;
add('Example 1: A Replacement Part for a Vacuum', ...
    'The region $D$ with $0\leq x\leq 5$, $0\leq y\leq 5$ and $0\leq z\leq yx^2$', ...
    'cartesian', [0 5; 0 5; 0 125], [3.5 3 15], [1 1 25], [40 25], ...
    {X, Y, Y.*X.^2, 'c', '$z = yx^2$ (top)'
     [5 5 5], [0 5 5], [0 0 125], 'g', '$x = 5$'
     X, 5 + 0*X, 5*U.*X.^2, 'm', '$y = 5$'
     [0 5 5 0], [0 0 5 5], [0 0 0 0], 'y', '$z = 0$ (bottom)'}, ...
    {[0 5 5 0 0], [0 0 5 5 0], [0 0 0 0 0]
     5*w, 5 + 0*w, 125*w.^2
     [5 5 5], [0 5 5], [0 125 0]})

% Example 2
R = 1;  h = 2;
add('Example 2: Volume of a Cylinder', ...
    'A cylinder of radius $R$ and height $h$ with its base in the $xy$-plane', ...
    'cylindrical', [0 R; 0 2*pi; 0 h], [0.7 pi/3 1.3], [1 1 1], [40 25], ...
    {R*cos(T), R*sin(T), h*U, 'c', '$r = R$'
     R*U.*cos(T), R*U.*sin(T), h + 0*U, 'm', '$z = h$ (top)'
     R*U.*cos(T), R*U.*sin(T), 0*U, 'y', '$z = 0$ (bottom)'}, ...
    {R*cos(t), R*sin(t), 0*t
     R*cos(t), R*sin(t), h + 0*t})

% Example 3
add('Example 3: Chlorine in a Water Pipe', ...
    'The section $E$ of the pipe with $x^2+y^2\leq1$ and $0\leq z\leq1$', ...
    'cylindrical', [0 1; 0 2*pi; 0 1], [0.7 pi/3 0.6], [1 1 1], [40 25], ...
    {cos(T), sin(T), U, 'c', '$x^2 + y^2 = 1$'
     U.*cos(T), U.*sin(T), 1 + 0*U, 'm', '$z = 1$ (top)'
     U.*cos(T), U.*sin(T), 0*U, 'y', '$z = 0$ (bottom)'}, ...
    {cos(t), sin(t), 0*t
     cos(t), sin(t), 1 + 0*t})

% Example 4
R = 3*U;
add('Example 4: The Region Below a Cone', ...
    'The region $E$ below the cone $z=3-\sqrt{x^2+y^2}$ and above the $xy$-plane', ...
    'cylindrical', [0 3; 0 2*pi; 0 3], [1.5 pi/3 1], [1 1 1], [40 25], ...
    {R.*cos(T), R.*sin(T), 3 - R, 'c', '$z = 3 - \sqrt{x^2 + y^2}$'
     R.*cos(T), R.*sin(T), 0*R, 'y', '$z = 0$ (bottom)'}, ...
    {3*cos(t), 3*sin(t), 0*t})

% Example 5
R = 2*U;
add('Example 5: The Solid From the Limits of an Iterated Integral', ...
    'The solid $E$ above the cone $z=\sqrt{x^2+y^2}$ and below the plane $z=2$', ...
    'cylindrical', [0 2; 0 2*pi; 0 2], [1 pi/3 1.5], [1 1 1], [40 15], ...
    {R.*cos(T), R.*sin(T), R, 'c', '$z = \sqrt{x^2 + y^2}$'
     R.*cos(T), R.*sin(T), 2 + 0*R, 'm', '$z = 2$ (top)'}, ...
    {2*cos(t), 2*sin(t), 2 + 0*t})

% Example 6: the sphere runs from the top edge of the hole to the bottom one
P = asin(3/5) + (pi - 2*asin(3/5))*U;
add('Example 6: Volume of a Bead', ...
    'A ball of radius $5$ with a hole of radius $3$ through its center', ...
    'cylindrical', [0 5; 0 2*pi; -5 5], [4 pi/3 2], [1 1 1], [40 35], ...
    {5*sin(P).*cos(T), 5*sin(P).*sin(T), 5*cos(P), 'c', '$x^2 + y^2 + z^2 = 25$'
     3*cos(T), 3*sin(T), 8*U - 4, 'm', '$x^2 + y^2 = 9$ (hole)'}, ...
    {3*cos(t), 3*sin(t), 4 + 0*t
     3*cos(t), 3*sin(t), 0*t - 4})

%% Draw them
Triple_Integral_Gallery(ex, 'Cylindrical Coordinates')

    function add(title, about, coords, range, start, aspect, viewAngle, faces, edges)
        ex(end+1) = struct('title', title, 'about', about, 'coords', coords, ...
            'range', range, 'start', start, 'aspect', aspect, 'view', viewAngle, ...
            'faces', {faces}, 'edges', {edges});
    end
end
