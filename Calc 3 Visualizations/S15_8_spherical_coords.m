function S15_8_spherical_coords()
%% Spherical Coordinates Region
% Draws the bounding surfaces of the spherical "box"
% rhomin <= rho <= rhomax, thetamin <= theta <= thetamax,
% phimin <= phi <= phimax, with sliders for each bound.
%
% Drag the diamonds on the ends of the region to change its bounds too: red
% ones move along a ray (rho), green ones around a circle (theta), orange
% ones along an arc down from the z-axis (phi). The dashed line shows that
% path while a diamond is held. Dragging anywhere else turns the view, the
% scroll wheel zooms.
% Buttons at the bottom turn to the 3D view or to the xy, yz or xz plane.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.

close all

%% User parameters for math objects
rhomin = 0;  rhomax = 2;
thetamin = 0;  thetamax = pi/2;
phimin = 0;  phimax = pi/2;
nrho = 40; nt = 60; np = 40;   % grid points per direction
tol = 1e-6;                    % hide surfaces this close to degenerate
rhoColor   = [1 0.1 0.1];      % diamonds on rho_min and rho_max
thetaColor = [0 0.6 0];        % diamonds on theta_min and theta_max
phiColor   = [0.85 0.4 0];     % diamonds on phi_min and phi_max

%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Spherical Coordinates', 1);
ax = app.ax(1);
title(ax,'Spherical Coordinates (drag the diamonds)')
Pretty_Plot(ax)
axis(ax, 'equal')
view(ax, 3)
colormap(ax, parula)

%% Static graphics
mk = @(varargin) surf(ax, NaN(2), NaN(2), NaN(2), NaN(2), 'EdgeColor', 'none', 'FaceColor', 'interp', varargin{:});
hOut  = mk('FaceAlpha', 0.5);
hIn   = mk();
hTmin = mk();  hTmax = mk();
hPmin = mk();  hPmax = mk();
camlight(ax)
lighting(ax, 'gouraud')
hDrag = [];                    % the diamonds, made below the sliders

%% Build UI
nC = 6;
s1 = app.addControl('slider', '$\rho_{min} = $',   1, nC, @updatePlot, 'Default', rhomin,   'Min', 0, 'Max', 5,    'Number_format', '%.2f');
s2 = app.addControl('slider', '$\rho_{max} = $',   2, nC, @updatePlot, 'Default', rhomax,   'Min', 0, 'Max', 5,    'Number_format', '%.2f');
s3 = app.addControl('slider', '$\theta_{min} = $', 3, nC, @updatePlot, 'Default', thetamin, 'Min', 0, 'Max', 2*pi, 'Number_format', 'pi');
s4 = app.addControl('slider', '$\theta_{max} = $', 4, nC, @updatePlot, 'Default', thetamax, 'Min', 0, 'Max', 2*pi, 'Number_format', 'pi');
s5 = app.addControl('slider', '$\phi_{min} = $',   5, nC, @updatePlot, 'Default', phimin,   'Min', 0, 'Max', pi,   'Number_format', 'pi');
s6 = app.addControl('slider', '$\phi_{max} = $',   6, nC, @updatePlot, 'Default', phimax,   'Min', 0, 'Max', pi,   'Number_format', 'pi');
% Keep each min slider at or below its max slider
app.linkMinMax(s1, s2);
app.linkMinMax(s3, s4);
app.linkMinMax(s5, s6);

redraw(rhomin, rhomax, thetamin, thetamax, phimin, phimax)

View_Buttons(app, ax, ax.View);

