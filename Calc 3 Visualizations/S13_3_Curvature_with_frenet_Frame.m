function S13_3_Curvature_with_frenet_Frame()
%% 3D Curvature visualization with the Frenet frame (T, N, B vectors),
%  osculating circle, normal plane, and osculating plane. Supports toggling
% between two curves.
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
tlims = [0, pi];
t0    = pi/2;

% Sizes relative to the extent (largest side) of the curve's bounding box
vecFrac   = 0.25;   % T, N, B arrows
dirFrac   = 0.15;   % direction arrow at the end of the curve
planeFrac = 0.25;   % half-size of the normal and osculating planes
padFrac   = 0.3;    % axis padding around the curve

% Starting toggle state
Constant_curve     = true;
ShowOscCircle      = false;
ShowNormalPlane    = false;
ShowOscPlane       = false;

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('3D Curvature and Frenet Frame', 1);
axis(app.ax, 'equal')
view(app.ax, 3)

%% Optional math functions for plot computations
    function r = get_curve(t)
        if Constant_curve
            r = [cos(3*t), sin(3*t), 3*t/(2*pi)];
        else
            r = [(1./(pi + 0.5*pi*sin(6*t))) .* cos(2*t), ...
                 (1./(pi + 0.5*pi*sin(6*t))) .* sin(2*t), ...
                 t];
        end
    end

    function [r1, r2] = FD_approx(t)
        r1 = Diff_f(@get_curve, t);
        r2 = Diff2_f(@get_curve, t);
    end

%% Make the initial plots
hCurve = plot3(app.ax, NaN, NaN, NaN, 'b', 'LineWidth', 2);
hDir   = quiver3(app.ax, 0, 0, 0, 0, 0, 0, ...
    0.1,'b','AutoScale','off','LineWidth',2,'MaxHeadSize',1);
hPt    = plot3(app.ax, NaN, NaN, NaN, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 8);
hT     = quiver3(app.ax, 0,0,0, 0,0,0, 0, 'r', 'LineWidth', 2);
hN     = quiver3(app.ax, 0,0,0, 0,0,0, 0, 'm', 'LineWidth', 2);
hB     = quiver3(app.ax, 0,0,0, 0,0,0, 0, 'c', 'LineWidth', 2);
hCirc  = plot3(app.ax, NaN, NaN, NaN, 'k--', 'LineWidth', 2, 'Visible', 'off');
hNormP = surf(app.ax, NaN(10), NaN(10), NaN(10), 'FaceAlpha', 0.2, ...
    'EdgeColor', 'none', 'FaceColor', 'g', 'Visible', 'off');
hOscP  = surf(app.ax, NaN(10), NaN(10), NaN(10), 'FaceAlpha', 0.2, ...
    'EdgeColor', 'none', 'FaceColor', 'y', 'Visible', 'off');
legend(app.ax, [hT, hN, hB], ...
    {'$\vec{T}$ (unit tangent)', '$\vec{N}$ (unit normal)', '$\vec{B} = \vec{T}\times\vec{N}$'}, 'FontSize', 16, 'AutoUpdate', 'off')

% Sizes that depend on the curve are set by plot_curve
extent = 1;  uP = [];  vP = [];
th = linspace(0, 2*pi, 100)';

