function S13_1_Plots_Curves_in_Space()
%% Gallery of curves in 3D (complements Lecture 6 for MA 231). The
%  Previous/Next buttons step through six examples: a helix with its unit
%  tangent vector, two paraboloid-plane intersection curves (shown with
%  both surfaces), a toroidal spiral, a cinquefoil knot and a 3D heart curve
%  (viewed at an angle that hides what it is to start).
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
exampleIdx = 1; % Starting example (1-6)

exampleNames = { ...
    'Helix: Example 5', ...
    'Paraboloid-Plane Intersection: Example 7', ...
    'Paraboloid-Plane Intersection: Practice Problem 1', ...
    'Toroidal Spiral: Example 8', ...
    'Cinquefoil Knot: Practice Problem 2', ...
    '3D Heart Curve: Practice Problem 3'};

% Colors for the surfaces in Example 7 and Practice Problem 1
nCurve   = 1000;   % points along each curve
nContour = 600;    % grid points per side for the intersection curves
surfColor  = [0.2 0.6 0.9];   % paraboloid
planeColor = [0.9 0.6 0.2];   % plane

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure(exampleNames{exampleIdx}, 1);

%% Optional math functions for plot computations
% Points where G(u,v) = 0 on a grid, found numerically as the zero contour
% of G. Returns NaN-separated row vectors (one piece per branch).
    function [u, v] = zeroContour(G, uLim, vLim)
        uv = linspace(uLim(1), uLim(2), nContour);
        vv = linspace(vLim(1), vLim(2), nContour);
        [Ug, Vg] = meshgrid(uv, vv);
        C = contourc(uv, vv, G(Ug, Vg), [0 0]);
        u = [];  v = [];
        k = 1;
        while k < size(C, 2)
            m = C(2, k);
            u = [u, C(1, k+1:k+m), NaN]; %#ok<AGROW>
            v = [v, C(2, k+1:k+m), NaN]; %#ok<AGROW>
            k = k + m + 1;
        end
    end

    function drawExample(idx)
        cla(app.ax)
        legend(app.ax, 'off')
        axis(app.ax, 'normal')
        equalAxes = false;

        switch idx
            case 1  % Helix with the unit tangent vector at the end
                t = linspace(0, 5*pi, nCurve);
                r = @(t) [cos(t); sin(t); t];
                R = r(t);
                plot3(app.ax, R(1,:), R(2,:), R(3,:), 'b', 'LineWidth', 2)

                tp = t(end);
                P  = r(tp);
                T  = Diff_f_unit(r, tp);
                % arrow length relative to the size of the curve
                L = 0.1*max(max(R, [], 2) - min(R, [], 2));
                quiver3(app.ax, P(1), P(2), P(3), L*T(1), L*T(2), L*T(3), 0, 'b', ...
                    'MaxHeadSize', 1, 'LineWidth', 2)
                view(app.ax, 3)

            case 2  % z = x^2 + y^2 meets 2y + z = 3
                [x, y] = meshgrid(linspace(-2.5,2.5,100), linspace(-3.5,1.5,100));

                surf(app.ax, x, y, x.^2 + y.^2, ...
                    'FaceAlpha', 0.3, 'FaceColor', surfColor, 'EdgeColor', 'none')
                surf(app.ax, x, y, 3 - 2*y, ...
                    'FaceAlpha', 0.5, 'FaceColor', planeColor, 'EdgeColor', 'none')
                % Intersection: points where x^2 + y^2 = 3 - 2y, with z = 3 - 2y
                [xi, yi] = zeroContour(@(x, y) x.^2 + y.^2 - (3 - 2*y), [-2.5 2.5], [-3.5 1.5]);
                plot3(app.ax, xi, yi, 3 - 2*yi, 'k', 'LineWidth', 2)

                legend(app.ax, 'Paraboloid: $z = x^2 + y^2$', ...
                    'Plane: $2y + z = 3$', 'Intersection')
                view(app.ax, 3)

            case 3  % 2z = x^2 + y^2 meets z = y
                % Paraboloid z = (x^2 + y^2)/2 and plane z = y
                [x, y] = meshgrid(linspace(-2,2,150), linspace(-1,2.5,150));
                surf(app.ax, x, y, (x.^2 + y.^2)/2, ...
                    'FaceAlpha', 0.3, 'FaceColor', surfColor, 'EdgeColor', 'none')

                surf(app.ax, x, y, y, ...
                    'FaceAlpha', 0.5, 'FaceColor', planeColor, 'EdgeColor', 'none')

                % Intersection: points where (x^2 + y^2)/2 = y, with z = y
                [xi, yi] = zeroContour(@(x, y) (x.^2 + y.^2)/2 - y, [-2 2], [-1 2.5]);
                plot3(app.ax, xi, yi, yi, 'k', 'LineWidth', 2)

                legend(app.ax, 'Paraboloid: $2z = x^2 + y^2$', ...
                    'Plane: $z = y$', 'Intersection')
                view(app.ax, 3)

            case 4  % Toroidal spiral
                t = linspace(0, 2*pi, 2000);
                plot3(app.ax, (3 + cos(8*t)).*cos(t), ...
                              (3 + cos(8*t)).*sin(t), ...
                              sin(8*t), 'r', 'LineWidth', 2)
                view(app.ax, 45, 25)

            case 5  % Cinquefoil knot (closes after t = 4*pi)
                t = linspace(0, 4*pi, 2000);
                plot3(app.ax, (2 + cos(2.5*t)).*cos(t), ...
                              (2 + cos(2.5*t)).*sin(t), ...
                              sin(2.5*t), 'r', 'LineWidth', 2)
                view(app.ax, 30, 60)   % high enough to see the five lobes
                equalAxes = true;

            case 6  % 3D heart curve
                t = linspace(0, 2*pi, 200);
                plot3(app.ax, 16*sin(t).^3, ...
                              13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t), ...
                              2.5*sin(t), 'r', 'LineWidth', 2)
                view(app.ax, 45, 25)   % hides what it is to start
                equalAxes = true;
        end

        Pretty_Plot(app.ax)
        if equalAxes
            axis(app.ax, 'equal')
        end
        title(app.ax, exampleNames{idx})
        app.fig.Name = exampleNames{idx};
    end

%% Make the initial plots
drawExample(exampleIdx)

%% Build UI
NumControls = 2;
app.addPrevNext(1, NumControls, numel(exampleNames), @drawExample);
app.galleryIdx = exampleIdx;
end
