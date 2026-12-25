function S15_8_Ex3()
%% Spherical Coordinates Example: Region Between a Cone and a Sphere
% The region E lies above the cone z = sqrt(3) r and inside the sphere
% x^2 + y^2 + (z - 1)^2 = 1 (the upper sphere z = 1 + sqrt(1 - r^2)).
% In spherical coordinates it is
%     0 <= theta <= 2*pi,   0 <= phi <= phiMax,   0 <= rho <= rhoMax(phi)
% with phiMax = pi/6 (the cone) and rhoMax(phi) = 2cos(phi) (the sphere).
% Both bounding surfaces are drawn from this parametrization. A point given
% by spherical coordinates (rho, theta, phi) is controlled by sliders, with
% guide lines showing rho (red segment), theta (arc in the xy-plane, with its
% projection and drop line) and phi (arc down from the z-axis).
%
% The point has three coordinates but the mouse only two directions, so each
% coordinate has its own diamond: drag the red one on the point along the
% ray (rho), the green one around the circle (theta), the orange one along
% the arc from the z-axis (phi). The dashed line shows that path while a
% diamond is held. Dragging anywhere else turns the view, the scroll wheel
% zooms.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
rhoMax = @(phi) 2*cos(phi); % outer boundary: the sphere
phiMax = pi/6;              % the cone
rho_val = 1;  theta_val = 0;  phi_val = pi/9;     % initial point, inside E

rhoSliderMax = 2.5;         % slider ranges (a little past the region)
phiSliderMax = pi/2;
rThetaMin = 0.25;           % smallest radius of the theta and phi arcs, so that
rPhiMin   = 0.35;           % their diamonds stay apart when the point is near the origin
rhoColor   = [1 0.1 0.1];
thetaColor = [0 0.6 0];
phiColor   = [0.85 0.4 0];

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Cone and Sphere', 1);
ax = app.ax(1);

axis(ax, 'equal')
view(ax, 3)
xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')

%% Static surfaces from the spherical parametrization
sph2cart3 = @(R, TH, PH) deal(R.*sin(PH).*cos(TH), R.*sin(PH).*sin(TH), R.*cos(PH));

% Sphere: rho = rhoMax(phi), 0 <= phi <= phiMax
[TH, PH] = meshgrid(linspace(0, 2*pi, 100), linspace(0, phiMax, 60));
[xS, yS, zS] = sph2cart3(rhoMax(PH), TH, PH);
surf(ax, xS, yS, zS, 'FaceAlpha', 0.6, 'EdgeColor', 'none');

% Cone: phi = phiMax, 0 <= rho <= rhoMax(phiMax)
[TH, R] = meshgrid(linspace(0, 2*pi, 100), linspace(0, rhoMax(phiMax), 20));
[xC, yC, zC] = sph2cart3(R, TH, phiMax*ones(size(R)));
surf(ax, xC, yC, zC, 'FaceAlpha', 0.6, 'EdgeColor', 'none');

% The region sits inside a window sized from the sphere itself
rWin = 1.1*max(abs([xS(:); yS(:)]));
zWin = 1.1*max(zS(:));
set(ax, 'XLim', rWin*[-1 1], 'YLim', rWin*[-1 1], 'ZLim', [0 zWin])
camlight(ax)
lighting(ax, 'phong')

%% Moving point and guide lines (clipping off so they never get cut)
hRho   = plot3(ax, [0 0], [0 0], [0 0], 'Color', [1 0.1 0.1], 'LineWidth', 5, 'Clipping', 'off');
hProj  = plot3(ax, [0 0], [0 0], [0 0], 'k--', 'LineWidth', 1.5, 'Clipping', 'off');
hDrop  = plot3(ax, [0 0], [0 0], [0 0], 'k--', 'LineWidth', 1.5, 'Clipping', 'off');
hTheta = plot3(ax, NaN, NaN, NaN, 'Color', [0 0.6 0], 'LineWidth', 3, 'Clipping', 'off');
hPhi   = plot3(ax, NaN, NaN, NaN, 'Color', [0.85 0.4 0], 'LineWidth', 3, 'Clipping', 'off');
hPoint = plot3(ax, 0, 0, 0, 'bo', 'MarkerFaceColor', 'b', 'MarkerSize', 10, 'Clipping', 'off');
tRho   = text(ax, 0, 0, 0, '$\rho$',   'FontSize', 20, 'Color', [1 0.1 0.1], 'Clipping', 'off');
tTheta = text(ax, 0, 0, 0, '$\theta$', 'FontSize', 20, 'Color', [0 0.6 0],   'Clipping', 'off');
tPhi   = text(ax, 0, 0, 0, '$\phi$',   'FontSize', 20, 'Color', [0.85 0.4 0], 'Clipping', 'off');

