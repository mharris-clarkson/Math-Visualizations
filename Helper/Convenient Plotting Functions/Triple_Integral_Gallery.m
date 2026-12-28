function Triple_Integral_Gallery(ex, name)
%% Interactive gallery of solids for triple integrals, and of surfaces
% Shared engine of S15_5_Examples, S15_6_Examples, S15_7_Examples and
% S15_8_Examples: they list their surfaces or solids and this file draws
% them. Run one of those instead.
%
% Previous/Next change the example. The surfaces are see-through, so that a
% point inside the solid stays visible. Its three coordinates are Cartesian,
% cylindrical or spherical, and each one has a slider and a diamond: drag a
% diamond to change that coordinate only. The dashed line shows the path of
% the diamond while it is held. Dragging anywhere else turns the view, the
% scroll wheel zooms.
% Buttons at the bottom turn to the 3D view or to the xy, yz or xz plane.
%
%% Syntax
%
% Triple_Integral_Gallery(ex, 'Name of the window')
%
% ex is a struct array with one entry per example:
%   title  - first line of the title, with the number of the example
%   about  - second line of the title: the solid that is shown
%   coords - 'cartesian' (x,y,z), 'cylindrical' (r,theta,z) or
%            'spherical' (rho,theta,phi). With 'none' in every example there
%            is no point: only the surfaces are shown, range and start are []
%   range  - 3 x 2, smallest and largest value of each coordinate
%   start  - the three coordinates of the point at the start
%   aspect - data aspect ratio ([1 1 1] = equal axes)
%   view   - [azimuth, elevation] at the start
%   faces  - rows of {X, Y, Z, colour, name in the legend}. Matrices are
%            drawn as a surface, vectors as a flat polygon
%   edges  - rows of {x, y, z}: the curves where the faces meet
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

%% User parameters
opacity = 0.35;                       % opacity of the surfaces
red = [1 0.1 0.1];  green = [0 0.6 0];  blue = [0.1 0.3 1];  orange = [0.85 0.4 0];

% Name, format, snapping step of the diamonds and colour of each coordinate
sys.cartesian   = struct('name', {{'x', 'y', 'z'}}, 'format', {{'%.2f', '%.2f', '%.2f'}}, ...
    'snap', [0.5 0.5 0.5], 'color', [red; green; blue]);
sys.cylindrical = struct('name', {{'r', '\theta', 'z'}}, 'format', {{'%.2f', 'pi', '%.2f'}}, ...
    'snap', [0.5 pi/12 0.5], 'color', [red; green; blue]);
sys.spherical   = struct('name', {{'\rho', '\theta', '\phi'}}, 'format', {{'%.2f', 'pi', 'pi'}}, ...
    'snap', [0.5 pi/12 pi/12], 'color', [red; green; orange]);
sys.none        = struct('name', {{}}, 'format', {{}}, 'snap', [], 'color', []);

%% ==== Below this we build the UI, compute math, and wire up controls ====
app = uiFigure(name, 1);
ax  = app.ax(1);
xlabel(ax, '$x$'); ylabel(ax, '$y$'); zlabel(ax, '$z$')
ax.Toolbar.Visible = 'off';           % it would cover the title, and dragging turns the view

% Things that belong to the current example (set by drawExample)
E = ex(1);  C = sys.(E.coords);
seg = gobjects(1, 3);  txt = gobjects(1, 3);  hDash = [];  hPoint = [];  hDrag = [];

%% Build UI
nC = 5;
nS = numel(C.name);                   % 3 coordinates, or 0 if only surfaces are shown
s  = gobjects(1, nS);
for c = 1:nS
    s(c) = app.addControl('slider', ['$' C.name{c} ' = $'], nC + 1 - c, nC, @updatePlot, ...
        'Default', E.start(c), 'Min', E.range(c,1), 'Max', E.range(c,2), 'Number_format', C.format{c});
end
app.addPrevNext(1, nC, numel(ex), @drawExample);
V = View_Buttons(app, ax, E.view);
axPosition = [0.24 0.23 0.54 0.59];   % room for the legend, the title and the controls
permanent  = allchild(ax);            % what stays when the example changes
drawExample(1)

