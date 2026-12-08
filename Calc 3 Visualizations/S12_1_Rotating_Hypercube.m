function S12_1_Rotating_Hypercube()
%% A 4D hypercube (tesseract) centred at the origin, rotated in 4D and shown
%  in 3D by a perspective projection along the w axis. The slider sets the
%  rotation angle theta and the Play button animates it. Each plane button
%  turns the rotation in one of the six coordinate planes of R^4 (xy, xz,
%  xw, yz, yw, zw) on or off. Try only the xw-plane: the "inner" cube
%  swings out and becomes the "outer" one, the 4D analogue of a square
%  turning edge-on. The distance slider moves the 4D viewer: close up the
%  perspective is strong, far away the inner and outer cubes overlap.
%  Edges are coloured by the axis they are parallel to, as in
%  S12_1_Rotating_Cube, so the w-edges (purple) join the two cubes.
%  The vertices, edges and rotation planes are all built from the
%  dimension n (this file uses n = 4, S12_1_Rotating_Cube uses n = 3).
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
% Dimension: n = 3 is a cube, n = 4 a hypercube (tesseract)
n = 4;

% Rotation planes. Row [i j] rotates axis i toward axis j (all pairs).
planeAxes = nchoosek(1:n, 2);
startOn   = [1 2; 1 3; 1 4; 2 4];   % planes that start switched on

% Perspective projection R^n -> R^3 (viewer on the last axis at w = distance)
distance0   = 2;        % starting viewer distance
distanceMin = 1.5;      % must stay above 1 (the largest |w| of a vertex)
distanceMax = 6;

% Animation
theta0      = 0;        % starting angle (radians)
dTheta      = 2*pi/400; % radians per frame at speed 1 (400 frames per full turn)
speedMin    = 0.25;     % range of the speed slider (multiplies dTheta)
speedMax    = 4;
framePeriod = 0.03;     % seconds between frames (raise on slow computers)

% Look
if n <= 4
    axisNames = string(num2cell('xyzw'));   % x, y, z, w
    axisNames = axisNames(1:n);
else
    axisNames = compose('x_{%d}', 1:n);
end
edgeColors = [0.85 0.33 0.10;   % edges parallel to x
              0.00 0.45 0.74;   % edges parallel to y
              0.47 0.67 0.19;   % edges parallel to z
              0.49 0.18 0.56];  % edges parallel to w
if n > 4, edgeColors = lines(n); end
lineWidth  = 2;

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Rotating Hypercube', 1);

%% Optional math functions for plot computations
% Rotation by angle t in the plane of axes i and j of R^n
    function R = planeRotation(i, j, t)
        R = eye(n);
        R([i j], [i j]) = [cos(t) -sin(t); sin(t) cos(t)];
    end

% All active plane rotations, applied in list order
    function R = totalRotation(t)
        R = eye(n);
        for iP = find(planeOn)
            R = planeRotation(planeAxes(iP,1), planeAxes(iP,2), t) * R;
        end
    end

% Perspective projection R^n -> R^3, one dimension at a time, from a viewer
% on the last axis at distance dist (nothing to do for n = 3). The factor
% (dist - 1) keeps the picture inside [-1,1]^3 for every distance.
    function P3 = project(P, dist)
        for k = size(P,2):-1:4
            P = P(:,1:k-1) .* ((dist - 1) ./ (dist - P(:,k)));
        end
        P3 = P;
    end

