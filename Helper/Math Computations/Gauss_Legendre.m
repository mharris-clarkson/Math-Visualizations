function [x, w] = Gauss_Legendre(n, a, b)
%% Gauss-Legendre nodes and weights on [a, b] (Golub-Welsch)
% sum(w .* g(x)) approximates the integral of g from a to b, and is exact
% when g is a polynomial of degree 2n-1 or less. The nodes are the
% eigenvalues of the symmetric tridiagonal Jacobi matrix of the Legendre
% polynomials and the weights come from the first entry of each
% eigenvector.
%
%% Syntax
%
% [x, w] = Gauss_Legendre(n)          % nodes and weights on [-1, 1]
% [x, w] = Gauss_Legendre(n, a, b)    % nodes and weights on [a, b]
% I = sum(w .* g(x));                 % integral of g from a to b
%
% Inputs:
%
% n     - number of nodes (positive integer).
% a, b  - interval ends (default -1 and 1).
%
% Outputs:
%
% x     - n x 1 column of nodes, sorted from a to b.
% w     - n x 1 column of positive weights (they add up to b - a).
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    n  (1,1) double {mustBePositive, mustBeInteger}
    a  (1,1) double = -1
    b  (1,1) double = 1
end

k = 1:n-1;
beta = k ./ sqrt(4*k.^2 - 1);
[V, D] = eig(diag(beta, 1) + diag(beta, -1));
[x, idx] = sort(diag(D));
w = 2 * V(1, idx).'.^2;
x = (b - a)/2 * x + (a + b)/2;
w = (b - a)/2 * w;
end
