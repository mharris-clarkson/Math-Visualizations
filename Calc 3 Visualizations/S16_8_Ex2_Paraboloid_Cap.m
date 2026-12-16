function S16_8_Ex2_Paraboloid_Cap()
%% Stokes' theorem example: S is the part of the paraboloid
%  z = 5 - x^2 - y^2 above the plane z = 1 (green cap), with upward normal.
%  Its boundary C is the circle x^2 + y^2 = 4 at z = 1, counterclockwise
%  seen from above (black arrows).
%  For F = <-yz, xz, e^(xy)> the title shows both sides of Stokes' theorem,
%      iint_S curl F . dS = oint_C F . dr   (= 8 pi),
%  computed numerically. The line integral is much easier than the surface
%  integral, which is the point of the example.
%    Paraboloid / Plane buttons - hide or show the reference surfaces
%    F on C button             - the field F along the curve (blue)
%    curl F on S button        - curl F (magenta) and the normals n (black) on S
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
F1 = @(x,y,z) -y.*z;           % vector field F = <F1, F2, F3>
F2 = @(x,y,z) x.*z;
F3 = @(x,y,z) exp(x.*y);

z0 = 1;                        % height of the plane that cuts the paraboloid
zS = @(x,y) 5 - x.^2 - y.^2;   % cap: z = zS(x,y), r <= Rc
Rc = sqrt(5 - z0);             % radius of C, where 5 - r^2 = z0
rC = @(t) [Rc*cos(t(:)), Rc*sin(t(:)), z0 + 0*t(:)];   % boundary C, 0 <= t <= 2 pi

planeBox = 3;                  % plane drawn over [-planeBox, planeBox]^2
nGrid    = 60;                 % grid points per side for the surfaces
nArrowC  = 12;                 % arrows along C
arrowLen = 0.8;                % length of the n and curl F arrows

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Stokes example: paraboloid above a plane', 1);
ax  = app.ax(1);

%% Optional math functions for plot computations
% Both sides of Stokes' theorem, computed numerically
tq   = linspace(0, 2*pi, 4001).';
P    = rC(tq);
dPdt = Diff_f(rC, tq);                                  % r'(t), one row per t
lineInt = trapz(tq, sum([F1(P(:,1),P(:,2),P(:,3)), F2(P(:,1),P(:,2),P(:,3)), ...
                         F3(P(:,1),P(:,2),P(:,3))] .* dPdt, 2));

% curl F . N dA with N = <-z_x, -z_y, 1> (upward), in polar coordinates
    function val = curlDotN(r, th)
        x = r.*cos(th);  y = r.*sin(th);  z = zS(x, y);
        [k1, k2, k3] = curl_f(F1, F2, F3, x, y, z);
        val = (-k1.*Diffx_f(zS,x,y) - k2.*Diffy_f(zS,x,y) + k3) .* r;
    end
surfInt = integral2(@curlDotN, 0, Rc, 0, 2*pi, 'AbsTol', 1e-10);

%% Make the initial plots
% The rest of the paraboloid, from C down to z = 0 (faint reference)
[R, Th] = meshgrid(linspace(Rc, sqrt(5), 10), linspace(0, 2*pi, nGrid));
Xb = R.*cos(Th);  Yb = R.*sin(Th);
hParab = surf(ax, Xb, Yb, zS(Xb, Yb), ...
    'FaceColor', [0.5 0.5 0.5], 'FaceAlpha', 0.3, 'EdgeColor', 'none');

% Plane z = z0
[Xp, Yp] = meshgrid(planeBox*[-1 1]);
hPlane = surf(ax, Xp, Yp, z0 + 0*Xp, 'FaceColor', [0 0.4 1], 'FaceAlpha', 0.12, 'EdgeColor', 'none');

% Surface S: the cap (polar grid for a clean edge)
[R, Th] = meshgrid(linspace(0, Rc, nGrid/2), linspace(0, 2*pi, nGrid));
Xs = R.*cos(Th);  Ys = R.*sin(Th);  Zs = zS(Xs, Ys);
surf(ax, Xs, Ys, Zs, 'FaceColor', [0.2 0.8 0.2], 'FaceAlpha', 0.85, 'EdgeColor', 'none');

