function [V, F] = Rect_Mesh(xL, xR, yLo, yHi)
%% Vertices and faces for N axis-aligned rectangles, drawn as ONE patch
% Riemann sums, strips and slabs are drawn with a single patch object that
% is updated in place (set(h,'Vertices',V,'Faces',F)) instead of N
% separate rectangles, which keeps slider moves fast on weak hardware.
% Rectangle k has corners (xL(k), yLo(k)) and (xR(k), yHi(k)). yHi may be
% below yLo (negative heights are fine).
%
%% Syntax
%
% [V, F] = Rect_Mesh(xL, xR, 0*xL, f(xS))      % Riemann rectangles
% [V, F] = Rect_Mesh(xL, xR, g(xS), f(xS))     % strips between two curves
% [V, F] = Rect_Mesh(yL, yR, xLeft, xRight); V = V(:, [2 1]);   % horizontal strips
% set(hRects, 'Vertices', V, 'Faces', F)
%
% Inputs:
%
% xL, xR    - left and right edges (vectors of length N, or scalars).
% yLo, yHi  - bottom and top of each rectangle (vectors of length N, or scalars).
%
% Outputs:
%
% V  - 4N x 2 vertices.
% F  - N x 4 faces (rectangle k is row k, so FaceVertexCData can be N x 3).
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

N   = max([numel(xL), numel(xR), numel(yLo), numel(yHi)]);
xL  = xL(:)  .* ones(N,1);   % scalars expand to length N
xR  = xR(:)  .* ones(N,1);
yLo = yLo(:) .* ones(N,1);
yHi = yHi(:) .* ones(N,1);

V = [xL yLo; xR yLo; xR yHi; xL yHi];
F = (1:N)' + [0, N, 2*N, 3*N];
end
