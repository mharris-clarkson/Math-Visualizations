function [V, F, seg] = Revolve_Mesh(s, r, theta)
%% Surface swept out by rotating a 2D polyline about an axis, as ONE patch
% Every segment of the polyline (s, r) is spun through the angles theta,
% giving a band of quads. s is the position ALONG the axis and r the
% distance FROM the axis. NaN in s or r breaks the polyline, so many
% pieces (all the washers, shells or frustums of a Riemann sum) come back
% as one patch that can be updated in place.
%
% The vertices are returned as [s, r cos(theta), r sin(theta)]:
%   - about the x-axis:  plot V as is              (x = s)
%   - about a vertical axis (z up): use V(:, [2 3 1])   (z = s)
% Add a constant to a column to move the axis (e.g. rotate about y = c).
%
%% Syntax
%
% [V, F]      = Revolve_Mesh(xFine, f(xFine), linspace(0, 2*pi, 40));
% [V, F, seg] = Revolve_Mesh(s, r, theta);   % seg(k) = polyline segment of face k
% set(hSolid, 'Vertices', V, 'Faces', F)
%
% A washer of width dx, inner radius r1, outer radius r2 at x is the closed
% polyline s = [x x+dx x+dx x x NaN], r = [r1 r1 r2 r2 r1 NaN].
%
% Inputs:
%
% s      - positions along the axis (vector, NaN = break).
% r      - distances from the axis, same size as s (NaN = break).
% theta  - angles to sweep through (vector, e.g. linspace(0, 2*pi, 40)).
%
% Outputs:
%
% V    - numel(s)*numel(theta) x 3 vertices (unused NaN rows are harmless).
% F    - quad faces, one per polyline segment per angle step.
% seg  - index of the polyline segment each face came from (for colours).
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

s = s(:);  r = r(:);  theta = theta(:).';
nP = numel(s);
nT = numel(theta);

% Vertex (i, j) = point i of the polyline at angle j, stored at i + (j-1)*nP
X = repmat(s, 1, nT);
Y = r .* cos(theta);
Z = r .* sin(theta);
V = [X(:) Y(:) Z(:)];

% A segment exists where both of its end points are real
ok  = ~isnan(s) & ~isnan(r);
iSeg = find(ok(1:end-1) & ok(2:end));

% One quad per segment per angle step
[I, J] = ndgrid(iSeg, 1:nT-1);
I = I(:);  J = J(:);
F = [I + (J-1)*nP, I+1 + (J-1)*nP, I+1 + J*nP, I + J*nP];
seg = I;
end
