function [X, Y, U, V, k] = Field_Arrow_Grid(P, Q, xlims, ylims, nCols, ppuX, ppuY, options)
%% Arrow grid for a 2D field that is even and correctly scaled on screen
% The pure math behind Field_Arrows_On_Screen (no graphics). The grid has
% nCols columns across xlims, and rows spaced so that the spacing on
% screen is the same in y as in x (rows sit on multiples of that spacing,
% so y = 0 is a row when it is inside ylims). Arrows are scaled in pixels:
% the longest arrow is ArrowFrac times the grid spacing on screen and every
% arrow points the way F does on screen, even when the axes are not equal.
%
%% Syntax
%
% [X, Y, U, V, k] = Field_Arrow_Grid(P, Q, xlims, ylims, nCols, ppuX, ppuY)
% [...] = Field_Arrow_Grid(..., 'ArrowFrac', 0.9, 'Mask', @(x,y) x.^2 + y.^2 <= 1)
% quiver(ax, X, Y, U, V, 0, 'AutoScale', 'off')
%
% Inputs:
%
% P, Q         - function handles P(x,y), Q(x,y) (elementwise), F = <P, Q>.
% xlims        - [xmin xmax] of the grid columns (first and last column).
% ylims        - [ymin ymax] the grid rows must lie in.
% nCols        - number of columns (at least 2).
% ppuX, ppuY   - pixels per data unit in x and y of the axes.
% 'ArrowFrac'  - longest arrow / grid spacing on screen (default 0.9).
% 'Mask'       - optional function handle mask(x,y) -> logical; only grid
%                points where it is true are kept (outputs become columns).
%
% Outputs:
%
% X, Y         - arrow tails (meshgrid arrays, or columns with a Mask).
% U, V         - arrow components in data units (k*P/ppuX, k*Q/ppuY).
% k            - pixels per unit of F (the same for every arrow).
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    P                  function_handle
    Q                  function_handle
    xlims              (1,2) double
    ylims              (1,2) double
    nCols              (1,1) double {mustBeInteger, mustBeGreaterThan(nCols, 1)}
    ppuX               (1,1) double {mustBePositive}
    ppuY               (1,1) double {mustBePositive}
    options.ArrowFrac  (1,1) double = 0.9
    options.Mask       = []
end

xs = linspace(xlims(1), xlims(2), nCols);
hp = (xs(2) - xs(1))*ppuX;              % grid spacing in pixels
dy = hp/ppuY;                           % the same spacing on screen in y
ys = (ceil(ylims(1)/dy):floor(ylims(2)/dy))*dy;
[X, Y] = meshgrid(xs, ys);
if ~isempty(options.Mask)
    keep = logical(options.Mask(X, Y));
    X = X(keep);
    Y = Y(keep);
end
u = P(X, Y);
v = Q(X, Y);
if isscalar(u), u = u + 0*X; end        % constant components
if isscalar(v), v = v + 0*X; end
k = options.ArrowFrac*hp/max(max(hypot(u(:), v(:))), eps);   % pixels per unit of F
U = k*u/ppuX;
V = k*v/ppuY;
end