% Line data for a set of edges, NaN-separated so each colour is one line
    function [X, Y, Z] = edgeLines(P, E)
        gap = nan(size(E,1), 1);
        X = reshape([P(E(:,1),1) P(E(:,2),1) gap].', [], 1);
        Y = reshape([P(E(:,1),2) P(E(:,2),2) gap].', [], 1);
        Z = reshape([P(E(:,1),3) P(E(:,2),3) gap].', [], 1);
    end

%% Precompute math for updates
% Vertices: every 0/1 string of length n, centred at the origin
vertices = (dec2bin(0:2^n-1) - '0') - 0.5;
nPlanes  = size(planeAxes, 1);
planeOn0 = ismember(planeAxes, startOn, 'rows').';
planeOn  = planeOn0;
projectOn = n > 3;   % the distance slider only matters above 3D

% Edges: pairs of vertices that differ in exactly one coordinate
pairs  = nchoosek(1:size(vertices,1), 2);
differ = vertices(pairs(:,1),:) ~= vertices(pairs(:,2),:);
edges  = pairs(sum(differ, 2) == 1, :);

% Group the edges by the axis they are parallel to
[~, edgeDir] = max(vertices(edges(:,1),:) ~= vertices(edges(:,2),:), [], 2);
edgesByDir   = cell(1, n);
for d = 1:n
    edgesByDir{d} = edges(edgeDir == d, :);
end

%% ============== Make the initial plots =================================
proj = project(vertices * totalRotation(theta0).', distance0);

hEdges = gobjects(1, n);
for d = 1:n
    [X, Y, Z] = edgeLines(proj, edgesByDir{d});
    hEdges(d) = plot3(app.ax, X, Y, Z, 'Color', edgeColors(d,:), 'LineWidth', lineWidth);
end
legend(app.ax, hEdges, compose('edges parallel to $%s$', axisNames(:)), ...
    'Location', 'northeast')

hTitle = title(app.ax, app.fig.Name);

axis(app.ax, 'equal')
axis(app.ax, [-1 1 -1 1 -1 1])
view(app.ax, 3)
axis(app.ax, 'off')

%% Animation state
animTimer = timer('ExecutionMode', 'fixedRate', ...
    'Period',   framePeriod, ...
    'BusyMode', 'drop', ...
    'TimerFcn', @timerStep);

app.fig.DeleteFcn = @(~,~) cleanupTimer();

%% Build UI
NumControls = 3 + projectOn + nPlanes;
ic = 0;

ic = ic + 1;
thetaSlider = app.addControl('slider', '$\theta = $', ic, NumControls, @updatePlot, ...
    'Default', theta0, 'Min', 0, 'Max', 2*pi, 'Number_format', 'pi');

if projectOn
    ic = ic + 1;
    distSlider = app.addControl('slider', 'Viewer distance $d = $', ic, NumControls, @updatePlot, ...
        'Default', distance0, 'Min', distanceMin, 'Max', distanceMax);
end

ic = ic + 1;
speedSlider = app.addControl('slider', 'Speed $= $', ic, NumControls, @(~,~) [], ...
    'Default', 1, 'Min', speedMin, 'Max', speedMax, 'Step', 0.25, ...
    'AddToEnd', '$\times$');

ic = ic + 1;
app.addControl('button', 'Play', ic, NumControls, @togglePlay, ...
    'Toggle', ["Play", "Pause"], 'ColorChange', true);

planeButtons = gobjects(1, nPlanes);
for p = 1:nPlanes
    planeButtons(p) = app.addControl('button', ...
        ['Rotate in $' planeName(p) '$-plane'], ic + p, NumControls, ...
        @planeToggled, 'ColorChange', true);
    planeButtons(p).Value = double(planeOn0(p));
end

updateTitle();
updatePlot();

%% Functions for UI elements
% Name of plane p, e.g. xw
    function s = planeName(p)
        s = char(join(axisNames(planeAxes(p,:)), ''));
    end

% Turn a rotation plane on or off
    function planeToggled(~, ~)
        planeOn = logical([planeButtons.Value]);
        updateTitle();
        updatePlot();
    end

% Title lists the active planes
    function updateTitle()
        names = arrayfun(@(p) ['$' planeName(p) '$'], find(planeOn), ...
            'UniformOutput', false);
        if isempty(names)
            hTitle.String = 'Rotating Hypercube (no rotation plane selected)';
        else
            hTitle.String = ['Rotating Hypercube in the ' strjoin(names, ', ') ' plane(s)'];
        end
    end

% Play/Pause
    function togglePlay(src, ~)
        if ~isvalid(animTimer), return, end
        if src.Value && strcmp(animTimer.Running, 'off')
            start(animTimer);
        elseif ~src.Value && strcmp(animTimer.Running, 'on')
            stop(animTimer);
        end
    end

% One animation frame: advance the slider and redraw
    function timerStep(~, ~)
        if ~isvalid(app.fig), cleanupTimer(); return, end
        thetaSlider.Value = mod(thetaSlider.Value + dTheta*speedSlider.Value, 2*pi);
        updatePlot();
    end

    function cleanupTimer()
        if isvalid(animTimer)
            stop(animTimer);
            delete(animTimer);
        end
    end

%% Main Draw update function. All initial plot functions are updated below.
    function updatePlot(~, ~)
        rotated = vertices * totalRotation(thetaSlider.Value).';
        if projectOn
            proj = project(rotated, distSlider.Value);
        else
            proj = rotated;
        end
        for dim = 1:n
            [X, Y, Z] = edgeLines(proj, edgesByDir{dim});
            set(hEdges(dim), 'XData', X, 'YData', Y, 'ZData', Z)
        end
    end
end
