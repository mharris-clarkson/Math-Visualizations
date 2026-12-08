function S12_6_Conic_Sections()
%% Script showing the classical 2D conic sections and their intersection
% origins
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
close all;

%% Load helper functions for cleaner code
run('setup.m')

%% ================== User parameters =====================
% Cone parameters: x^2 + y^2 = r_ratio^2 z^2
h = 1;          % reference height of cone for slope
r_base = 1;     % base radius
r_ratio = r_base/h;
% Plane parameters
z0 = 5;          % plane initially passes through z = z0
theta = 0;       % initial angle
z_max = 25;      % Max for Z (also sets x and y)

% Critical tilt of the plane: at |theta| = alpha the plane is parallel to
% a line on the cone (parabola). The cone is x^2+y^2 = r_ratio^2 z^2, so its
% sides have slope dz/dr = h/r_base and alpha = atan(h/r_base).
alpha = atan(1/r_ratio);
degenTol = 1e-1;   % |z0| below this counts as a plane through the vertex
angTol   = 1e-3;   % angle tolerance (radians) for "circle" and "parabola"

% Presets for the buttons, all derived from alpha: tilt theta and height z0
zNear = 1;         % a plane close to the vertex
zFar  = z0;        % a plane further away
presets = struct( ...
    'name',  {"Point", "Circle", "Ellipse", "Parabola", "Hyperbola", "Line"}, ...
    'theta', {0,        0,        0.9*alpha, alpha,      alpha + (pi/2 - alpha)/2, alpha}, ...
    'z0',    {0,        zFar,     zNear,     zFar,       zFar,        0});
nFrames = 12;      % frames used to glide the sliders to a preset

% Grid in the plane's own coordinates (a, b) used to find the intersection
Na = 401;  Nb = 401;

%% ========== Code below here is for making the visualizations ============

%% Build figure object and open full screen
app = uiFigure('Conic Sections: Cone and Plane Intersection',1);

%% Axes
title(app.ax, app.fig.Name);
Num_GUI = 2 + numel(presets);

thetaSlider = app.addControl('slider', '$\theta = $ ', 1, Num_GUI, @updatePlot,...
    'Number_format','pi','Min',-pi/2,'Max',pi/2,'Default',theta);

ZSlider = app.addControl('slider', '$z_0 = $ ', 2, Num_GUI, @updatePlot,...
    'Min',-10,'Max',10,'Default',z0);

%% Buttons for preset conic sections
presetBtns = gobjects(1, numel(presets));
for k = 1:numel(presets)
    presetBtns(k) = app.addControl('button', presets(k).name, 2 + k, Num_GUI, ...
        @(~,~) goToPreset(k), 'ColorChange', true);
end

%% Plotting elements: Create initial plots and store handles
% Compute cone
[Phi, Z] = meshgrid(linspace(0,2*pi,50),...
    linspace(-z_max,z_max,3));
Xc = r_ratio*abs(Z).*cos(Phi);
Yc = r_ratio*abs(Z).*sin(Phi);
Zc = Z;

surf(app.ax,Xc,Yc,Zc,'FaceAlpha',0.7,'FaceColor',[0.2 0.6 0.9],'EdgeColor','none');

% Plane (corners are set in updatePlot to fill the axis box)
planeSurf = surf(app.ax,zeros(2),zeros(2),zeros(2),'FaceAlpha',0.9,'FaceColor',[1 0.4 0],'EdgeColor','none');

%% Intersection curve (filled in by updatePlot)
Intersect = plot3(app.ax, NaN, NaN, NaN, 'k','LineWidth',2);

%% Clean and update
Pretty_Plot(app.ax);
xlim(app.ax,z_max*[-1, 1]);
ylim(app.ax,z_max*[-1, 1]);
zlim(app.ax,z_max*[-1, 1]);
view(app.ax,120, 40)
updatePlot();

