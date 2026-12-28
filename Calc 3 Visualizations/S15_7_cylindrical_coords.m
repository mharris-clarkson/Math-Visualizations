function S15_7_cylindrical_coords()
%% Cylindrical Coordinates Region
% Draws the six bounding surfaces of the cylindrical "box"
% rmin <= r <= rmax, thetamin <= theta <= thetamax, zmin <= z <= zmax,
% with sliders for each bound. The surfaces are see-through so the inside
% of the region stays visible.
%
% Drag the diamonds on the ends of the region to change its bounds too: red
% ones move along a ray (r), green ones around a circle (theta), blue ones
% up and down (z). The dashed line shows that path while a diamond is held.
% Dragging anywhere else turns the view, the scroll wheel zooms.
% Buttons at the bottom turn to the 3D view or to the xy, yz or xz plane.
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
close all
%% User parameters for math objects
rmin = 0;  rmax = 2;
thetamin = 0;  thetamax = pi/2;
zmin = 0;  zmax = 2;
nr = 40; nt = 60; nz = 40;   % grid points per direction
opacity = 0.7;               % opacity of the surfaces 
rColor     = [1 0.1 0.1];    % diamonds on r_min and r_max
thetaColor = [0 0.6 0];      % diamonds on theta_min and theta_max
zColor     = [0.1 0.3 1];    % diamonds on z_min and z_max
%% ==== Below this we build the UI, compute math, and wire up controls ====
run('setup.m')
app = uiFigure('Cylindrical Coordinates', 1);
ax = app.ax(1);
Pretty_Plot(ax)
title(ax,'Cylindrical Coordinates (drag the diamonds)')
axis(ax, 'equal')
view(ax, 3)
colormap(ax, parula)
%% Static graphics
mk = @() surf(ax, NaN(2), NaN(2), NaN(2), NaN(2), 'EdgeColor', 'none', ...
    'FaceColor', 'interp', 'FaceAlpha', opacity);
hBot = mk(); hTop = mk(); hOut = mk(); hIn = mk(); hTmin = mk(); hTmax = mk();
camlight(ax)
lighting(ax, 'gouraud')
hDrag = [];                  % the diamonds, made below the sliders
%% Build UI
nC = 6;
s1 = app.addControl('slider', '$r_{min} = $',       1, nC, @updatePlot, 'Default', rmin,     'Min', 0,  'Max', 5,    'Number_format', '%.2f');
s2 = app.addControl('slider', '$r_{max} = $',       2, nC, @updatePlot, 'Default', rmax,     'Min', 0,  'Max', 5,    'Number_format', '%.2f');
s3 = app.addControl('slider', '$\theta_{min} = $',  3, nC, @updatePlot, 'Default', thetamin, 'Min', 0,  'Max', 2*pi, 'Number_format', 'pi');
s4 = app.addControl('slider', '$\theta_{max} = $',  4, nC, @updatePlot, 'Default', thetamax, 'Min', 0,  'Max', 2*pi, 'Number_format', 'pi');
s5 = app.addControl('slider', '$z_{min} = $',       5, nC, @updatePlot, 'Default', zmin,     'Min', -5, 'Max', 5,    'Number_format', '%.2f');
s6 = app.addControl('slider', '$z_{max} = $',       6, nC, @updatePlot, 'Default', zmax,     'Min', -5, 'Max', 5,    'Number_format', '%.2f');
% Keep each min slider at or below its max slider
app.linkMinMax(s1, s2);
app.linkMinMax(s3, s4);
app.linkMinMax(s5, s6);
redraw(rmin, rmax, thetamin, thetamax, zmin, zmax)
View_Buttons(app, ax, ax.View);
%% Draggable diamonds on the ends of the region
hDrag = Drag_Handles_On_Curves(ax, [s2 s1 s4 s3 s6 s5], ...
    @diamondPoints, @diamondCurve, @updatePlot, ...
    'Colors', [rColor; rColor; thetaColor; thetaColor; zColor; zColor], ...
    'Snap', [0.5 0.5 pi/12 pi/12 0.5 0.5]);
    % One row per diamond: r_max, r_min (middle of the top arcs), theta_max,
    % theta_min (middle of the flat walls), z_max, z_min (top and bottom edge
    % of the theta_min wall)
    function P = diamondPoints()
        r  = (s1.Value + s2.Value)/2;            % middle of the region
        th = (s3.Value + s4.Value)/2;
        z  = (s5.Value + s6.Value)/2;
        P = [cyl(s2.Value, th, s6.Value)
             cyl(s1.Value, th, s6.Value)
             cyl(r, s4.Value, z)
             cyl(r, s3.Value, z)
             cyl(r, s3.Value, s6.Value)
             cyl(r, s3.Value, s5.Value)];
    end
    % The ray (r), circle (theta) or vertical line (z) diamond i moves on
    function [C, t] = diamondCurve(i)
        r  = (s1.Value + s2.Value)/2;
        th = (s3.Value + s4.Value)/2;
        z  = (s5.Value + s6.Value)/2;
        if i <= 2
            t = linspace(s1.Min, s1.Max, 501)';
            C = cyl(t, th, s6.Value);
        elseif i <= 4
            t = linspace(s3.Min, s3.Max, 361)';
            C = cyl(r, t, z);
        else
            t = linspace(s5.Min, s5.Max, 1001)';
            C = cyl(r, s3.Value, t);
        end
    end
%% Callback
    function updatePlot(~, ~)
        redraw(s1.Value, s2.Value, s3.Value, s4.Value, s5.Value, s6.Value)
    end
%% Main Draw update function.
    function redraw(rmin, rmax, thmin, thmax, zmin, zmax)
        r  = linspace(rmin, rmax, nr);
        th = linspace(thmin, thmax, nt);
        z  = linspace(zmin, zmax, nz);
        % Top & bottom (colored by r)
        [R, TH] = meshgrid(r, th);
        X = R.*cos(TH);  Y = R.*sin(TH);
        setSurf(hBot, X, Y, zmin*ones(size(X)), R)
        setSurf(hTop, X, Y, zmax*ones(size(X)), R)
        % Outer & inner cylinders (colored by z)
        [TH, Z] = meshgrid(th, z);
        setSurf(hOut, rmax*cos(TH), rmax*sin(TH), Z, Z)
        setSurf(hIn,  rmin*cos(TH), rmin*sin(TH), Z, Z)
        % Theta walls (colored by r)
        [R, Z] = meshgrid(r, z);
        setSurf(hTmin, R*cos(thmin), R*sin(thmin), Z, R)
        setSurf(hTmax, R*cos(thmax), R*sin(thmax), Z, R)

        xlim(ax,[-5,5])
        ylim(ax,[-5,5])
        zlim(ax,[-5,5])
        if ~isempty(hDrag), hDrag.update(), end
        drawnow limitrate
    end
end
%% Stateless helpers
% Points (x, y, z), one per row, from cylindrical coordinates
function P = cyl(r, th, z)
o = 0*(r + th + z);
P = [r.*cos(th) + o, r.*sin(th) + o, z + o];
end
function setSurf(h, X, Y, Z, C)
set(h, 'XData', X, 'YData', Y, 'ZData', Z, 'CData', C)
end