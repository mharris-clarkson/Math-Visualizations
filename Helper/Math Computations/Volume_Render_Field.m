function vol = Volume_Render_Field(f, options)
%% Prepare a scalar field on the unit ball for Volume_Render
% Samples f on an N x N x N grid of the cube [-1, 1]^3, scales it to
% [-1, 1] (divided by its largest |value| on the cube), sets it to 0
% outside the unit ball, and builds the opacity (|f| * (1 - r))^Gamma,
% which grows with |f| and fades toward the sphere. Both are stored as
% griddedInterpolants for sampling along the rays.
%
%% Syntax
%
% vol = Volume_Render_Field(@(x,y,z) 2*x + 2*y + 2*z)
% vol = Volume_Render_Field(@(x,y,z) divF(R*x, R*y, R*z), 'N', 48, 'CLim', [-1 1])
% img = Volume_Render(vol, az, el, 260);
%
% Inputs:
%
% f           - function handle f(x,y,z) (elementwise), in unit-ball coordinates.
% 'N'         - grid points per side (default 60).
% 'Gamma'     - opacity exponent (default 0.8).
% 'Normalize' - scale f by its largest |value| (default true).
% 'Ball'      - set f and the opacity to 0 outside the unit ball (default true).
% 'CLim'      - color limits used by Volume_Render: "data" (default) for
%               [min max] of the stored values, or a [lo hi] pair.
%
% Outputs:
%
% vol         - struct with fields
%               Vint, Aint - interpolants of the value and the base opacity,
%               CLim       - [lo hi] color limits,
%               N          - grid points per side.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    f                    function_handle
    options.N            (1,1) double {mustBeInteger, mustBeGreaterThan(options.N, 1)} = 60
    options.Gamma        (1,1) double = 0.8
    options.Normalize    (1,1) logical = true
    options.Ball         (1,1) logical = true
    options.CLim         = "data"
end

gv = linspace(-1, 1, options.N);
[x, y, z] = ndgrid(gv);
V = f(x, y, z);
if isscalar(V), V = V + 0*x; end
r = sqrt(x.^2 + y.^2 + z.^2);
if options.Normalize
    V = V / max(max(abs(V(:))), eps);
end
if options.Ball
    V(r > 1) = 0;
    Abase = (abs(V) .* max(1 - r, 0)).^options.Gamma;
else
    Abase = abs(V).^options.Gamma;
end

vol.Vint = griddedInterpolant({gv, gv, gv}, V,     'linear', 'nearest');
vol.Aint = griddedInterpolant({gv, gv, gv}, Abase, 'linear', 'nearest');
if isstring(options.CLim) || ischar(options.CLim)
    vol.CLim = [min(V(:)), max(V(:))];
else
    vol.CLim = options.CLim;
end
vol.N = options.N;
end
