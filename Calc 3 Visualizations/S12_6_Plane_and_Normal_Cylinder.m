function S12_6_Plane_and_Normal_Cylinder()
%% Script showing a cylinder and its normal plane.
% Allows the user to move sliders to change the angles for the cylinder
% with locks for angles that are not useful
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% Cross-section of the cylinder: any closed curve x(s), y(s). A circle here;
% a triangle would be x = [0 -0.5 0.5], y = [1/sqrt(3) -1/(2*sqrt(3)) -1/(2*sqrt(3))].
sCurve = linspace(0,1,200);
x = cos(2*pi*sCurve);
y = sin(2*pi*sCurve);
half = 2;     % cylinder length and plane size: from -half to half

% initial angles
theta0 = 0;
phi0   = 0;

%% ==== Below this we build the UI, compute the needed math functions for future updates and update ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure("Cylinder with Normal Plane",1);

%% Optional math functions for plot computations
view(app.ax,65,40);

% Compute normal vector for plane (column)
    function n = normal_to_plane(theta,phi)
        n = [cos(theta)*sin(phi); ...
            sin(theta)*sin(phi); ...
            cos(phi) ];
        n = n / norm(n);
    end

% Compute cylinder and plane data: e1, e2 span the plane with normal n and
% the cylinder is the curve T (drawn in that plane) swept along n
    function [Xc, Yc, Zc, Xp, Yp, Zp, Xint, Yint, Zint] = cylinder_and_plane(n)
        if abs(n(3)) < 0.9
            ref = [0;0;1];
        else
            ref = [0;1;0];
        end
        e1 = cross(n, ref);
        e1 = e1 / norm(e1);
        e2 = cross(n, e1);
        e2 = e2 / norm(e2);

        P = T * [e1 e2].';                  % curve points in 3D (N x 3)
        Xint = P(:,1);  Yint = P(:,2);  Zint = P(:,3);

        % Cylinder: the curve shifted along n to each end (N x 2)
        L  = [-half, half];
        Xc = P(:,1) + n(1)*L;
        Yc = P(:,2) + n(2)*L;
        Zc = P(:,3) + n(3)*L;

        % Plane through the origin spanned by e1 and e2
        Xp = U*e1(1) + V*e2(1);
        Yp = U*e1(2) + V*e2(2);
        Zp = U*e1(3) + V*e2(3);
    end


%% ============== Make the initial plots =================================
T = [x(:), y(:)];
T = [T; T(1,:)];      % close the curve
[U,V] = meshgrid([-half half]);

n = normal_to_plane(theta0,phi0);
Normal_vec = quiver3(app.ax,0,0,0, ...
    n(1), n(2), n(3), ...
    1, 'r','LineWidth',4,'MaxHeadSize',0.2);
Normal_vec_text = text(app.ax, ...
    n(1), n(2), n(3), ...
    '$\vec n$', 'color','r', ...
    'FontSize',18);

[Xc, Yc, Zc, Xp, Yp, Zp, Xint, Yint, Zint] = cylinder_and_plane(n);

hCyl = surf(app.ax,Xc,Yc,Zc, ...
    'FaceAlpha',0.5, ...
    'FaceColor',[0.85 0.4 0.1], ...
    'EdgeColor','none');

hPlane = surf(app.ax, Xp, Yp, Zp, ...
    'FaceAlpha',0.9, ...
    'EdgeColor','none', ...
    'FaceColor',[0.2 0.6 0.9]);

hInt = plot3(app.ax, Xint, Yint, Zint, ...
    'b','LineWidth', 2);

plot_xyz_axis(app.ax, 1, 1, 1)

legend(app.ax,'Normal Vector to Plane','Cylinder','Plane','Intersection of Cylinder and Plane', ...
    'Location', 'northwest');

lim = half + 0.5;
xlim(app.ax, [-lim,lim])
ylim(app.ax, [-lim,lim])
zlim(app.ax, [-lim,lim])

%% Build UI
title(app.ax,app.fig.Name)
NumControls = 2;
thetaSlider = app.addControl('slider', '$\theta = $', 1, NumControls,  @update,...
    'Default',theta0,'Min',0,'Max',2*pi,'Number_format','pi');

phiSlider = app.addControl('slider', '$\phi = $', 2, NumControls,  @update,...
    'Default',phi0,'Min',0,'Max',2*pi,'Number_format','pi');

update()

%% Main Draw update function. All initial plot functions are updated below.
    function update(~,~)
        theta = thetaSlider.Value;
        phi   = phiSlider.Value;

        % Hide theta when n is along the z-axis (it does nothing there)
        if  abs(cos(phi)) > 1-1e-6
            newVis = "off";
        else
            newVis = "on";
        end
        if ~strcmp(thetaSlider.Visible, newVis)
            thetaSlider.Visible = newVis;
            app.UpdateUISlider(thetaSlider, thetaSlider.Value);
        end

        n = normal_to_plane(theta,phi);
        set(Normal_vec, 'UData',n(1), 'VData',n(2), 'WData',n(3))
        set(Normal_vec_text, 'Position', [n(1), n(2), n(3)])

        [Xc, Yc, Zc, Xp, Yp, Zp, Xint, Yint, Zint] = cylinder_and_plane(n);
        set(hCyl, 'XData',Xc, 'YData',Yc, 'ZData',Zc)
        set(hPlane, 'XData',Xp, 'YData',Yp, 'ZData',Zp)
        set(hInt, 'XData',Xint, 'YData',Yint, 'ZData',Zint)
    end
end