tFine = linspace(tlims(1), tlims(2), 600)';   % sampled curve, shared with the drag code
rMat  = [];

    function plot_curve()
        rMat  = get_curve(tFine);
        set(hCurve, 'XData', rMat(:,1), 'YData', rMat(:,2), 'ZData', rMat(:,3));
        % Curve size, plane grid and fixed axis limits for this curve
        lo = min(rMat, [], 1);  hi = max(rMat, [], 1);
        extent = max(hi - lo);
        hw     = extent*(0.5 + padFrac);
        c      = (lo + hi)/2;
        set(app.ax, 'XLim', c(1) + hw*[-1 1], 'YLim', c(2) + hw*[-1 1], 'ZLim', c(3) + hw*[-1 1])
        [uP, vP] = meshgrid(linspace(-planeFrac*extent, planeFrac*extent, 10));

        % direction arrow at the end of the curve (tangent r'(tmax))
        tmax  = tlims(2);
        point = get_curve(tmax);
        vec   = Diff_f(@get_curve, tmax);
        vec   = dirFrac*extent*vec/norm(vec);
        set(hDir, 'XData', point(1), 'YData', point(2), 'ZData', point(3), ...
            'UData', vec(1), 'VData', vec(2), 'WData', vec(3));
    end

    function update_frenet(t)
        r  = get_curve(t);
        [r1, r2] = FD_approx(t);

        kappa = norm(cross(r1, r2)) / norm(r1)^3;
        T = r1 / norm(r1);
        B = cross(r1, r2); B = B / norm(B);
        N = cross(B, T);

        vecScale = vecFrac*extent; % vector display scale

        set(hPt, 'XData', r(1), 'YData', r(2), 'ZData', r(3));
        set(hT, 'XData', r(1), 'YData', r(2), 'ZData', r(3), 'UData', T(1)*vecScale, 'VData', T(2)*vecScale, 'WData', T(3)*vecScale);
        set(hN, 'XData', r(1), 'YData', r(2), 'ZData', r(3), 'UData', N(1)*vecScale, 'VData', N(2)*vecScale, 'WData', N(3)*vecScale);
        set(hB, 'XData', r(1), 'YData', r(2), 'ZData', r(3), 'UData', B(1)*vecScale, 'VData', B(2)*vecScale, 'WData', B(3)*vecScale);

        % Osculating circle: radius 1/kappa, centre r + N/kappa, in the T-N plane
        if ShowOscCircle && kappa > 1e-10
            R      = 1 / kappa;
            center = r + R*N;
            C      = center + R*(cos(th)*(-N) + sin(th)*T);
            set(hCirc, 'XData', C(:,1), 'YData', C(:,2), 'ZData', C(:,3), 'Visible', 'on');
        else
            set(hCirc, 'Visible', 'off');
        end

        % Normal plane: spanned by N and B
        if ShowNormalPlane
            set(hNormP, 'XData', r(1) + uP*N(1) + vP*B(1), ...
                        'YData', r(2) + uP*N(2) + vP*B(2), ...
                        'ZData', r(3) + uP*N(3) + vP*B(3), 'Visible', 'on');
        else
            set(hNormP, 'Visible', 'off');
        end

        % Osculating plane: spanned by T and N
        if ShowOscPlane
            set(hOscP, 'XData', r(1) + uP*T(1) + vP*N(1), ...
                       'YData', r(2) + uP*T(2) + vP*N(2), ...
                       'ZData', r(3) + uP*T(3) + vP*N(3), 'Visible', 'on');
        else
            set(hOscP, 'Visible', 'off');
        end

        title(app.ax, {sprintf('3D Curvature and Frenet Frame: $\\kappa = %.4f$', kappa), 'Drag the diamond along the curve, or empty space to turn the view'})
    end

plot_curve();
update_frenet(t0);

%% Build UI
NumControls = 5;

tSlider = app.addControl('slider', '$t = $', 1, NumControls, @updateSlider, ...
    'Default', t0, 'Min', tlims(1), 'Max', tlims(2), 'Number_format', '%.2f');

    function updateSlider(~, ~)
        update_frenet(tSlider.Value);
    end

% Dragging: the diamond snaps to the sampled t nearest the mouse ray, empty space turns the view
Drag_Point_On_Curve(app.ax, @getCurvePts, tFine, @moveToT, ...
    'TLims', [tSlider.Min tSlider.Max], 'DragEndFcn', @refreshLabel, 'RestFcn', @refreshLabel, ...
    'Point', hPt, 'Color', [1 1 0]);
tLabel = tic;   % time of the last slider label refresh

    function P = getCurvePts()
        P = rMat;   % current curve (@() rMat would keep the first one)
    end

    function moveToT(t, ~, ~, ~)
        % Set the value directly (UpdateUISlider redraws in full, which is
        % jerky). The label is slow, so refresh it at most 10 times a second.
        tSlider.UserData.holdLabel = true;
        tSlider.Value = t;
        update_frenet(t);
        if toc(tLabel) > 0.1
            refreshLabel(true)
            tLabel = tic;
        end
        drawnow limitrate
    end

    function refreshLabel(hold)
        if nargin < 1, hold = false; end         % called with no input on mouse release
        tSlider.UserData.holdLabel = hold;
        tSlider.UserData.updateLabel(true)
    end

app.addControl('button', '', 2, NumControls, @toggleCurve, ...
    'ColorChange', false, 'Toggle', ["Curve: Helix (Constant Curvature)", "Curve: Varying Curvature"]);
    function toggleCurve(src, ~)
        Constant_curve = ~logical(src.Value);
        plot_curve();
        update_frenet(tSlider.Value);
    end

app.addControl('button', '', 3, NumControls, @toggleCircle, ...
    'ColorChange', true, 'Toggle', ["Show Osculating Circle", "Hide Osculating Circle"]);
    function toggleCircle(src, ~)
        ShowOscCircle = logical(src.Value);
        update_frenet(tSlider.Value);
    end

app.addControl('button', '', 4, NumControls, @toggleNormalPlane, ...
    'ColorChange', true, 'Toggle', ["Show Normal Plane", "Hide Normal Plane"]);
    function toggleNormalPlane(src, ~)
        ShowNormalPlane = logical(src.Value);
        update_frenet(tSlider.Value);
    end

app.addControl('button', '', 5, NumControls, @toggleOscPlane, ...
    'ColorChange', true, 'Toggle', ["Show Osculating Plane", "Hide Osculating Plane"]);
    function toggleOscPlane(src, ~)
        ShowOscPlane = logical(src.Value);
        update_frenet(tSlider.Value);
    end
end
