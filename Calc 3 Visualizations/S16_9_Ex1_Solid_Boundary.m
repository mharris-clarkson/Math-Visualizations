function S16_9_Ex1_Solid_Boundary()
%% Divergence theorem example: the solid E bounded by the parabolic
%  cylinder z = 1 - x^2 and the planes z = 0, y = 0 and y + z = 2.
%  Its boundary S is made of four faces. For
%      F = <xy, y^2 + e^(x z^2), sin(xy)>
%  the flux through each face (outward) is listed in the legend, and the
%  title compares their sum with iiint_E div F dV.
%  The flux through each face is awkward (two of them involve e^(x z^2)),
%  but the volume integral is easy, which is the point of the example.
%    Explode button - pull the faces apart to see the four pieces of S
%    Normals button - show the outward unit normals on every face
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
F1 = @(x,y,z) x.*y;                    % vector field F = <F1, F2, F3>
F2 = @(x,y,z) y.^2 + exp(x.*z.^2);
F3 = @(x,y,z) sin(x.*y);

nGrid    = 40;      % grid points per side for each face
explodeD = 0.35;    % how far the faces move apart when exploded
arrowLen = 0.3;     % length of the normal arrows
faceCols = [0.8 0.2 0.2; 0.2 0.6 0.8; 0.2 0.8 0.4; 0.8 0.6 0.2];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Divergence theorem example: boundary of a solid', 1);
ax  = app.ax(1);

%% Optional math functions for plot computations
divF = @(x,y,z) div_f(F1, F2, F3, x, y, z);

% Volume integral over E: -1 <= x <= 1, 0 <= z <= 1 - x^2, 0 <= y <= 2 - z
% (integral3 order x, z, y, so the handle takes (x, z, y))
volInt = integral3(@(x,z,y) divF(x,y,z), -1, 1, 0, @(x) 1 - x.^2, 0, @(x,z) 2 - z, ...
    'AbsTol', 1e-10);

% The four faces of S: r(u,s) = [x y z] (one row per point), (u,s) in [-1,1] x [0,1]
rFace = {@(u,s) [u, s.*(1 + u.^2), 1 - u.^2], ...        % 1. top z = 1 - x^2, 0 <= y <= 1 + x^2
         @(u,s) [u, 2*s, 0*u], ...                        % 2. bottom z = 0, 0 <= y <= 2
         @(u,s) [u, 0*u, s.*(1 - u.^2)], ...              % 3. side y = 0, 0 <= z <= 1 - x^2
         @(u,s) [u, 2 - s.*(1 - u.^2), s.*(1 - u.^2)]};   % 4. slant y + z = 2
[Xg, Sg] = meshgrid(linspace(-1, 1, nGrid), linspace(0, 1, nGrid));   % s scales the second variable

% Normal r_u x r_s from numerical partial derivatives, flipped where needed to point
% out of E (away from the middle of the four faces)
rawN  = @(i,u,s) cross(Diffx_f(rFace{i}, u, s), Diffy_f(rFace{i}, u, s), 2);
Pface = cell(1, 4);
for i = 1:4
    Pface{i} = rFace{i}(Xg(:), Sg(:));
end
Ecent  = mean(vertcat(Pface{:}), 1);
orient = zeros(1, 4);
for i = 1:4
    orient(i) = sign(mean(sum(rawN(i, Xg(:), Sg(:)) .* (Pface{i} - Ecent), 2)));
end
faceN = @(i,u,s) orient(i) * rawN(i, u, s);               % outward, not unit

% Outward flux through each face: iint F . (r_u x r_s) du ds
flux = zeros(1, 4);
for i = 1:4
    flux(i) = integral2(@(u,s) fluxDensity(i, u, s), -1, 1, 0, 1);
end
flux(abs(flux) < 1e-9) = 0;       % bottom face is exactly 0 (odd in x)

%% Make the initial plots
face = struct('X', {}, 'Y', {}, 'Z', {}, 'shift', {}, 'name', {});
for i = 1:4
    Pf = Pface{i};
    face(i).X = reshape(Pf(:,1), size(Xg));
    face(i).Y = reshape(Pf(:,2), size(Xg));
    face(i).Z = reshape(Pf(:,3), size(Xg));