%% Draw example k: the solid, the point and its diamonds
function drawExample(k)
    hDrag = [];                       % updatePlot waits until all is ready
    delete(setdiff(allchild(ax), permanent))
    E = ex(k);
    C = sys.(E.coords);
    for i = 1:nS, setSlider(i), end

    % The solid
    n = size(E.faces, 1);
    h = gobjects(1, n);
    for i = 1:n
        [X, Y, Z, col, label] = E.faces{i,:};
        style = {'FaceColor', col, 'FaceAlpha', opacity, 'EdgeColor', 'none', 'DisplayName', label};
        if isvector(X)
            h(i) = patch(ax, 'XData', X, 'YData', Y, 'ZData', Z, style{:});
        else
            h(i) = surf(ax, X, Y, Z, style{:}, 'FaceLighting', 'gouraud');
        end
    end
    for i = 1:size(E.edges, 1)
        plot3(ax, E.edges{i,:}, 'k', 'LineWidth', 1.5)
    end

    % Limits: the solid and the origin, with some room around them
    lims = zeros(3, 2);
    for i = 1:3
        v = cellfun(@(A) A(:), E.faces(:,i), 'UniformOutput', false);
        v = [0; vertcat(v{:})];
        lims(i,:) = [min(v) max(v)] + 0.05*(max(v) - min(v))*[-1 1];
    end
    set(ax, 'Position', axPosition, 'XLim', lims(1,:), 'YLim', lims(2,:), 'ZLim', lims(3,:), ...
        'CameraPositionMode', 'auto', 'CameraTargetMode', 'auto', 'CameraViewAngleMode', 'auto')
    daspect(ax, E.aspect)
    V.reset(E.view)
    camlight(ax, 'headlight')         % (the last example's light is deleted)
    material(ax, [0.6 0.4 0])

    title(ax, {E.title, E.about})
    lgd = legend(ax, h, 'AutoUpdate', 'off', 'Interpreter', 'latex', 'Location', 'northwest');
    lgd.Units = 'normalized';
    lgd.Position(1:2) = [0.01, 0.825 - lgd.Position(4)];   % left of the solid

    if nS == 0                        % dragging only turns the view: one hidden diamond that can't be grabbed
        H = Drag_Handles_On_Curves(ax, ax, @() [0 0 0], @(~) [], @() [], 'GrabRadius', 0);
        H.markers.Visible = 'off';
        return
    end

    % The point and one coloured piece per coordinate
    hDash = plot3(ax, NaN, NaN, NaN, 'k--', 'LineWidth', 1.5, 'Clipping', 'off');
    for i = 1:3
        seg(i) = plot3(ax, NaN, NaN, NaN, 'Color', C.color(i,:), 'LineWidth', 4, 'Clipping', 'off');
        txt(i) = text(ax, 0, 0, 0, ['$' C.name{i} '$'], 'FontSize', 22, 'Color', C.color(i,:), 'Clipping', 'off');
    end
    hPoint = plot3(ax, NaN, NaN, NaN, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 9, 'Clipping', 'off');

    % Made last, so that clicks on the new surfaces reach the axes
    hDrag = Drag_Handles_On_Curves(ax, s, @diamondPoints, @diamondCurve, @updatePlot, ...
        'Colors', C.color, 'Snap', C.snap);
    updatePlot()
end

% Give slider i the name, range, format and starting value of this example
function setSlider(i)
    isPi = strcmp(C.format{i}, 'pi');
    step = 0.01*diff(E.range(i,:));
    if isPi, step = pi/12; end
    s(i).UserData.name   = ['$' C.name{i} ' = $'];
    s(i).UserData.format = C.format{i};
    s(i).UserData.label.FontSize = 18 - 4.5*isPi;
    s(i).UserData.step   = step(isPi);        % angles land on pi/12
    app.UpdateUISlider(s(i), E.start(i), 'Min', E.range(i,1), 'Max', E.range(i,2))
    s(i).SliderStep = min([1 5]*step/diff(E.range(i,:)), 1);
    s(i).UserData.updateLabel(true)
end

%% Callback
function updatePlot(~, ~)
    if isempty(hDrag), return, end            % the example is still being built
    q = [s.Value];
    P = toXYZ(q);
    F = [P(1) P(2) 0];                        % below or above the point, where z = 0
    set(hPoint, 'XData', P(1), 'YData', P(2), 'ZData', P(3))
    switch E.coords
        case 'cartesian'                      % along x, then along y, then up
            A = [P(1) 0 0];
            setLine(seg(1), [0 0 0; A])
            setLine(seg(2), [A; F])
            setLine(seg(3), [F; P])
            mid = [A/2; (A + F)/2; (F + P)/2];
        case 'cylindrical'                    % out along r, around by theta, up
            a = linspace(0, q(2), 60)';
            setLine(seg(1), [0 0 0; F])
            setLine(seg(2), thetaRadius()*[cos(a) sin(a) 0*a])
            setLine(seg(3), [F; P])
            side = 0.12*E.range(1,2)*[-sin(q(2)) cos(q(2)) 0];   % r goes on the side without theta
            mid = [0.6*F + side; 1.25*thetaRadius()*[cos(q(2)/2) sin(q(2)/2) 0]; (F + P)/2];
        case 'spherical'                      % out along rho, around by theta, down by phi
            a = linspace(0, q(2), 60)';
            b = linspace(0, q(3), 60)';
            u = [cos(q(2)) sin(q(2))];
            setLine(seg(1), [0 0 0; P])
            setLine(seg(2), thetaRadius()*[cos(a) sin(a) 0*a])
            setLine(seg(3), phiRadius()*[sin(b)*u cos(b)])
            setLine(hDash, [0 0 0; F; P])
            mid = [0.8*P; 1.25*thetaRadius()*[cos(q(2)/2) sin(q(2)/2) 0]; ...
                1.3*phiRadius()*[sin(q(3)/2)*u cos(q(3)/2)]];
    end
    off = 0.03*[diff(ax.XLim) -diff(ax.YLim) diff(ax.ZLim)];   % names beside the lines
    for i = 1:3, txt(i).Position = mid(i,:) + off; end
    hDrag.update()
    drawnow limitrate
end

%% Diamonds: where they are and the curve each one moves on
function D = diamondPoints()
    q = [s.Value];
    P = toXYZ(q);
    switch E.coords
        case 'cartesian'
            D = [P(1) 0 0; P(1) P(2) 0; P];
        case 'cylindrical'
            D = [P(1) P(2) 0; thetaRadius()*[cos(q(2)) sin(q(2)) 0]; P];
        case 'spherical'
            D = [P; thetaRadius()*[cos(q(2)) sin(q(2)) 0]; ...
                phiRadius()*[sin(q(3))*[cos(q(2)) sin(q(2))] cos(q(3))]];
    end
end

function [K, t] = diamondCurve(i)
    q = [s.Value];
    P = toXYZ(q);
    t = linspace(E.range(i,1), E.range(i,2), 361)';
    o = 0*t;
    switch sprintf('%s %d', E.coords, i)
        case 'cartesian 1'
            K = [t o o];
        case 'cartesian 2'
            K = [P(1)+o t o];
        case {'cartesian 3', 'cylindrical 3'}
            K = [P(1)+o P(2)+o t];
        case 'cylindrical 1'
            K = [t*cos(q(2)) t*sin(q(2)) o];
        case {'cylindrical 2', 'spherical 2'}
            K = thetaRadius()*[cos(t) sin(t) o];
        case 'spherical 1'
            K = t*[sin(q(3))*cos(q(2)) sin(q(3))*sin(q(2)) cos(q(3))];
        case 'spherical 3'
            K = phiRadius()*[sin(t)*[cos(q(2)) sin(q(2))] cos(t)];
    end
end

%% Small helpers
% Cartesian coordinates of the point
function P = toXYZ(q)
    switch E.coords
        case 'cartesian',   P = q;
        case 'cylindrical', P = [q(1)*cos(q(2)) q(1)*sin(q(2)) q(3)];
        case 'spherical',   P = q(1)*[sin(q(3))*cos(q(2)) sin(q(3))*sin(q(2)) cos(q(3))];
    end
end

% Radii of the arcs. They have a smallest size, so that the diamonds stay
% apart when the point is near the origin
function r = thetaRadius()
    r = s(1).Value;
    if strcmp(E.coords, 'spherical'), r = r*sin(s(3).Value); end
    r = max(0.5*r, 0.12*E.range(1,2));
end

function r = phiRadius()
    r = max(0.4*s(1).Value, 0.17*E.range(1,2));
end

end

%% Stateless helper
function setLine(h, P)
set(h, 'XData', P(:,1), 'YData', P(:,2), 'ZData', P(:,3))
end