% Boundary curve C with orientation arrows
plot3(ax, P(:,1), P(:,2), P(:,3), 'k', 'LineWidth', 3);
tA  = linspace(0, 2*pi, nArrowC+1).';  tA(end) = [];
PA  = rC(tA);
TA  = Diff_f(rC, tA);  TA = 0.3*Rc * TA ./ vecnorm(TA, 2, 2);
quiver3(ax, PA(:,1), PA(:,2), PA(:,3), TA(:,1), TA(:,2), TA(:,3), 0, ...
    'k', 'LineWidth', 2, 'MaxHeadSize', 1);

% F along C (hidden at start)
FA = [F1(PA(:,1),PA(:,2),PA(:,3)), F2(PA(:,1),PA(:,2),PA(:,3)), F3(PA(:,1),PA(:,2),PA(:,3))];
FA = 0.5*Rc * FA / max(vecnorm(FA, 2, 2));
hFC = quiver3(ax, PA(:,1), PA(:,2), PA(:,3), FA(:,1), FA(:,2), FA(:,3), 0, ...
    'b', 'LineWidth', 1.5, 'Visible', 'off');

% curl F and unit normals on S (hidden at start)
[Rq, Tq] = meshgrid(Rc*[0 0.45 0.85], linspace(0, 2*pi, 9));
Rq = Rq(:);  Tq = Tq(:);  keep = [true; Rq(2:end) > 0];
xq = Rq(keep).*cos(Tq(keep));  yq = Rq(keep).*sin(Tq(keep));  zq = zS(xq, yq);
[c1, c2, c3] = curl_f(F1, F2, F3, xq, yq, zq);
Nq = [-Diffx_f(zS,xq,yq), -Diffy_f(zS,xq,yq), ones(size(xq))];
Nq = arrowLen * Nq ./ vecnorm(Nq, 2, 2);
Cq = [c1 c2 c3];  Cq = arrowLen * Cq / max(max(vecnorm(Cq, 2, 2)), eps);
hCurl = [quiver3(ax, xq, yq, zq, Cq(:,1), Cq(:,2), Cq(:,3), 0, 'm', 'LineWidth', 1.5), ...
         quiver3(ax, xq, yq, zq, Nq(:,1), Nq(:,2), Nq(:,3), 0, 'k', 'LineWidth', 1.5)];
set(hCurl, 'Visible', 'off')

%% Plot elements are done - Make pretty
axis(ax, 'equal')
view(ax, 135, 25)
box(ax, 'on')
camlight(ax); lighting(ax, 'gouraud')
title(ax, {'$S$: $z = 5 - x^2 - y^2$ above $z = 1$, $\quad$ $\mathbf{F} = \langle -yz, xz, e^{xy} \rangle$', ...
    sprintf('$\\int\\!\\!\\int_S (\\nabla\\times\\mathbf{F})\\cdot d\\mathbf{S} = %.4f$, $\\quad$ $\\oint_C \\mathbf{F}\\cdot d\\mathbf{r} = %.4f$', ...
        surfInt, lineInt)})


%% Build UI
NumControls = 4;
btnParab  = app.addControl('button', '', 1, NumControls, @updatePlot, ...
    'Toggle', ["Hide paraboloid", "Show paraboloid"]);
btnPlane  = app.addControl('button', '', 2, NumControls, @updatePlot, ...
    'Toggle', ["Hide plane", "Show plane"]);
btnF      = app.addControl('button', '', 3, NumControls, @updatePlot, ...
    'Toggle', ["Show $\mathbf{F}$ on $C$", "Hide $\mathbf{F}$ on $C$"], 'ColorChange', true);
btnCurl   = app.addControl('button', '', 4, NumControls, @updatePlot, ...
    'Toggle', ["Show $\nabla\times\mathbf{F}$ on $S$", "Hide $\nabla\times\mathbf{F}$ on $S$"], ...
    'ColorChange', true);

% Room above the plot for the two-line title
ax.Position(4) = ax.Position(4) - 0.08;

%% Main Draw update function.
    function updatePlot(~, ~)
        set(hParab,  'Visible', onoff(~btnParab.Value))
        set(hPlane,  'Visible', onoff(~btnPlane.Value))
        set(hFC,     'Visible', onoff(btnF.Value))
        set(hCurl,   'Visible', onoff(btnCurl.Value))
    end

end