end
face(1).shift = [0 0 1];          face(1).name = 'Top $z = 1 - x^2$';
face(2).shift = [0 0 -1];         face(2).name = 'Bottom $z = 0$';
face(3).shift = [0 -1 0];         face(3).name = 'Side $y = 0$';
face(4).shift = [0 1 1]/sqrt(2);  face(4).name = 'Slant $y + z = 2$';

% Normal arrows: a few points per face, outward unit normals
[xa, sa] = meshgrid(linspace(-0.7, 0.7, 4), [0.3 0.7]);
xa = xa(:);  sa = sa(:);
for i = 1:4
    face(i).P = rFace{i}(xa, sa);
    face(i).N = faceN(i, xa, sa);
end

hFace = gobjects(1, 4);  hNorm = gobjects(1, 4);  legStr = cell(1, 4);
for i = 1:4
    hFace(i) = surf(ax, face(i).X, face(i).Y, face(i).Z, ...
        'FaceColor', faceCols(i,:), 'EdgeColor', 'none', 'FaceAlpha', 0.9);
    Nu = arrowLen * face(i).N ./ vecnorm(face(i).N, 2, 2);
    hNorm(i) = quiver3(ax, face(i).P(:,1), face(i).P(:,2), face(i).P(:,3), ...
        Nu(:,1), Nu(:,2), Nu(:,3), 0, 'k', 'LineWidth', 1.5, 'Visible', 'off');
    legStr{i} = sprintf('%s: flux $= %.4f$', face(i).name, flux(i));
end

% Edges of the solid (one line object, NaN-separated pieces)
t  = linspace(-1, 1, 200).';  nanRow = [NaN NaN NaN];
edges = [t, 0*t, 1 - t.^2;          nanRow;   % top meets y = 0
         t, 1 + t.^2, 1 - t.^2;     nanRow;   % top meets y + z = 2
         t, 0*t, 0*t;               nanRow;   % bottom meets y = 0
         t, 2 + 0*t, 0*t];                    % bottom meets y + z = 2
hEdges = plot3(ax, edges(:,1), edges(:,2), edges(:,3), 'k', 'LineWidth', 2);

legend(ax, hFace, legStr, 'Location', 'northeast')

%% Plot elements are done - Make pretty
axis(ax, 'equal')
view(ax, 3)
camlight(ax); lighting(ax, 'gouraud')
title(ax, {'$E$: $z = 1 - x^2$, $z = 0$, $y = 0$, $y + z = 2$, $\quad$ $\mathbf{F} = \langle xy,\ y^2 + e^{xz^2},\ \sin(xy) \rangle$', ...
    sprintf('$\\int\\!\\!\\int_S \\mathbf{F}\\cdot d\\mathbf{S} = %.4f$, $\\quad$ $\\int\\!\\!\\int\\!\\!\\int_E \\nabla\\cdot\\mathbf{F}\\,dV = %.4f$', ...
        sum(flux), volInt)})


%% Build UI
NumControls = 2;
btnExplode = app.addControl('button', '', 1, NumControls, @updatePlot, ...
    'Toggle', ["Explode faces", "Join faces"], 'ColorChange', true);
btnNormals = app.addControl('button', '', 2, NumControls, @updatePlot, ...
    'Toggle', ["Show normals", "Hide normals"], 'ColorChange', true);

%% Main Draw update function.
% F . (r_u x r_s) on face i at the points (u, s) (arrays of any shape)
    function v = fluxDensity(i, u, s)
        P = rFace{i}(u(:), s(:));
        N = faceN(i, u(:), s(:));
        v = reshape(F1(P(:,1),P(:,2),P(:,3)).*N(:,1) + F2(P(:,1),P(:,2),P(:,3)).*N(:,2) ...
                  + F3(P(:,1),P(:,2),P(:,3)).*N(:,3), size(u));
    end

    function updatePlot(~, ~)
        d = explodeD * btnExplode.Value;      % 0 when joined
        for j = 1:4
            sh = d * face(j).shift;
            set(hFace(j), 'XData', face(j).X + sh(1), 'YData', face(j).Y + sh(2), ...
                'ZData', face(j).Z + sh(3))
            set(hNorm(j), 'XData', face(j).P(:,1) + sh(1), 'YData', face(j).P(:,2) + sh(2), ...
                'ZData', face(j).P(:,3) + sh(3), 'Visible', onoff(btnNormals.Value))
        end
        set(hEdges, 'Visible', onoff(~btnExplode.Value))   % edges belong to two faces
    end

end
