function [idx, dMin] = Nearest_Control_Point(xPts, yPts, P, spans, radius)
%% Index of the control point nearest a click, if it is close enough
% Distances are measured in fractions of the plot size: the x and y
% differences are divided by spans(1) and spans(2) (usually the widths of
% the axes limits), so "close" means the same on screen in x and y. The
% pure math behind Drag_Control_Points.
%
%% Syntax
%
% idx = Nearest_Control_Point(px, py, [x y], [diff(xlim(ax)) diff(ylim(ax))], 0.05)
% [idx, dMin] = Nearest_Control_Point(px, py, P, spans)   % any distance
%
% Inputs:
%
% xPts, yPts - control point coordinates (vectors of the same length).
% P          - the click [x y].
% spans      - [xspan yspan] used to scale distances (default [1 1]:
%              plain distance in data units).
% radius     - largest distance (in the scaled units) that grabs a point
%              (default Inf).
%
% Outputs:
%
% idx        - index of the nearest point, or [] if none is within radius.
% dMin       - its scaled distance.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    xPts    double
    yPts    double
    P       (1,2) double
    spans   (1,2) double = [1 1]
    radius  (1,1) double = Inf
end

d = hypot((xPts(:) - P(1))/spans(1), (yPts(:) - P(2))/spans(2));
[dMin, idx] = min(d);
if isempty(idx) || ~(dMin < radius)
    idx = [];
end
end