%% Draggable diamonds on the ends of the region
hDrag = Drag_Handles_On_Curves(ax, [s2 s1 s4 s3 s6 s5], ...
    @diamondPoints, @diamondCurve, @updatePlot, ...
    'Colors', [rhoColor; rhoColor; thetaColor; thetaColor; phiColor; phiColor], ...
    'Snap', [0.5 0.5 pi/12 pi/12 pi/12 pi/12]);
    % One row per diamond: rho_max, rho_min (middle of the spheres), theta_max,
    % theta_min (middle of the flat walls), phi_max, phi_min (edges of the
    % theta_min wall, a little further out to keep them apart)
    function P = diamondPoints()
        rho = (s1.Value + s2.Value)/2;           % middle of the region
        th  = (s3.Value + s4.Value)/2;
        ph  = (s5.Value + s6.Value)/2;
        P = [sph(s2.Value, th, ph)
             sph(s1.Value, th, ph)
             sph(rho, s4.Value, ph)
             sph(rho, s3.Value, ph)
             sph(phiRho(), s3.Value, s6.Value)
             sph(phiRho(), s3.Value, s5.Value)];
    end
    % The ray (rho), circle (theta) or arc (phi) diamond i moves on
    function [C, t] = diamondCurve(i)
        rho = (s1.Value + s2.Value)/2;
        th  = (s3.Value + s4.Value)/2;
        ph  = (s5.Value + s6.Value)/2;
        if i <= 2
            t = linspace(s1.Min, s1.Max, 501)';
            C = sph(t, th, ph);
        elseif i <= 4
            t = linspace(s3.Min, s3.Max, 361)';
            C = sph(rho, t, ph);
        else
            t = linspace(s5.Min, s5.Max, 181)';
            C = sph(phiRho(), s3.Value, t);
        end
    end
    % Radius the phi diamonds sit at
    function rho = phiRho()
        rho = s1.Value + 0.75*(s2.Value - s1.Value);
    end

%% Callback
    function updatePlot(~, ~)
        redraw(s1.Value, s2.Value, s3.Value, s4.Value, s5.Value, s6.Value)
    end

%% Main Draw update function.
    function redraw(rmin, rmax, thmin, thmax, pmin, pmax)
        rho = linspace(rmin, rmax, nrho);
        th  = linspace(thmin, thmax, nt);
        ph  = linspace(pmin, pmax, np);

        % Outer & inner spheres (colored by rho)
        [TH, PH] = meshgrid(th, ph);
        setSphere(hOut, rmax*ones(size(TH)), TH, PH, rmax*ones(size(TH)))
        setSphere(hIn,  rmin*ones(size(TH)), TH, PH, rmin*ones(size(TH)))

        % Theta walls
        [R, PH] = meshgrid(rho, ph);
        setSphere(hTmin, R, thmin*ones(size(R)), PH, R)
        setSphere(hTmax, R, thmax*ones(size(R)), PH, R)

        % Phi walls (cones)
        [R, TH] = meshgrid(rho, th);
        setSphere(hPmin, R, TH, pmin*ones(size(R)), R)
        setSphere(hPmax, R, TH, pmax*ones(size(R)), R)

        thetaWalls = abs(thmax - thmin) > tol && abs(thmax - thmin - 2*pi) > tol;
        set(hOut,  'Visible', onoff(rmax > tol))
        set(hIn,   'Visible', onoff(rmin > tol))
        set([hTmin hTmax], 'Visible', onoff(thetaWalls))
        set(hPmin, 'Visible', onoff(pmin > tol))
        set(hPmax, 'Visible', onoff(pmax < pi - tol))

        xlim(ax,[-4,4])
        ylim(ax,[-4,4])
        zlim(ax,[-5,5])
        if ~isempty(hDrag), hDrag.update(), end
        drawnow limitrate
    end

end

%% Stateless helpers
% Points (x, y, z), one per row, from spherical coordinates
function P = sph(rho, th, ph)
P = [rho.*sin(ph).*cos(th), rho.*sin(ph).*sin(th), rho.*cos(ph) + 0*th];
end

function setSphere(h, R, TH, PH, C)
set(h, 'XData', R.*sin(PH).*cos(TH), 'YData', R.*sin(PH).*sin(TH), ...
    'ZData', R.*cos(PH), 'CData', C)
end

