function xr = Roots_1D(g, xlims, nS)
%% Every root of g(x) = 0 in an interval where g changes sign
% g is sampled at nS points, and fzero refines each sign change. Exact
% zeros at sample points are kept as well. Roots where g only touches zero
% without crossing (double roots) are not found: for those, look for the
% roots of g' instead (see findCriticalPoints in S14_7_Global_Extrema_1D).
%
%% Syntax
%
% xr = Roots_1D(@(x) f(x) - g(x), [0 2])          % intersections of f and g
% xr = Roots_1D(@(x) f(x) - fAvg, [a b], 4001)    % where f equals its average
%
% Inputs:
%
% g      - function handle of one variable (elementwise).
% xlims  - [xmin xmax] interval to search.
% nS     - number of samples (default 2001). More finds closer roots.
%
% Outputs:
%
% xr  - row vector of roots, sorted.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    g      function_handle
    xlims  (1,2) double
    nS     (1,1) double = 2001
end

xs = linspace(xlims(1), xlims(2), nS);
gs = g(xs);

% Exact zeros at sample points, then one fzero per sign change
xr = xs(gs == 0);
for i = find(gs(1:end-1).*gs(2:end) < 0)
    xr(end+1) = fzero(g, [xs(i) xs(i+1)]); %#ok<AGROW>
end
xr = sort(xr);
end
