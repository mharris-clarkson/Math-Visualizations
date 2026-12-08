% A function that takes in:
% - Function handles P(x,y), Q(x,y) for a 2D vector field F = <P, Q> and
% - Scalars or arrays of points x, y
% and returns the approximate scalar curl Q_x - P_y at the point(s) (the
% z-component of curl <P, Q, 0>). It is the 2D sibling of curl_f.
%
%% Syntax
%
% c = curl2_f(P, Q, x, y)
% c = curl2_f(P, Q, x, y, 'Dt', 1e-5)    % step size of the differences
%
% Example: curl2_f(@(x,y) -y, @(x,y) x, X, Y) is 2 everywhere.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.
%
function c = curl2_f(P, Q, x, y, options)
arguments
    P            function_handle
    Q            function_handle
    x            double
    y            double
    options.Dt   double = 1e-6
end

h = options.Dt;
c = (Q(x+h,y) - Q(x-h,y))/(2*h) - (P(x,y+h) - P(x,y-h))/(2*h);
end
