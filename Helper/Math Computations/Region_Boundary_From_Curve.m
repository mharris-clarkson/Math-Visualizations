function [Xb, Yb, xlims, ylims] = Region_Boundary_From_Curve(Xc, Yc, options)
%% Closed boundary polygon of a region, starting at the origin
% Turns a sampled curve (Xc, Yc) into the boundary used by the curvy-region
% double integral demos (S15_2, S15_3):
%   1. Re-space: the samples with x >= 0 get evenly spaced x values from 0
%      to max(Xc) (in their original order), so that part starts exactly
%      at x = 0.
%   2. Shift: move the curve so its first point is the origin.
%   3. Close: append the first point at the end if the curve is not
%      already closed, up to round-off (or always, with 'ForceClose').
% Also returns the bounding box of the boundary, padded by 'Pad'.
%
%% Syntax
%
% theta = linspace(0, 2*pi, 300);
% [Xb, Yb, xlims, ylims] = Region_Boundary_From_Curve(cos(theta) - 1, sin(theta))
% [...] = Region_Boundary_From_Curve(Xc, Yc, 'Respace', false, 'Shift', false, ...
%                                    'ForceClose', true, 'Pad', 0.25)
%
% Inputs:
%
% Xc, Yc        - row vectors of curve samples.
% 'Respace'     - re-space the x >= 0 samples (default true).
% 'Shift'       - move the first point to the origin (default true).
% 'ForceClose'  - always append the first point, even if the curve is
%                 already closed (default false: only when it is not).
% 'Pad'         - margin added around the bounding box (default 0).
%
% Outputs:
%
% Xb, Yb        - closed boundary (row vectors, last point = first point).
% xlims, ylims  - [min max] of Xb and Yb, padded by 'Pad'.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    Xc                  double {mustBeVector}
    Yc                  double {mustBeVector}
    options.Respace     (1,1) logical = true
    options.Shift       (1,1) logical = true
    options.ForceClose  (1,1) logical = false
    options.Pad         (1,1) double = 0
end

Xc = Xc(:).';
Yc = Yc(:).';

% Re-space the positive-x part so it starts exactly at x = 0
if options.Respace
    posX = Xc >= 0;
    Xc(posX) = linspace(0, max(Xc), nnz(posX));
end

% Shift so the curve passes through the origin
if options.Shift
    Xb = Xc - Xc(1);
    Yb = Yc - Yc(1);
else
    Xb = Xc;
    Yb = Yc;
end

% Close it (ends closer than round-off count as already closed)
tol = 1e-12 * max([1, abs(Xb), abs(Yb)]);
if options.ForceClose || hypot(Xb(end) - Xb(1), Yb(end) - Yb(1)) > tol
    Xb(end+1) = Xb(1);
    Yb(end+1) = Yb(1);
end

xlims = [min(Xb) - options.Pad, max(Xb) + options.Pad];
ylims = [min(Yb) - options.Pad, max(Yb) + options.Pad];
end
