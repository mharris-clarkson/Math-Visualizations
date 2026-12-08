function [tNear, k, dist] = Nearest_Param_To_Ray(curvePts, rayP0, rayDir, t)
%% Sample of a curve nearest a (mouse) ray, and its parameter value
% Given points sampled along a curve, finds the one closest to the line
% through rayP0 in the direction rayDir (for a mouse click this is the
% line through ax.CurrentPoint: rayP0 = cp(1,:), rayDir = cp(2,:) - cp(1,:)).
% Uses the squared distance from each point w = p - rayP0 to the line,
% |w|^2 - (w . d)^2/|d|^2, computed for all samples at once. The pure
% math behind Drag_Point_On_Curve.
%
%% Syntax
%
% [tNear, k, dist] = Nearest_Param_To_Ray(curvePts, rayP0, rayDir, t)
% k = Nearest_Param_To_Ray(curvePts, rayP0, rayDir)     % index only
%
% Inputs:
%
% curvePts - N x 3 array, one curve point per row (N x 2 also works).
% rayP0    - a point on the ray (1 x 3).
% rayDir   - direction of the ray (1 x 3, need not be unit length).
% t        - optional parameter values of the N samples.
%
% Outputs:
%
% tNear    - t(k), the parameter of the nearest sample (k if t is omitted).
% k        - index of the nearest sample.
% dist     - distance from that sample to the ray's line.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    curvePts  double
    rayP0     double
    rayDir    double
    t         double = []
end

rayP0  = rayP0(:).';
rayDir = rayDir(:).';
w  = curvePts - rayP0;                              % N x 3, relative to the ray start
dd = rayDir*rayDir.';
if dd > 0
    d2 = sum(w.^2, 2) - (w*rayDir.').^2 / dd;       % squared distance to the line
else
    d2 = sum(w.^2, 2);                              % no direction: distance to the point
end
[d2min, k] = min(d2);
dist = sqrt(max(d2min, 0));
if isempty(t)
    tNear = k;
else
    tNear = t(k);
end
end
