function S14_8_Lagrange_Multipliers()
%% Lagrange multipliers: optimize f such that g = k, by dragging a point.
%  Drag the magenta point along the red constraint g = k. The gray curves
%  are level curves of f and the blue one is the level curve through the
%  point (dashed). As the point moves, f changes whenever the constraint crosses the
%  level curves of f. At a constrained max or min the constraint only
%  touches the blue level curve, so the two gradients (both perpendicular
%  to their curves) line up: grad f = lambda * grad g.
%
%  All gray curves look alike and are labelled with their value of f.
%  Their values are evenly spaced and include those of the candidates, but
%  nothing marks which: the class has to look for the tangencies.
%
%  The right plot is f along the constraint as a 1D graph. Its flat spots
%  are exactly the points where the gradients are parallel. The point can be
%  dragged there as well. It snaps to a flat spot when it is very near, and
%  the title then gives lambda.
%
%  "Show Candidates" marks every candidate with a yellow star and tells
%  which ones are the max and min, so the class can look for them first. Previous / Next change the
%  example. "3D View" shows the surface z = f with the constraint lifted
%  onto it (the mouse then turns the plot instead of moving the point).
%
%  The gradient arrows only show directions: they are drawn with fixed
%  lengths so both are readable at every point.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below. Each example has
%   f, g     functions of (x,y) (elementwise), optimized on the curve g = k
%   x, y     a parametrization of the curve g = k for t in tlims
%   t0       starting parameter of the magenta point (not a candidate)
%   inside   true when the constraint is g <= k (the edge and its inside)
%   xlims, ylims, gText (position of the constraint's name)
%   names    text for the titles: {f, its formula, first and second
%            variable, the constraint, the parametrization}
%   step     spacing of the values of f of the gray level curves (the values
%            of the candidates must be a whole number of steps apart)
%   fmt      format of the numbers on the gray level curves
%   ray      [from; to]: a segment the curve labels are placed on, f should
%            increase along it
%   note     title of the right plot while the candidates are shown ('' for none)
ex = struct([]);

ex(1).f = @(x,y) x.^2 + 4*y.^2;      % max 4 at (0,+-1), min 1 at (+-1,0)
ex(1).g = @(x,y) x.^2 + y.^2;
ex(1).k = 1;
ex(1).x = @(t) cos(t);
ex(1).y = @(t) sin(t);
ex(1).tlims = [0, 2*pi];
ex(1).t0 = 0.8;
ex(1).inside = false;
ex(1).xlims = [-2.4, 2.4];
ex(1).ylims = [-2, 2];
ex(1).gText = [-1.5, -1.35];
ex(1).names = {'f', 'x^2+4y^2', 'x', 'y', 'x^2+y^2=1', '(\cos t,\,\sin t)'};
ex(1).step = 1;
ex(1).fmt  = '%g';
ex(1).ray  = [0 0; 2.4 -1.1];
ex(1).note = '';

ex(2).f = @(x,y) x + 2*y;            % max 4 at (2,1), min -4 at (-2,-1)
ex(2).g = @(x,y) x.^2 + 4*y.^2;
ex(2).k = 8;
ex(2).x = @(t) sqrt(8)*cos(t);
ex(2).y = @(t) sqrt(2)*sin(t);
ex(2).tlims = [0, 2*pi];
ex(2).t0 = 1.9;
ex(2).inside = false;
ex(2).xlims = [-4.2, 4.2];
ex(2).ylims = [-3.5, 3.5];
ex(2).gText = [2.3, -1.6];
ex(2).names = {'f', 'x+2y', 'x', 'y', 'x^2+4y^2=8', '(\sqrt{8}\cos t,\,\sqrt{2}\sin t)'};
ex(2).step = 2;
ex(2).fmt  = '%g';
ex(2).ray  = [-2 -3.3; 2 3.3];
ex(2).note = '';

ex(3).f = @(x,y) 2*x.^2 + y.^2 - 2*y;  % max 9 at (+-sqrt(3),-1), min -1 at (0,1) inside
ex(3).g = @(x,y) x.^2 + y.^2;
ex(3).k = 4;
ex(3).x = @(t) 2*cos(t);
ex(3).y = @(t) 2*sin(t);
ex(3).tlims = [0, 2*pi];
ex(3).t0 = 0.5;
ex(3).inside = true;
ex(3).xlims = [-4.8, 4.8];
ex(3).ylims = [-4, 4];
ex(3).gText = [-3.4, 2.9];
ex(3).names = {'f', '2x^2+y^2-2y', 'x', 'y', 'x^2+y^2\le 4', '(2\cos t,\,2\sin t)'};
ex(3).step = 1;
ex(3).fmt  = '%g';
ex(3).ray  = [0 1; 4.6 3.85];
ex(3).note = '';

ex(4).f = @(r,h) pi*r.^2.*h;         % min at r = 2.4048*sqrt(3/2), h = pi*sqrt(3)
ex(4).g = @(r,h) (2.4048./r).^2 + (pi./h).^2;
ex(4).k = 1;
ex(4).x = @(t) 2.4048./cos(t);
ex(4).y = @(t) pi./sin(t);
ex(4).tlims = [0.3833, 1.2489];
ex(4).t0 = 1.0;
ex(4).inside = false;
ex(4).xlims = [0, 7.6];
ex(4).ylims = [1.2, 8.4];
ex(4).gText = [6.5, 2.6];
ex(4).names = {'V', '\pi r^2h', 'r', 'h', '\left(\frac{2.4048}{r}\right)^2+\left(\frac{\pi}{h}\right)^2=1', ...
    '\left(\frac{2.4048}{\cos t},\,\frac{\pi}{\sin t}\right)'};
ex(4).step = 50;
ex(4).fmt  = '%.1f';
ex(4).ray  = [1 1.5; 7.3 8.1];
ex(4).note = 'No maximum: $V\to\infty$ at both ends';

nSpan     = 1;      % gray level curves reach this many ranges of f (on the constraint) past it
numGap    = 0.055;  % least distance between curve labels (fraction of the plot height)
snapFrac  = 0.012;  % snap to a candidate within this fraction of the plot width
lenF      = 0.20;   % length of the grad f arrow (fraction of the plot height)
lenG      = 0.125;   % length of the grad g arrow
nCurve    = 1201;   % samples of the constraint (dragging moves between them)
nGrid     = 161;    % grid points per direction for level curves and surface
titleWait = 0.15;   % seconds between title updates while dragging (LaTeX is slow)
view3D    = [-35, 30];              % [azimuth elevation] of the 3D view
colF      = [0.00 0.25 0.90];       % f, its level curve and gradient
colG      = [0.88 0.05 0.05];       % g, the constraint and its gradient
colLevel  = [0.70 0.70 0.70];       % the other level curves
colNum    = [0.40 0.40 0.40];       % their labels (darker, to be read on a projector)
colCand   = [1.00 0.85 0.00];       % the candidates

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plots and all UI elements
app = uiFigure('Lagrange Multipliers', 2);
axM = app.ax(1);      % map: constraint and level curves
axT = app.ax(2);      % f along the constraint

%% State shared by the functions below
E     = ex(1);        % current example
t     = E.t0;         % parameter of the point
tFine = [];  rFine = [];            % samples of the constraint
cand  = struct();     % candidates of the current example
side  = 1;            % which side of the arrows their labels are on
wasFlat = [];         % last state of the right title (it is only redrawn when it changes)
tTitle  = tic;        % time since the last title update
turning = false;      % true while the camera moves
outer   = {};         % plot positions, kept while dragging (see moveTo)
zFloor  = 0;          % height of the flat picture in the 3D view

%% Make the initial plots
% Flat picture (drawn on the floor in the 3D view), back to front
hRegion = patch(axM, NaN, NaN, NaN, colG, 'FaceAlpha', 0.08, 'EdgeColor', 'none');
[~, hGray]  = contour(axM, [0 1], [0 1], [0 1; 1 2], [0.5 1], 'LineColor', colLevel, 'LineWidth', 1);
hNums   = hggroup(axM, 'HitTest', 'off', 'PickableParts', 'none');   % labels of the gray curves
hSpot   = plot3(axM, NaN, NaN, NaN, '.', 'Color', colLevel, 'MarkerSize', 26, 'Visible', 'off');
[~, hLevel] = contour(axM, [0 1], [0 1], [0 1; 1 2], [0.5 0.5], 'LineColor', colF, 'LineWidth', 2, 'LineStyle', '--');
hCurve  = plot3(axM, NaN, NaN, NaN, 'Color', colG, 'LineWidth', 4);
hSurf   = surf(axM, zeros(2), zeros(2), zeros(2), 'EdgeColor', 'none', 'FaceAlpha', 0.65, 'Visible', 'off');
hLift   = plot3(axM, NaN, NaN, NaN, 'Color', colG, 'LineWidth', 4, 'Visible', 'off');
hStem   = plot3(axM, NaN, NaN, NaN, 'mo--', 'LineWidth', 2, 'Visible', 'off', ...
    'MarkerFaceColor', 'm', 'MarkerEdgeColor', 'k', 'MarkerSize', 12);
hGradF  = quiver3(axM, 0, 0, 0, 0, 0, 0, 0, 'Color', colF, 'LineWidth', 5, 'MaxHeadSize', 0.5);
hGradG  = quiver3(axM, 0, 0, 0, 0, 0, 0, 0, 'Color', colG, 'LineWidth', 3, 'MaxHeadSize', 0.8);
hPt     = plot3(axM, NaN, NaN, NaN, 'o', 'MarkerFaceColor', 'm', 'MarkerEdgeColor', 'k', ...
    'MarkerSize', 16, 'LineWidth', 1);
txt     = {'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle'};
hTextF  = text(axM, 0, 0, 0, '$\nabla f$', 'Color', colF, 'FontSize', 26, txt{:});
hTextG  = text(axM, 0, 0, 0, '$\nabla g$', 'Color', colG, 'FontSize', 26, txt{:});
hTextC  = text(axM, 0, 0, 0, '', 'Color', colG, 'FontSize', 22, ...
    'BackgroundColor', 'w', 'Margin', 1, txt{:});
colormap(axM, Pretty_Colormap('thermal'))

% f along the constraint
hInside = plot(axT, NaN, NaN, 'k--', 'LineWidth', 2, 'Visible', 'off');
hGraph  = plot(axT, NaN, NaN, 'Color', colF, 'LineWidth', 3);
hTan    = plot(axT, NaN, NaN, 'm-', 'LineWidth', 3);
hDot    = plot(axT, NaN, NaN, 'o', 'MarkerFaceColor', 'm', 'MarkerEdgeColor', 'k', ...
    'MarkerSize', 16, 'LineWidth', 1);

% Candidates (hidden until the button is pressed). Their labels are made
% by drawExample because their number changes with the example
stars   = {'kp', 'MarkerFaceColor', colCand, 'MarkerSize', 24, 'LineWidth', 1.5, 'Visible', 'off'};
hCandM  = plot3(axM, NaN, NaN, NaN, stars{:}, 'Clipping', 'off');
hCandT  = plot(axT, NaN, NaN, stars{:});
hLabels = gobjects(0);

% Small diamonds on the points that can be dragged, in front of everything
dia     = {'kd', 'MarkerFaceColor', 'w', 'MarkerSize', 7, 'LineWidth', 0.75, 'HitTest', 'off', 'PickableParts', 'none'};
hDiaM   = plot3(axM, NaN, NaN, NaN, dia{:});
hDiaT   = plot(axT, NaN, NaN, dia{:});

%% Build UI
NumControls = 4;
app.addPrevNext(1, NumControls, numel(ex), @drawExample, 'colOrRow', 'row');
btnShow = app.addControl('button', '', 3, NumControls, @showCandidates, ...
    'ColorChange', true, 'colOrRow', 'row', 'Toggle', ["Show Candidates", "Hide Candidates"]);
btnView = app.addControl('button', '', 4, NumControls, @toggleView, ...
    'colOrRow', 'row', 'Toggle', ["3D View", "Top View"]);

% The axes toolbars would cover the titles on a small screen
axM.Toolbar.Visible = 'off';
axT.Toolbar.Visible = 'off';

% The map gets more of the window than the graph
axM.Position([1 3]) = [0.05 0.50];
axT.Position([1 3]) = [0.63 0.35];

drawExample(1)
Fit_Axes_To_Titles(app)
setView(false)

% The right graph can be dragged too: only the mouse's t matters there
Drag_Point_On_Curve(axT, @graphPoints, @curveParams, @(tNew, ~, ~, ~) moveTo(tNew), ...
    'DragEndFcn', @endDrag, 'RestFcn', @() updatePlot())

% Keep the candidates in front of the surface while the 3D view turns
addlistener(axM, {'View', 'CameraPosition'}, 'PostSet', @(~,~) placeLabels(strcmp(hSurf.Visible, 'on')));

%% Functions for UI elements
    % Current samples for the dragging. These are nested functions because
    % @() rFine would keep the samples of the first example forever
    function P = curvePoints(),  P = rFine;             end
    function P = graphPoints(),  P = [tFine, 0*tFine];  end
    function T = curveParams(),  T = tFine;             end

    % Called on every mouse move. Snaps to a candidate that is very near
    function moveTo(tNew)
        d = hypot(cand.x - E.x(tNew), cand.y - E.y(tNew));
        [dMin, i] = min(d);
        if ~isempty(dMin) && dMin < snapFrac*diff(E.xlims)
            % A closed curve can have the same candidate at both ends
            [~, j] = min(abs(cand.tAll - tNew) + 1e6*(cand.idAll ~= i));
            tNew = cand.tAll(j);
        end
        t = tNew;
        % Hold the plots still while dragging. Otherwise MATLAB fits them
        % to their titles again on every move, which is slow
        if isempty(outer)
            outer = {axM.OuterPosition, axT.OuterPosition};
            set([axM axT], 'PositionConstraint', 'innerposition')
        end
        updatePlot(false)
    end

    function endDrag()
        if ~isempty(outer)
            set([axM; axT], {'OuterPosition'}, outer(:), 'PositionConstraint', 'outerposition')
            outer = {};
        end
        updatePlot()                       % titles for the final position
    end

    function showCandidates(~, ~)
        vis = onoff(btnShow.Value);
        set([hCandM, hCandT, hSpot, hLabels], 'Visible', vis)
        set(hInside, 'Visible', vis)
        wasFlat = [];                      % the right title may show the note
        updatePlot()
    end

    function toggleView(~, ~)
        if turning                         % ignore clicks while the camera moves
            btnView.Value = ~btnView.Value;
            return
        end
        turning = true;
        is3D = logical(btnView.Value);
        if is3D
            setView(true)
            Animate_View(axM, view3D(1), view3D(2))
        else
            Animate_View(axM, 0, 90)
            if ~isvalid(axM), return, end  % figure closed while turning
            setView(false)
        end
        turning = false;
    end

    % Top view: the mouse moves the point. 3D view: it turns the plot
    function setView(is3D)
        set([hSurf, hLift, hStem], 'Visible', onoff(is3D))
        hNums.Visible = onoff(~is3D);      % the curve labels are only for the flat picture
        hDiaM.Visible = onoff(~is3D);      % in 3D the mouse turns the plot instead
        placeLabels(is3D)
        if is3D
            axM.SortMethod = 'depth';
            axM.ButtonDownFcn = '';
            axM.Interactions = [rotateInteraction, zoomInteraction];
            enableDefaultInteractivity(axM)
        else
            axM.SortMethod = 'childorder'; % the flat picture, in the order it was drawn
            view(axM, 0, 90)
            Drag_Point_On_Curve(axM, @curvePoints, @curveParams, @(tNew, ~, ~, ~) moveTo(tNew), ...
                'DragEndFcn', @endDrag, 'RestFcn', @() updatePlot())
        end
    end

%% Draw everything that only depends on the example
    function drawExample(i)
        E = ex(i);
        t = E.t0;
        tFine = linspace(E.tlims(1), E.tlims(2), nCurve)';
        xF = E.x(tFine);
        yF = E.y(tFine);
        fF = E.f(xF, yF);
        rFine = [xF, yF];
        cand  = findCandidates(E, xF, yF, fF);

        % Heights for the 3D view: just the range of f that matters
        fAll   = [fF; cand.f(:)];
        fLow   = min(fAll);
        span   = max(max(fAll) - fLow, eps);
        zFloor = fLow - 0.35*span;
        zTop   = max(fAll) + 0.25*span;

        % Gray level curves: evenly spaced, through the values of the
        % candidates. A level at the smallest f of the picture is only a dot,
        % which would mark a candidate inside, so it is left out
        [X, Y] = meshgrid(linspace(E.xlims(1), E.xlims(2), nGrid), linspace(E.ylims(1), E.ylims(2), nGrid));
        Z  = E.f(X, Y);
        a  = max(cand.f);
        r  = nSpan*(max(fF) - min(fF));
        levels = a + E.step*(ceil((min(fF) - r - a)/E.step):floor((max(fF) + r - a)/E.step));
        levels(levels < min(Z(:)) + 0.1*E.step) = [];
        set(hGray,  'XData', X, 'YData', Y, 'ZData', Z, 'LevelList', levels, 'ContourZLevel', zFloor)
        labelCurves(levels, rFine)
        set(hSpot,  'XData', cand.x(cand.isSpot), 'YData', cand.y(cand.isSpot), 'ZData', zFloor + 0*cand.x(cand.isSpot))
        set(hLevel, 'XData', X, 'YData', Y, 'ZData', Z, 'ContourZLevel', zFloor)
        set(hSurf,  'XData', X, 'YData', Y, 'ZData', Z, 'CData', Z)

        set(hCurve, 'XData', xF, 'YData', yF, 'ZData', zFloor + 0*xF)
        set(hLift,  'XData', xF, 'YData', yF, 'ZData', fF)
        set(hRegion, 'XData', xF, 'YData', yF, 'ZData', zFloor + 0*xF, 'Visible', onoff(E.inside))
        set(hTextC, 'Position', [E.gText, zFloor], 'String', gName(E))
        set(axM, 'XLim', E.xlims, 'YLim', E.ylims, 'ZLim', [zFloor, zTop], 'CLim', [zFloor, zTop], ...
            'DataAspectRatio', [1, 1, (zTop - zFloor)/(0.7*diff(E.ylims))])
        xlabel(axM, ['$' E.names{3} '$ \quad (arrows show directions, not lengths)'])
        ylabel(axM, ['$' E.names{4} '$'], 'Rotation', 0)
        zlabel(axM, ['$' E.names{1} '$'], 'Rotation', 0)
        hTextF.String = ['$\nabla ' E.names{1} '$'];

        % f along the constraint
        set(hGraph, 'XData', tFine, 'YData', fF)
        set(axT, 'XLim', E.tlims + 0.03*diff(E.tlims)*[-1 1], 'YLim', [fLow - 0.15*span, max(fAll) + 0.15*span])
        axT.XTickMode = 'auto';  axT.XTickLabelMode = 'auto';
        if cand.closed, Pi_Ticks(axT, 'x', pi/2), end
        xlabel(axT, ['$t$, \quad where $(' E.names{3} ',' E.names{4} ')=' E.names{6} '$'])
        ylabel(axT, ['$' E.names{1} '$'], 'Rotation', 0)

        drawCandidates(span)
        btnShow.Value = 0;                 % the answer stays hidden in a new example
        showCandidates()
    end

    % Markers and labels of the candidates in both plots
    function drawCandidates(span)
        delete(hLabels)
        hLabels = gobjects(1, 0);
        set(hCandT, 'XData', cand.tAll, 'YData', cand.f(cand.idAll))
        opts = {'FontSize', 20, 'BackgroundColor', 'w', 'Margin', 1, 'HitTest', 'off', 'PickableParts', 'none', 'Clipping', 'off', txt{:}}; %#ok<CCAT>
        for i = 1:numel(cand.f)
            if isempty(cand.role{i})
                str = sprintf('$%s=%s$', E.names{1}, num(cand.f(i)));
            else
                str = [cand.role{i} ' ${' num(cand.f(i)) '}$'];   % braces keep -4 together
            end
            hLabels(end+1) = text(axM, 0, 0, 0, str, opts{:}); %#ok<AGROW>
            hLabels(end).UserData = i;     % a map label: placeLabels moves it
            j = find(cand.idAll == i, 1);
            if isempty(j)                  % inside: a line at its height
                set(hInside, 'XData', axT.XLim, 'YData', cand.f(i)*[1 1])
                hLabels(end+1) = text(axT, axT.XLim*[0.4; 0.6], cand.f(i) - 0.08*span, ['inside: ' str], opts{:}); %#ok<AGROW>
            else
                hLabels(end+1) = text(axT, cand.tAll(j), cand.f(i) + 0.1*span*cand.updown(i), str, opts{:}); %#ok<AGROW>
                if cand.tAll(j) - E.tlims(1) < 0.1*diff(E.tlims), hLabels(end).HorizontalAlignment = 'left'; end
            end
        end
        if all(ismember(1:numel(cand.f), cand.idAll)), set(hInside, 'XData', NaN, 'YData', NaN), end
        placeLabels(logical(btnView.Value))
    end

    % Map labels: beside the points in the top view, above them in 3D.
    % In 3D the candidates and labels are also moved toward the camera: they
    % look the same, but nothing hides them
    function placeLabels(is3D)
        s = is3D*0.2*(axM.CameraPosition - axM.CameraTarget);
        set(hCandM, 'XData', cand.x + 1.5*s(1), 'YData', cand.y + 1.5*s(2), 'ZData', cand.f + 1.5*s(3))   % and in front of the labels
        for h = hLabels
            i = h.UserData;
            if isempty(i), continue, end   % a label in the right plot
            q = [cand.x(i); cand.y(i)];
            align = 'center';
            z = cand.f(i) + 0.11*diff(axM.ZLim);
            if ~is3D
                d = cand.labelDir(:, i);
                q = q + 0.075*diff(E.ylims)*d;
                if any(hypot(cand.x - q(1), cand.y - q(2)) < 0.06*diff(E.ylims))
                    d = [-1 -1; 1 -1]/sqrt(2)*d;     % would cover another candidate: other side
                    q = [cand.x(i); cand.y(i)] + 0.075*diff(E.ylims)*d;
                end
                z = cand.f(i);
                if d(1) > 0.3, align = 'left'; elseif d(1) < -0.3, align = 'right'; end
            end
            set(h, 'Position', [q; z] + s(:), 'HorizontalAlignment', align)
        end
    end

%% Labels of the gray curves: where they cross the segment E.ray. One too
%  close to the previous label or to the constraint is skipped
    function labelCurves(levels, P)
        delete(hNums.Children)
        w = linspace(0, 1, 4000)';
        Q = E.ray(1,:) + w.*diff(E.ray);
        fQ = E.f(Q(:,1), Q(:,2));
        H = diff(E.ylims);
        last = [Inf Inf];
        for c = levels
            k = find(diff(fQ >= c), 1);
            if isempty(k), continue, end
            q = Q(k, :);
            if norm(q - last) < numGap*H || min(hypot(P(:,1) - q(1), P(:,2) - q(2))) < 0.03*H, continue, end
            last = q;
            if abs(c) < 1e-6, c = 0; end
            text(q(1), q(2), zFloor, sprintf(['$' E.fmt '$'], c), 'Parent', hNums, 'Color', colNum, 'FontSize', 15, ...
                'BackgroundColor', 'w', 'Margin', 0.5, 'Clipping', 'on', 'HitTest', 'off', 'PickableParts', 'none', txt{:})
        end
    end

%% Main Draw update function. Moves the point and what depends on it.
%  updatePlot(false) may skip the titles to keep dragging smooth.
    function updatePlot(needTitle)
        if nargin < 1, needTitle = true; end
        p  = [E.x(t); E.y(t)];
        fp = E.f(p(1), p(2));
        gradF = Grad_f(E.f, p);
        gradG = Grad_f(E.g, p);
        u  = gradF/max(norm(gradF), eps);
        v  = gradG/max(norm(gradG), eps);
        cr = u(1)*v(2) - u(2)*v(1);
        angle  = atan2d(abs(cr), u.'*v);
        isCand = any(cand.tAll == t);      % set exactly by moveTo
        H = diff(E.ylims);

        % Point, its level curve and the two gradients
        set(hPt,    'XData', p(1), 'YData', p(2), 'ZData', zFloor)
        set(hLevel, 'LevelList', fp)
        set(hGradF, 'XData', p(1), 'YData', p(2), 'ZData', zFloor, 'UData', lenF*H*u(1), 'VData', lenF*H*u(2), 'WData', 0)
        set(hGradG, 'XData', p(1), 'YData', p(2), 'ZData', zFloor, 'UData', lenG*H*v(1), 'VData', lenG*H*v(2), 'WData', 0)
        set(hStem,  'XData', p([1 1]), 'YData', p([2 2]), 'ZData', [zFloor, fp])

        % Arrow names at the tips, on opposite sides so they never overlap
        if abs(cr) > 1e-4, side = sign(cr); end
        posF = p + (lenF*H + 0.02*H)*u + side*0.055*H*[ u(2); -u(1)];
        posG = p + (lenG*H + 0.02*H)*v + side*0.055*H*[-v(2);  v(1)];
        hTextF.Position = [posF; zFloor];
        hTextG.Position = [posG; zFloor];

        % The point on the graph of f along the constraint, with its tangent
        slope = Diff_f(@(s) E.f(E.x(s), E.y(s)), t);
        dt    = 0.08*diff(E.tlims)/hypot(1, slope*diff(E.tlims)/diff(axT.YLim));
        set(hDot, 'XData', t, 'YData', fp)
        set(hDiaT, 'XData', t, 'YData', fp)
        set(hDiaM, 'XData', p(1), 'YData', p(2), 'ZData', zFloor)
        set(hTan, 'XData', t + dt*[-1 1], 'YData', fp + slope*dt*[-1 1])

        % Titles
        needTitle = needTitle || ~isequal(wasFlat, isCand) || toc(tTitle) > titleWait;
        if ~needTitle
            drawnow limitrate
            return
        end
        tTitle = tic;
        fn = E.names{1};
        if isCand
            lam   = (gradF.'*gradG)/(gradG.'*gradG);
            line2 = sprintf('$%s=%s$, \\quad $\\nabla %s=\\lambda\\nabla g$ with $\\lambda=%s$', fn, num(fp), fn, num(lam));
        else
            line2 = sprintf('$%s=%.2f$, \\quad angle between $\\nabla %s$ and $\\nabla g$: $%.1f$ degrees', fn, fp, fn, angle);
        end
        title(axM, {sprintf('Optimize $%s=%s$ such that $%s$', fn, E.names{2}, E.names{5}), line2})
        if ~isequal(wasFlat, isCand)       % the right title only changes with this
            wasFlat = isCand;
            line1 = sprintf('$%s$ along the constraint', fn);
            if btnShow.Value && ~isempty(E.note), line1 = E.note; end
            if isCand
                line2 = 'Flat: only touches the blue level curve';
            else
                line2 = 'Not flat: crosses the blue level curve';
            end
            title(axT, {line1, line2})
        end
        drawnow limitrate
    end
end

%% ========================================================================
% Stateless helpers
% =========================================================================

function C = findCandidates(E, xF, yF, fF)
% Every candidate for the max and min of f such that g = k: the points where
% f along the curve is flat (the same points as grad f = lambda grad g), and
% for g <= k also the critical points inside. Found numerically.
%   x, y, f, role   one entry per candidate, role is 'max', 'min' or ''
%   tAll, idAll     parameters of the ones on the curve and which one it is
%   isSpot          true if f has its own max or min there: the level curve
%                   is then only a point
%   labelDir        direction from the point to its label in the map
%   updown          +1 / -1: label above / below the graph
T  = diff(E.tlims);
C.closed = hypot(xF(end) - xF(1), yF(end) - yF(1)) < 1e-6*diff(E.xlims);
F  = @(t) E.f(E.x(t), E.y(t));
dF = @(t) Diff_f(F, t);

% A closed curve is searched from a shifted start, so that a candidate at
% its first point is not missed
shift = 0;
if C.closed, shift = 0.0137*T; end
tc = Roots_1D(dF, E.tlims + shift);
if C.closed
    tc = sort(E.tlims(1) + mod(tc - E.tlims(1), T));
    tc(T - (tc - E.tlims(1)) < 1e-6*T) = E.tlims(1);
    tc = sort(tc);
end
nT = numel(tc);
C.x = E.x(tc);
C.y = E.y(tc);
C.tAll  = tc;
C.idAll = 1:nT;
if C.closed && nT > 0 && tc(1) - E.tlims(1) < 1e-6*T
    C.tAll(end+1)  = E.tlims(2);           % the first point is also the last one
    C.idAll(end+1) = 1;
end

% Labels go on the side of the curve without arrows. When the gradients are
% opposite both sides are taken, so the label goes next to the point
C.labelDir = zeros(2, nT);
C.updown   = ones(1, nT);
for i = 1:nT
    gf = Grad_f(E.f, [C.x(i); C.y(i)]);
    n  = Grad_f(E.g, [C.x(i); C.y(i)]);
    n  = n/norm(n);
    C.labelDir(:, i) = -n;
    if gf.'*n < 0
        C.labelDir(:, i) = -n + 1.6*[-n(2); n(1)];
    end
    h = 1e-3*T;
    if F(tc(i) + h) + F(tc(i) - h) > 2*F(tc(i)), C.updown(i) = -1; end
end

% Critical points inside: Newton's method on grad f = 0 from a few starts
if E.inside
    [X0, Y0] = meshgrid(linspace(min(xF), max(xF), 9), linspace(min(yF), max(yF), 9));
    P0 = [X0(:), Y0(:)].';
    found = zeros(2, 0);
    for p = P0(:, E.g(P0(1,:), P0(2,:)) < E.k)
        for it = 1:50
            Hxy = Diffxy_f(E.f, p(1), p(2));
            Hf  = [Diffxx_f(E.f, p(1), p(2)), Hxy; Hxy, Diffyy_f(E.f, p(1), p(2))];
            if rcond(Hf) < 1e-10, break, end
            step = Hf\Grad_f(E.f, p);
            p    = p - step; %#ok<FXSET>
            if norm(step) < 1e-10, break, end
        end
        isNew = all(vecnorm(found - p) > 1e-4*diff(E.xlims));
        if norm(Grad_f(E.f, p)) < 1e-6 && E.g(p(1), p(2)) < E.k && isNew
            found(:, end+1) = p; %#ok<AGROW>
        end
    end
    C.x = [C.x, found(1, :)];
    C.y = [C.y, found(2, :)];
    C.labelDir = [C.labelDir, repmat([0; -1], 1, size(found, 2))];
end

% Where grad f = 0 the level curve is a point, except at a saddle
C.isSpot = false(1, numel(C.x));
for i = 1:numel(C.x)
    D = Diffxx_f(E.f, C.x(i), C.y(i))*Diffyy_f(E.f, C.x(i), C.y(i)) - Diffxy_f(E.f, C.x(i), C.y(i))^2;
    C.isSpot(i) = norm(Grad_f(E.f, [C.x(i); C.y(i)])) < 1e-6 && D > 0;
end

% The largest and smallest values. A candidate is only the max or min if no
% point of the curve does better (an open curve may have no max or min)
C.f = E.f(C.x, C.y);
C.role = repmat({''}, 1, numel(C.f));
tol = 1e-6*max(max(fF) - min(fF), eps);
top = max([C.f, fF.']);
low = min([C.f, fF.']);
C.role(C.f >= top - tol) = {'max'};
C.role(C.f <= low + tol) = {'min'};
end

function s = num(v)
% A number with up to 4 digits and no rounding noise (4, 0.25, -222.4)
if abs(v) < 1e-6, v = 0; end
s = sprintf('%.4g', v);
end

function s = gName(E)
% Name of the constraint next to its curve, such as g(x,y) = 1
rel = '=';
if E.inside, rel = '\le '; end
s = sprintf('$g(%s,%s)%s%g$', E.names{3}, E.names{4}, rel, E.k);
end