%% Callbacks
% Glide both sliders to a preset, then snap them exactly onto it
    function goToPreset(k)
        th0 = thetaSlider.Value;  zz0 = ZSlider.Value;
        for fr = 1:nFrames
            u = fr/nFrames;
            thetaSlider.Value = th0  + (presets(k).theta - th0 )*u;
            ZSlider.Value     = zz0 + (presets(k).z0    - zz0)*u;
            updatePlot();
            drawnow limitrate
        end
        app.UpdateUISlider(thetaSlider, presets(k).theta);
        app.UpdateUISlider(ZSlider,     presets(k).z0);
        updatePlot()
    end

    function updatePlot(~,~)
        theta = thetaSlider.Value;
        z0    = ZSlider.Value;
        c = cos(theta);  sn = sin(theta);

        % The plane passes through (0,0,z0) with normal n = [0 sin(theta) cos(theta)].
        % In its own coordinates (a,b): p = [a, b cos(theta), z0 - b sin(theta)].
        % Keep b between the values where the plane leaves the axis box.
        bLim = [-Inf Inf];
        if abs(c) > 1e-9
            bLim = [-1 1]*z_max/abs(c);
        end
        if abs(sn) > 1e-9
            b12  = ([-1 1]*z_max + z0)/sn;
            bLim = [max(bLim(1), min(b12)), min(bLim(2), max(b12))];
        end
        aLim = z_max*[-1 1];

        % Plane drawn exactly over the box
        [Ap, Bp] = meshgrid(aLim, bLim);
        set(planeSurf, 'XData', Ap, 'YData', Bp*c, 'ZData', z0 - Bp*sn);

        % Intersection with the cone F = x^2 + y^2 - r^2 z^2 = 0, found
        % numerically as the zero contour of F on the plane's grid
        av = linspace(aLim(1), aLim(2), Na);
        bv = linspace(bLim(1), bLim(2), Nb).';
        F  = av.^2 + (bv.^2*c^2 - r_ratio^2*(z0 - bv*sn).^2);
        C  = contourc(av, bv.', F, [0 0]);
        if isempty(C)
            % Touching only (a point or a double line): F >= 0 never changes
            % sign, so take a level just above 0 (about two grid cells)
            dl = 2*(av(2) - av(1));
            C  = contourc(av, bv.', F, dl^2*[1 1]);
        end
        [x, y, z] = contourToLine(C, c, sn, z0);
        set(Intersect, 'XData', x, 'YData', y, 'ZData', z);

        % Classify by |theta| and z0 (same z0 tolerance as before)
        for iB = 1:numel(presetBtns), presetBtns(iB).UserData.setColor(0); end
        if abs(z0) < degenTol % plane through the vertex: degenerate conics
            if abs(abs(theta) - alpha) < angTol
                conicType = 'Line';
                kOn = 6;
            elseif abs(theta) < alpha
                conicType = 'Point';
                kOn = 1;
            else
                conicType = 'Two Intersecting Lines';
                kOn = 6;
            end
        else
            if abs(theta) < angTol
                conicType = 'Circle';
                kOn = 2;
            elseif abs(abs(theta) - alpha) < angTol
                conicType = 'Parabola';
                kOn = 4;
            elseif abs(theta) < alpha
                conicType = 'Ellipse';
                kOn = 3;
            else
                conicType = 'Hyperbola';
                kOn = 5;
            end
        end
        presetBtns(kOn).UserData.setColor(1);

        title(app.ax,sprintf('Cone and Plane Intersection: %s',conicType),'FontSize',18);
    end

%% ========================================================================
% Helper functions
% Turn the contourc matrix (several pieces, each with a header column) into
% one NaN-separated 3D line in the plane [a, b cos, z0 - b sin]
    function [x, y, z] = contourToLine(C, c, sn, z0)
        a = [];  b = [];
        kc = 1;
        while kc < size(C, 2)
            m = C(2, kc);
            a = [a, C(1, kc+1:kc+m), NaN]; %#ok<AGROW>
            b = [b, C(2, kc+1:kc+m), NaN]; %#ok<AGROW>
            kc = kc + m + 1;
        end
        if isempty(a), a = NaN; b = NaN; end
        x = a;
        y = b*c;
        z = z0 - b*sn;
    end
end
