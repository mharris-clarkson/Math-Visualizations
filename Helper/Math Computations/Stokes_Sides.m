function [lineInt, surfInt] = Stokes_Sides(F1, F2, F3, rC, zS, R, options)
%% Both sides of Stokes' theorem, computed numerically
% lineInt = oint_C F . dr  around the boundary curve C = rC(t), and
% surfInt = iint_S (curl F) . dS  over the graph z = zS(x,y) above the
% disk x^2 + y^2 <= R^2, with the upward normal N = <-z_x, -z_y, 1>.
% For Stokes' theorem to apply, C must be the edge of S, traced
% counterclockwise seen from above (e.g. rC(t) = [R cos t, R sin t, zS on
% the circle]). The two values then agree to many digits.
%
% The line integral uses Gauss-Legendre in t with dr/dt from Diff_f; the
% surface integral uses polar coordinates (Gauss-Legendre in r, equally
% spaced, periodic points in theta) with curl F from curl_f and the
% slopes of the surface from Diffx_f and Diffy_f.
%
%% Syntax
%
% F1 = @(x,y,z) -y;  F2 = @(x,y,z) x;  F3 = @(x,y,z) 0*x;
% rC = @(t) [cos(t(:)), sin(t(:)), 0*t(:)];
% [lineInt, surfInt] = Stokes_Sides(F1, F2, F3, rC, @(x,y) 0*x, 1)   % both 2*pi
% [...] = Stokes_Sides(..., 'TRange', [0 2*pi], 'NLine', 400, 'NR', 40, 'NT', 120)
%
% Inputs:
%
% F1, F2, F3 - function handles F1(x,y,z), ... (elementwise), F = <F1, F2, F3>.
% rC         - function handle rC(t) returning one point [x y z] per row
%              for a column of t values (as in S16_8_Stokes_Theorem).
% zS         - function handle z = zS(x,y) of the surface (elementwise).
%              Use [] for the flat disk z = 0.
% R          - radius of the disk under the surface.
% 'TRange'   - parameter interval of C (default [0 2*pi]).
% 'NLine'    - Gauss-Legendre points for the line integral (default 400).
% 'NR'       - Gauss-Legendre points in r for the surface (default 40).
% 'NT'       - equally spaced points in theta for the surface (default 120).
%
% Outputs:
%
% lineInt    - oint_C F . dr.
% surfInt    - iint_S (curl F) . N dA.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    F1              function_handle
    F2              function_handle
    F3              function_handle
    rC              function_handle
    zS
    R               (1,1) double {mustBePositive}
    options.TRange  (1,2) double = [0 2*pi]
    options.NLine   (1,1) double = 400
    options.NR      (1,1) double = 40
    options.NT      (1,1) double = 120
end

if isempty(zS)
    zS = @(x,y) 0*x;
end

%% Line integral: sum of F(r(t)) . r'(t) w
[tq, wq] = Gauss_Legendre(options.NLine, options.TRange(1), options.TRange(2));
P  = rC(tq);
dP = Diff_f(rC, tq);
Fv = [F1(P(:,1),P(:,2),P(:,3)), F2(P(:,1),P(:,2),P(:,3)), F3(P(:,1),P(:,2),P(:,3))];
lineInt = sum(sum(Fv .* dP, 2) .* wq);

%% Surface integral: curl F . <-z_x, -z_y, 1> r dr dtheta
[rq, wr] = Gauss_Legendre(options.NR, 0, R);
th = (0:options.NT-1) * 2*pi/options.NT;    % periodic: equal weights
[Rr, Tt] = ndgrid(rq, th);
x = Rr.*cos(Tt);  y = Rr.*sin(Tt);  z = zS(x, y);
if isscalar(z), z = z + 0*x; end
[k1, k2, k3] = curl_f(F1, F2, F3, x, y, z);
val = (-k1.*Diffx_f(zS, x, y) - k2.*Diffy_f(zS, x, y) + k3) .* Rr;
surfInt = sum(val .* wr, 'all') * 2*pi/options.NT;
end
