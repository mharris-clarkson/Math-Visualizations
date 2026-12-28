function S15_5_Examples()
%% Surface Area: the surfaces of the examples in Section 15.5
% Shows the surface of every example.
%
% Previous/Next change the example. Dragging turns the view, the scroll
% wheel zooms. Triple_Integral_Gallery.m draws the pictures.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

close all
run('setup.m')                             % Load libraries

%% The surfaces
% add(title, description, aspect ratio, view, faces {X, Y, Z, color, name},
%     edges {x, y, z})
ex  = struct('title', {}, 'about', {}, 'coords', {}, 'range', {}, 'start', {}, ...
    'aspect', {}, 'view', {}, 'faces', {}, 'edges', {});
res = 60;                                   % grid points per direction
[V, U] = meshgrid(linspace(0, 1, res));     % from 0 to 1 in both directions
T = 2*pi*V;                                 % the angle theta
u = linspace(0, 1, res);
t = 2*pi*u;

% Example 1: y goes from 0 to x
f = @(x, y) x.^2 + 2*sqrt(2)*y;
X = 2*V;  Y = X.*U;
x = [2*u, 2 + 0*u, 2 - 2*u];  y = [0*u, 2*u, 2 - 2*u];
add('Example 1: Above a Triangle', ...
    'The part of $z=x^2+2\sqrt{2}\,y$ above the triangular region $D$', ...
    [1 1 3], [-60 25], ...
    {X, Y, f(X, Y), 'c', '$z = x^2 + 2\sqrt{2}\,y$'}, ...
    {x, y, f(x, y)})

% Example 2
f = @(x, y) (x.^2 - y.^2)/2;
R = sqrt(3)*U;  X = R.*cos(T);  Y = R.*sin(T);
x = sqrt(3)*cos(t);  y = sqrt(3)*sin(t);
add('Example 2: Inside a Cylinder', ...
    'The part of $z=\frac{1}{2}(x^2-y^2)$ inside the cylinder $x^2+y^2=3$', ...
    [1 1 1], [30 35], ...
    {X, Y, f(X, Y), 'c', '$z = \frac{1}{2}(x^2 - y^2)$'}, ...
    {x, y, f(x, y)})

% Example 3: the painted quarter and the other three quarters
R = 1 + 2*U;  P = T/4;  S = pi/2 + 3*T/4;  r = 1 + 2*u;
add('Example 3: A Painted Lampshade', ...
    'The cone $z=2\sqrt{x^2+y^2}$ with $1\leq x^2+y^2\leq9$, one quarter painted', ...
    [1 1 1], [125 25], ...
    {R.*cos(P), R.*sin(P), 2*R, 'm', 'painted part'
     R.*cos(S), R.*sin(S), 2*R, 'c', 'rest of the lampshade'}, ...
    {cos(t), sin(t), 2 + 0*t
     3*cos(t), 3*sin(t), 6 + 0*t
     r, 0*r, 2*r
     0*r, r, 2*r})

% Example 4: y goes from x^2 to 1
f = @(x, y) x.^2.*y;
X = 2*V - 1;  Y = X.^2 + (1 - X.^2).*U;
x = [2*u - 1, 1 - 2*u];  y = [(2*u - 1).^2, 1 + 0*u];
add('Example 4: Between a Parabola and a Line', ...
    'The part of $z=x^2y$ above the region between $y=x^2$ and $y=1$', ...
    [1 1 1], [-30 30], ...
    {X, Y, f(X, Y), 'c', '$z = x^2y$'}, ...
    {x, y, f(x, y)})

%% Draw them
Triple_Integral_Gallery(ex, 'Surface Area')

    function add(title, about, aspect, viewAngle, faces, edges)
        ex(end+1) = struct('title', title, 'about', about, 'coords', 'none', ...
            'range', [], 'start', [], 'aspect', aspect, 'view', viewAngle, ...
            'faces', {faces}, 'edges', {edges});
    end
end
