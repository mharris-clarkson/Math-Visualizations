function [img, alpha, frame] = Volume_Render(vol, az, el, a, b, options)
%% Ray-cast volume picture of a scalar field in the unit ball
% Every pixel is a ray through the volume, parallel to the viewing
% direction of view(az, el). Along each ray, from the camera side to the
% back, the color (from the colormap, by the field's value) and opacity
% (from the field's base opacity times 'Opacity') are blended front to
% back, then laid over the background color. Returns the picture as an
% array; it draws nothing.
%
%% Syntax
%
% vol = Volume_Render_Field(@(x,y,z) 2*x + 2*y + 2*z);
% img = Volume_Render(vol, az, el, 260);       % 260 x 260 x 3 image of
%                                              % the square [-1.1, 1.1]^2
% image(ax, [-1.1 1.1], [-1.1 1.1], img); set(ax, 'YDir', 'normal')
%
% col = Volume_Render(vol, az, el, a, b);      % colors at screen points
%                                              % (a, b), size [size(a) 3]
% [col, alpha, frame] = Volume_Render(..., 'Opacity', 0.35, ...
%     'Depths', linspace(1, -1, 60), 'Colormap', cmap, 'Background', [0.8 0.8 0.8])
%
% For a disk facing the camera in a 3D axes (one ray per mesh point):
%   [col, ~, F] = Volume_Render(vol, az, el, aV, bV);
%   X = R*(aV*F.u(1) + bV*F.w(1)), and the same for Y, Z with u(2), w(2) ...
%
% Inputs:
%
% vol           - struct from Volume_Render_Field, or a function handle
%                 f(x,y,z) (then Volume_Render_Field(f) is called).
% az, el        - viewing angles in RADIANS (as view(az, el) in radians).
% a             - either the resolution np of a square picture of
%                 [-1.1, 1.1]^2 (only pixels over the unit disk are cast),
%                 or an array of screen x-coordinates of the rays.
% b             - screen y-coordinates of the rays (same size as a), when
%                 a is not a resolution.
% 'Opacity'     - overall opacity scale (default 0.35).
% 'Depths'      - ray depths along the viewing direction, front (camera
%                 side) to back (default linspace(1, -1, vol.N)).
% 'Colormap'    - m x 3 colormap (default blue (low) to red (high)).
% 'Background'  - background color (default [0.8 0.8 0.8]).
%
% Outputs:
%
% img           - np x np x 3 picture, or [size(a) 3] colors in [0, 1].
% alpha         - accumulated opacity of each ray (np x np, or size(a)).
% frame         - struct with the camera frame: c (toward the camera),
%                 u (right on screen), w (up on screen), unit 1 x 3 rows.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    vol
    az                   (1,1) double
    el                   (1,1) double
    a                    double
    b                    double = []
    options.Opacity      (1,1) double = 0.35
    options.Depths       double = []
    options.Colormap     double = [linspace(0,1,256)' zeros(256,1) linspace(1,0,256)']
    options.Background   (1,3) double = [0.8 0.8 0.8]
end

if isa(vol, 'function_handle')
    vol = Volume_Render_Field(vol);
end
tSteps = options.Depths;
if isempty(tSteps)
    tSteps = linspace(1, -1, vol.N);
end
cmap = options.Colormap;
nC   = size(cmap, 1);
bg   = options.Background;
cl   = vol.CLim;
if ~(diff(cl) > 0), cl = cl(1) + [-1 1]*max(abs(cl(1)), 1); end

% Camera frame for view(az, el): c points toward the camera,
% u to the right on screen, w up on screen
c = [sin(az)*cos(el), -cos(az)*cos(el), sin(el)];
u = [cos(az), sin(az), 0];
w = cross(c, u);
frame = struct('c', c, 'u', u, 'w', w);

% Which rays to cast
squarePic = isempty(b) && isscalar(a);
if squarePic
    np = a;
    g = linspace(-1.1, 1.1, np);
    [A, B] = meshgrid(g, g);
    outSize = [np np];
    hit = A.^2 + B.^2 <= 1;               % only pixels over the ball pick up color
    ar = A(hit);  br = B(hit);
else
    outSize = size(a);
    hit = true(outSize);
    ar = a(:);  br = b(:);
end

% Blend color and opacity front to back
Cacc = zeros(numel(ar), 3);               % accumulated color
Aacc = zeros(numel(ar), 1);               % accumulated opacity
for t = tSteps(:).'
    px = ar*u(1) + br*w(1) + t*c(1);
    py = ar*u(2) + br*w(2) + t*c(2);
    pz = ar*u(3) + br*w(3) + t*c(3);
    al  = min(1, options.Opacity * vol.Aint(px, py, pz));
    idx = round((vol.Vint(px, py, pz) - cl(1)) / diff(cl) * (nC - 1)) + 1;
    idx = min(max(idx, 1), nC);
    wgt = (1 - Aacc) .* al;
    Cacc = Cacc + wgt .* cmap(idx, :);
    Aacc = Aacc + wgt;
    if all(Aacc > 0.99), break, end
end

% Lay the result over the background
col = repmat(bg, prod(outSize), 1);
col(hit(:), :) = Cacc + (1 - Aacc) .* bg;
img = reshape(col, [outSize 3]);
alpha = zeros(outSize);
alpha(hit) = Aacc;
end