%% Build UI
nC = 3;
s_rho   = app.addControl('slider', '$\rho = $',   1, nC, @updatePlot, 'Default', rho_val,   'Min', 0, 'Max', rhoSliderMax, 'Number_format', '%.2f');
s_theta = app.addControl('slider', '$\theta = $', 2, nC, @updatePlot, 'Default', theta_val, 'Min', 0, 'Max', 2*pi,         'Number_format', 'pi');
s_phi   = app.addControl('slider', '$\phi = $',   3, nC, @updatePlot, 'Default', phi_val,   'Min', 0, 'Max', phiSliderMax, 'Number_format', 'pi');

%% Draggable diamonds, one per coordinate (made here, moved by redraw)
title(ax, 'Drag a diamond to change one coordinate')
hDrag = Drag_Handles_On_Curves(ax, [s_rho s_phi s_theta], ...
    @diamondPoints, @diamondCurve, @updatePlot, ...
    'Colors', [rhoColor; phiColor; thetaColor], 'Snap', [0.5 pi/12 pi/12]);

redraw(rho_val, theta_val, phi_val)

%% Callback
function updatePlot(~, ~)
    redraw(s_rho.Value, s_theta.Value, s_phi.Value)
end

%% Diamonds: rho on the point, phi and theta on the ends of their arcs
function P = diamondPoints()
    P = zeros(3);
    for i = 1:3
        [C, t] = diamondCurve(i);
        val = [s_rho.Value, s_phi.Value, s_theta.Value];
        P(i,:) = interp1(t, C, val(i));
    end
end

% The ray (rho), arc (phi) or circle (theta) diamond i moves on
function [C, t] = diamondCurve(i)
    rho = s_rho.Value;  theta = s_theta.Value;  phi = s_phi.Value;
    switch i
        case 1
            t = linspace(0, rhoSliderMax, 251)';
            C = t*[sin(phi)*cos(theta), sin(phi)*sin(theta), cos(phi)];
        case 2
            t = linspace(0, phiSliderMax, 91)';
            C = phiArcRadius(rho)*[sin(t)*[cos(theta), sin(theta)], cos(t)];
        case 3
            t = linspace(0, 2*pi, 361)';
            C = thetaArcRadius(rho, phi)*[cos(t), sin(t), 0*t];
    end
end

% Radii of the drawn arcs
function r = thetaArcRadius(rho, phi)
    r = max(0.5*rho*sin(phi), rThetaMin);
end

function r = phiArcRadius(rho)
    r = max(0.4*rho, rPhiMin);
end

%% Main Draw update function.
function redraw(rho, theta, phi)
    [px, py, pz] = sph2cart3(rho, theta, phi);
    set(hRho,   'XData', [0 px], 'YData', [0 py], 'ZData', [0 pz])
    set(hPoint, 'XData', px,     'YData', py,     'ZData', pz)
    set(tRho,   'Position', 0.8*[px py pz] + 0.12*[-1 1 0])

    % theta: arc in the xy-plane, plus the projection and drop line
    a  = linspace(0, theta, 40);
    rt = thetaArcRadius(rho, phi);
    set(hTheta, 'XData', rt*cos(a), 'YData', rt*sin(a), 'ZData', zeros(size(a)))
    set(hProj,  'XData', [0 px], 'YData', [0 py], 'ZData', [0 0])
    set(hDrop,  'XData', [px px], 'YData', [py py], 'ZData', [0 pz])
    set(tTheta, 'Position', 1.25*rt*[cos(theta/2) sin(theta/2) 0])

    % phi: arc from the z-axis down to the point, in the vertical plane at theta
    b  = linspace(0, phi, 40);
    rp = phiArcRadius(rho);
    [ax_, ay_, az_] = sph2cart3(rp*ones(size(b)), theta*ones(size(b)), b);
    set(hPhi, 'XData', ax_, 'YData', ay_, 'ZData', az_)
    [lx, ly, lz] = sph2cart3(1.3*rp, theta, phi/2);
    set(tPhi, 'Position', [lx ly lz])
    hDrag.update()
end

end
