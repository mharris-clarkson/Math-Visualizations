% A function that takes in:
% - Function handles for the components of a vector field, either
%   F(x,y,z) = <P, Q, R> or F(x,y) = <P, Q>, and
% - Scalars or arrays of points (x,y,z) or (x,y)
% and returns the approximate divergence of F at the point(s), built from
% the centered differences in Diffx_f, Diffy_f and Diffz_f.
%
%% Syntax
%
% d = div_f(P, Q, R, x, y, z)   % div F = P_x + Q_y + R_z
% d = div_f(P, Q, x, y)         % div F = P_x + Q_y
%
% Example: div_f(@(x,y,z) x, @(x,y,z) y, @(x,y,z) z, X, Y, Z) is 3 everywhere.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.
%
function d = div_f(P, Q, varargin)
if nargin == 6                 % 3D: div_f(P, Q, R, x, y, z)
    [R, x, y, z] = varargin{:};
    d = Diffx_f(P, x, y, z) + Diffy_f(Q, x, y, z) + Diffz_f(R, x, y, z);
elseif nargin == 4             % 2D: div_f(P, Q, x, y)
    [x, y] = varargin{:};
    d = Diffx_f(P, x, y) + Diffy_f(Q, x, y);
else
    error('div_f:nargin', 'Use div_f(P, Q, R, x, y, z) or div_f(P, Q, x, y).')
end
end
