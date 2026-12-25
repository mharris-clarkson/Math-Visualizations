function S14_5_Chain_Rule()
%% The chain rule: why we multiply down each chain and add the chains.
%  Drag the magenta point along the path (x(t), y(t)). In a time step
%  Delta t the point moves along the path, but the same trip can be made as
%  a staircase: first an x-move (gold), then a y-move (green). Each move
%  changes z on its own, and the two changes add up to all of Delta z. That
%  is why the chains are added. An x-move changes z at the rate
%  (Delta z/Delta x)(Delta x/Delta t), which is why each chain is multiplied.
%
%  Top right: the tree diagram with the derivatives at the point. The
%  products under the chains add up to dz/dt.
%  Bottom right: the same sum as arrows laid head to tail (right is plus,
%  left is minus). The upper arrows are the chain rule, the lower ones are
%  the actual step: what each move of the staircase really did to z, divided
%  by Delta t. Make Delta t small and the lower arrows settle onto the upper
%  ones. At Delta t -> 0 the staircase turns into the velocity.
%
%  Previous / Next change the example. The last one is the fly: the
%  temperature T(x,y,t) also changes with t directly, which gives a third
%  chain (blue). "Stop the Fly" holds the fly in place while time runs, so
%  only the partial derivative of T with respect to t is left of DT/Dt.
%  The blue curves are then the level curves a time Delta t later.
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
%   f        function of (x,y), or of (x,y,t) when direct is true (elementwise)
%   x, y     the path, functions of t (elementwise)
%   direct   true when t is also an input of f itself (third chain)
%   tlims    the point can be dragged over these t
%   t0       starting t
%   dtMax    largest time step on the slider (the starting one)
%   xlims, ylims   window of the map
%   dLevel   spacing of the level curves
%   names    text: {name of f, its formula, x(t), y(t)}
%   calc1    f with the path plugged in, to compare with the Calculus 1 way
%            (plain text with ^ and _, '' for none)
%   stop     text of the stop button, {off, on} (only used when direct is true)
ex = struct([]);

ex(1).f = @(x,y) x.^2.*y + y.^2.*x;     % dz/dt = 5t^4+8t^3+6t^2+2t, 21 at t = 1
ex(1).x = @(t) t + 1;
ex(1).y = @(t) t.^2;
ex(1).direct = false;
ex(1).tlims  = [-1.2, 1.1];
ex(1).t0     = 1;
ex(1).dtMax  = 0.4;
ex(1).xlims  = [-0.55, 2.85];
ex(1).ylims  = [-0.35, 2.6];
ex(1).dLevel = 2;
ex(1).names  = {'z', 'x^2y+y^2x', 't+1', 't^2'};
ex(1).calc1  = '';
ex(1).stop   = {'', ''};

ex(2).f = @(x,y) sin(x).*y;             % dz/dt = 2t^5 cos(t^2+1) + 4t^3 sin(t^2+1)
ex(2).x = @(t) t.^2 + 1;
ex(2).y = @(t) t.^4;
ex(2).direct = false;
ex(2).tlims  = [0, 1.3];
ex(2).t0     = 1;
ex(2).dtMax  = 0.2;
ex(2).xlims  = [-0.9, 5.4];
ex(2).ylims  = [-0.3, 5.3];
ex(2).dLevel = 0.5;
ex(2).names  = {'z', '\sin(x)\,y', 't^2+1', 't^4'};
ex(2).calc1  = 'sin({\itt}^2+1) {\itt}^4';
ex(2).stop   = {'', ''};

ex(3).f = @(x,y,t) t.*x + y.^2;         % DT/Dt = 8t+4, 12 at t = 1
ex(3).x = @(t) 3*t;
ex(3).y = @(t) t + 2;
ex(3).direct = true;
ex(3).tlims  = [-1, 1.2];
ex(3).t0     = 1;
ex(3).dtMax  = 0.5;
ex(3).xlims  = [-3.7, 5.7];
ex(3).ylims  = [-1.4, 6.9];
ex(3).dLevel = 3;
ex(3).names  = {'T', 'tx+y^2', '3t', 't+2'};
ex(3).calc1  = '';
ex(3).stop   = {'Stop the Fly', 'Let It Fly'};

tStep     = 0.01;   % the point moves in steps of this t (keeps the numbers short)
nGrid     = 81;     % grid points per direction for the level curves
nHeads    = 5;      % direction arrows on the path
velLength = 0.24;   % longest velocity arrow (fraction of the map's height)
%           x (gold)          y (green)         direct t (blue)
colLine   = [0.80 0.58 0.00;  0.10 0.55 0.10;  0.05 0.35 0.90];   % moves and branches
colFill   = [0.98 0.80 0.20;  0.52 0.85 0.48;  0.55 0.77 1.00];   % arrows of rates
colBox    = [1.00 0.94 0.48;  0.77 0.94 0.75;  0.79 0.89 1.00];   % highlights, as in the lecture
colLevel  = [0.68 0.68 0.68];                                     % level curves
colPath   = [0.25 0.25 0.25];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plots and all UI elements
app = uiFigure('The Chain Rule', 3);
axM = app.ax(1);      % map: path and level curves
axD = app.ax(2);      % tree diagram
axB = app.ax(3);      % rates as arrows
set(axD, 'Visible', 'off', 'XLim', [0 17], 'YLim', [0 10.4], 'DataAspectRatio', [1 1 1])
set(axB, 'YTick', [], 'Box', 'off')
xlabel(axB, ''), ylabel(axB, '')

%% State shared by the functions below
E     = ex(1);        % current example
F     = @(x,y,t) 0*x; % its function, always with t as third input
t     = E.t0;         % parameter of the point
tFine = [];  rFine = [];            % samples of the path
moves = [1 2];        % order of the moves: 1 = x, 2 = y, 3 = direct t
Xg    = [];  Yg = []; % grid of the level curves
tCurves = NaN;        % the t of the level curves on the map
vScale = 1;           % length of the velocity arrow per unit speed

%% Make the initial plots
% Text that changes or moves uses the tex interpreter: LaTeX is slow to redraw
live = {'Interpreter', 'tex', 'FontName', 'Times New Roman'};
mid  = {'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle'};

% Map, back to front
[~, hGray]  = contour(axM, [0 1], [0 1], [0 1; 1 2], [0.5 1], 'LineColor', colLevel, 'LineWidth', 1);
[~, hLater] = contour(axM, [0 1], [0 1], [0 1; 1 2], [0.5 1], 'LineColor', colLine(3,:), 'LineWidth', 1.5, 'Visible', 'off');
hPath  = plot(axM, NaN, NaN, 'Color', colPath, 'LineWidth', 3);
hHeads = patch(axM, NaN, NaN, colPath, 'EdgeColor', 'none');
hMove  = gobjects(1, 2);
hMoveText = gobjects(1, 2);
for m = 1:2
    hMove(m) = patch(axM, 'Vertices', zeros(7,2), 'Faces', 1:7, 'FaceColor', colLine(m,:), 'EdgeColor', 'none');
end
hVel   = patch(axM, 'Vertices', zeros(7,2), 'Faces', 1:7, 'FaceColor', 'm', 'EdgeColor', 'none');
hEnd   = plot(axM, NaN, NaN, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'm', 'MarkerSize', 12, 'LineWidth', 3);
hWait  = plot(axM, NaN, NaN, 'o', 'MarkerEdgeColor', colLine(3,:), 'MarkerSize', 27, 'LineWidth', 4);
hPt    = plot(axM, NaN, NaN, 'o', 'MarkerFaceColor', 'm', 'MarkerEdgeColor', 'k', 'MarkerSize', 16, 'LineWidth', 1);
for m = 1:2
    hMoveText(m) = text(axM, 0, 0, '', live{:}, 'FontSize', 22, 'BackgroundColor', colBox(m,:), 'Margin', 1, mid{:});
end
hWaitText = text(axM, 0, 0, '\Delta{\itt}', live{:}, 'FontSize', 22, 'BackgroundColor', colBox(3,:), 'Margin', 1, mid{:});

% Rates: one lane per move, first the chain rule and then the actual step
hZero  = plot(axB, [0 0], [0 1], 'k-', 'LineWidth', 1);
hGuide = plot(axB, NaN, NaN, 'k:', 'LineWidth', 2);
hTotal = [plot(axB, NaN, NaN, 'k-', 'LineWidth', 3), plot(axB, NaN, NaN, 'k-', 'LineWidth', 3)];
hRate  = gobjects(2, 3);
hRateText = gobjects(2, 3);
hRowText  = gobjects(1, 2);
for row = 1:2
    for m = 1:3
        hRate(row,m) = patch(axB, 'Vertices', zeros(7,2), 'Faces', 1:7, 'FaceColor', colFill(m,:), ...
            'EdgeColor', colLine(m,:), 'LineWidth', 1.5);
        hRateText(row,m) = text(axB, 0, 0, '', live{:}, 'FontSize', 16, 'Margin', 0.5, mid{:});
    end
    hRowText(row) = text(axB, 0, 0, '', live{:}, 'FontSize', 18, ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
end

% Why each chain is a product (above the rates, centered in the right half)
hWhy = text(axB, 0.24, 1.19, '', 'Units', 'normalized', 'FontSize', 19, ...
    'BackgroundColor', colBox(1,:), 'Margin', 2, mid{:});

% The tree diagram is built by drawTree because it changes with the example
hNum  = gobjects(2, 3);   % numbers on the branches: (1,i) upper, (2,i) lower
hProd = gobjects(1, 3);   % products under the chains
hSum  = gobjects(1);
hFormula = gobjects(1, 0);   % the chain rule above the tree, in pieces
xFormula = 0;
hSub  = subtitle(axM, '', live{:}, 'FontSize', 20);

%% Build UI
NumControls = 4;
app.addPrevNext(1, NumControls, numel(ex), @drawExample, 'colOrRow', 'row');
sldDt = app.addControl('slider', '$\Delta t = $', 3, NumControls, @updatePlot, 'colOrRow', 'row', ...
    'Default', E.dtMax, 'Min', 0, 'Max', E.dtMax, 'Step', 0.01, ...
    'LimitLabel', '$\Delta t \to 0$', 'LimitAt', "min");
btnStop = app.addControl('button', '', 4, NumControls, @updatePlot, ...
    'ColorChange', true, 'colOrRow', 'row');

% Map on the left, tree above the rates on the right
set(axM, 'Position', [0.06 0.185 0.43 0.69])
set(axD, 'Position', [0.51 0.435 0.48 0.555])
set(axB, 'Position', [0.67 0.13 0.31 0.225])

% The axes toolbars would cover the titles on a small screen
set([axM.Toolbar, axD.Toolbar, axB.Toolbar], 'Visible', 'off')
for a = [axD, axB]
    disableDefaultInteractivity(a)
end

drawExample(1)
app.fig.SizeChangedFcn = @(~,~) fitText();
Drag_Point_On_Curve(axM, @pathPoints, @pathParams, @(tNew, ~, ~, ~) moveTo(tNew))

%% Functions for UI elements
    % Current samples for the dragging
    function P = pathPoints(),  P = rFine;  end
    function T = pathParams(),  T = tFine;  end

    function moveTo(tNew)
        t = round(tNew/tStep)*tStep;
        updatePlot()
    end

%% Draw everything that only depends on the example
    function drawExample(i)
        E = ex(i);
        t = E.t0;
        if E.direct
            F = E.f;
            moves = [3 1 2];
        else
            F = @(x,y,t) E.f(x,y);
            moves = [1 2];
        end
        z = E.names{1};

        % Path: it goes on past tlims so that every step ends on it
        tFine = (E.tlims(1):tStep:E.tlims(2) + tStep/10)';
        rFine = [E.x(tFine), E.y(tFine)];
        s     = linspace(E.tlims(1), E.tlims(2) + E.dtMax, 400);
        set(hPath, 'XData', E.x(s), 'YData', E.y(s))
        set(hHeads, pathHeads(E, s, nHeads))
        speed  = hypot(Diff_f(E.x, tFine), Diff_f(E.y, tFine));
        vScale = velLength*diff(E.ylims)/max(speed);

        % Map
        [Xg, Yg] = meshgrid(linspace(E.xlims(1), E.xlims(2), nGrid), linspace(E.ylims(1), E.ylims(2), nGrid));
        zAll = [F(Xg, Yg, E.tlims(1)), F(Xg, Yg, E.tlims(2) + E.dtMax)];
        levels = E.dLevel*((floor(min(zAll(:))/E.dLevel):ceil(max(zAll(:))/E.dLevel)) + 0.5);
        hLater.Visible = 'off';
        tCurves = t;
        set([hGray, hLater], 'XData', Xg, 'YData', Yg, 'ZData', F(Xg, Yg, t), 'LevelList', levels)
        set(axM, 'XLim', E.xlims, 'YLim', E.ylims, 'DataAspectRatio', [1 1 1])
        ylabel(axM, '$y$', 'Rotation', 0)
        xlabel(axM, '{\itx}', live{:})
        title(axM, sprintf('$%s=%s$ \\quad with \\quad $x=%s$, \\ $y=%s$', z, E.names{2:4}))

        % Rates: the scale fits every t and every step, so it never jumps
        [T, D] = meshgrid(tFine, linspace(0.01, E.dtMax, 15));
        [~, c] = actualStep(T, D, false);
        ends   = cumsum(c(:, :, moves), 3);
        lims   = [min(0, min(ends(:))), max(0, max(ends(:)))];
        n      = numel(moves);
        set(axB, 'XLim', lims + 0.04*diff(lims)*[-1 1], 'YLim', [-0.1, 2*n + 0.7])
        hZero.YData = axB.YLim;
        set([hRate, hRateText], 'Visible', 'off')
        set([hRate(:, moves), hRateText(:, moves)], 'Visible', 'on')
        drawTree()

        % Controls
        btnStop.Value = 0;
        btnStop.Visible = onoff(E.direct);
        if E.direct
            btnStop.UserData.Toggle_strings = string(E.stop);
            btnStop.String = E.stop{1};
        end
        app.UpdateUISlider(sldDt, E.dtMax, 'Min', 0, 'Max', E.dtMax);
        updatePlot()
    end

    % Tree diagram: z over x and y, both over t (and a direct branch to t)
    function drawTree()
        delete(axD.Children)
        z = E.names{1};
        node   = [mid, {'FontSize', 28}];
        fracs  = {'FontSize', 25, 'VerticalAlignment', 'middle'};
        number = [live, {'FontSize', 22, 'Margin', 2, 'VerticalAlignment', 'middle'}];
        yTop = 7.9;  yMid = 4.95;  yBot = 2.4;  yProd = 0.75;
        wFrac = 1.7;                             % room for a fraction and its =
        wNum  = 2.1;                             % room for a number
        if E.direct
            cx = [2.4, 7.4, 13.6];  cz = 7.4;    % columns of the chains
        else
            cx = [4.4, 10.4, NaN];  cz = 7.4;
        end
        text(axD, cz, yTop, ['$' z '$'], node{:})
        vars = 'xyt';
        for i = 1:numel(moves)
            v = vars(i);
            text(axD, cx(i), yMid, ['$' v '$'], node{:})
            treeArrow(axD, [cz, yTop], [cx(i), yMid], colLine(i,:))
            % The number of the upper branch, on the outside of the tree
            ym = 6.95;
            xAt = @(y) cz + (cx(i) - cz)*(yTop - y)/(yTop - yMid);   % the branch at height y
            if cx(i) < cz
                xs = xAt(ym - 0.5) - 0.3 - wFrac - wNum;
            elseif cx(i) > cz
                xs = xAt(ym - 0.85) + 0.3;
            else                                 % straight down: under the slanted branch
                xs = cz + 0.5;  ym = 5.75;
            end
            text(axD, xs + wFrac, ym, sprintf('$\\frac{\\partial %s}{\\partial %s}=$', z, v), ...
                fracs{:}, 'HorizontalAlignment', 'right')
            hNum(1,i) = text(axD, xs + wFrac + 0.1, ym, '', number{:}, 'BackgroundColor', colBox(i,:));
            % Lower branch (t itself has none)
            if i < 3
                text(axD, cx(i), yBot, '$t$', node{:})
                treeArrow(axD, [cx(i), yMid], [cx(i), yBot], colLine(i,:))
                xs = cx(i) + 0.5;
                if ~E.direct && i == 1, xs = cx(i) - 0.4 - wFrac - wNum; end
                ym = (yMid + yBot)/2;
                text(axD, xs + wFrac, ym, sprintf('$\\frac{d%s}{dt}=$', v), fracs{:}, 'HorizontalAlignment', 'right')
                hNum(2,i) = text(axD, xs + wFrac + 0.1, ym, '', number{:}, 'BackgroundColor', colBox(i,:));
            end
            hProd(i) = text(axD, cx(i), yProd, '', number{:}, 'FontSize', 24, ...
                'HorizontalAlignment', 'center', 'BackgroundColor', colBox(i,:));
            if i > 1
                text(axD, (cx(i-1) + cx(i))/2, yProd, '+', number{:}, 'FontSize', 26, 'HorizontalAlignment', 'center')
            end
        end
        hSum = text(axD, max(cx) + 2.5 - 1.3*E.direct, yProd, '', number{:}, 'FontSize', 24);

        % The formula, with the highlights of the lecture (direct t first)
        str = {sprintf('$\\frac{%sz}{%st}=$', totalD(), totalD())};
        str{1} = strrep(str{1}, 'z', z);
        col = {'none'};
        for i = moves
            if i ~= moves(1), str{end+1} = '$+$'; col{end+1} = 'none'; end %#ok<AGROW>
            str{end+1} = sprintf('$\\frac{\\partial %s}{\\partial %s}$', z, vars(i)); %#ok<AGROW>
            if i < 3, str{end} = sprintf('$\\frac{\\partial %s}{\\partial %s}\\frac{d%s}{dt}$', z, vars(i), vars(i)); end
            col{end+1} = colBox(i,:); %#ok<AGROW>
        end
        hFormula = gobjects(1, numel(str));
        for i = 1:numel(str)
            hFormula(i) = text(axD, 0, 9.55, str{i}, 'FontSize', 28, 'Margin', 2, ...
                'BackgroundColor', col{i}, 'VerticalAlignment', 'middle');
        end
        xFormula = cz;
        placeFormula()
    end

    % The pieces of the formula side by side, centered at xFormula
    function placeFormula()
        w = arrayfun(@(h) h.Extent(3), hFormula) + 0.2;
        x = xFormula - sum(w)/2 + [0, cumsum(w(1:end-1))];
        for i = 1:numel(w), hFormula(i).Position(1) = x(i); end
    end

    % Text keeps its size when the window changes, so its place must be found again
    function fitText()
        if ~isvalid(axD), return, end
        placeFormula()
        updatePlot()
    end

    % d/dt, or D/Dt when t is also a direct input
    function d = totalD()
        d = 'd';
        if E.direct, d = 'D'; end
    end

%% Math for the update
    % Actual change of f over the step dt, split into its moves: first t (at
    % the old place), then x, then y. Everything is divided by dt.
    %   c(:,:,i)  what move i did to f, per unit of t
    %   dx, dy    the step
    function [total, c, dx, dy] = actualStep(t0, dt, stopped)
        xA = E.x(t0);  yA = E.y(t0);  tB = t0 + dt;
        xB = E.x(tB);  yB = E.y(tB);
        if stopped, xB = xA;  yB = yA; end
        f0 = F(xA, yA, t0);
        f1 = F(xA, yA, tB);
        f2 = F(xB, yA, tB);
        f3 = F(xB, yB, tB);
        c  = cat(3, (f2 - f1)./dt, (f3 - f2)./dt, (f1 - f0)./dt);
        total = (f3 - f0)./dt;
        dx = xB - xA;
        dy = yB - yA;
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        stopped = E.direct && logical(btnStop.Value);
        dt      = app.getValue(sldDt);
        atLimit = app.isAtLimit(sldDt);
        x0 = E.x(t);
        y0 = E.y(t);
        z  = E.names{1};
        H  = diff(E.ylims);

        % Chain rule: slope of f in each direction times the speed in it
        slope = [Diffx_f(F, x0, y0, t), Diffy_f(F, x0, y0, t), Diffz_f(F, x0, y0, t)];
        speed = [Diff_f(E.x, t), Diff_f(E.y, t), 1];
        if stopped, speed(1:2) = 0; end
        rate  = slope.*speed;
        total = sum(rate(moves));

        % Actual step: the same with the average slopes and speeds of each move
        slopeR = slope;  speedR = speed;  rateR = rate;  totalR = total;
        dx = 0;  dy = 0;
        if ~atLimit
            [totalR, c, dx, dy] = actualStep(t, dt, stopped);
            rateR  = c(:).';
            speedR = [dx, dy, dt]/dt;
            moved  = abs(speedR) > 1e-9;
            slopeR(moved) = rateR(moved)./speedR(moved);
        end

        % Map: the staircase, or the velocity and its parts at the limit
        len = [dx, dy];
        if atLimit, len = vScale*speed(1:2); end
        set(hPt,     'XData', x0, 'YData', y0)
        hMove(1).Vertices = mapArrow([x0, y0], [len(1), 0], H);
        hMove(2).Vertices = mapArrow([x0 + len(1), y0], [0, len(2)], H);
        set(hVel, 'Vertices', mapArrow([x0, y0], len, H), 'Visible', onoff(atLimit))
        set(hEnd,    'XData', x0 + len(1), 'YData', y0 + len(2), 'Visible', onoff(~atLimit && ~stopped))
        s = sign(len) + (len == 0);
        off = 0.06*H;
        offY = 0.07*H;
        if atLimit, offY = 0.085*H; end    % dy/dt is wider
        hMoveText(1).Position = [x0 + len(1)/2, y0 - s(2)*off];
        hMoveText(2).Position = [x0 + len(1) + s(1)*offY, y0 + len(2)/2];
        for i = 1:2
            str = {'\Delta{\itx}', '\Delta{\ity}'};
            if atLimit, str = {'{\itdx}/{\itdt}', '{\itdy}/{\itdt}'}; end
            setText(hMoveText(i), str{i})
            set([hMove(i), hMoveText(i)], 'Visible', onoff(abs(len(i)) > 1e-6*H))
        end
        set(hWait, 'XData', x0, 'YData', y0, 'Visible', onoff(E.direct && ~atLimit))
        set(hWaitText, 'Position', [x0 - 0.08*H, y0 + 0.06*H], 'Visible', onoff(E.direct && ~atLimit))
        if E.direct                        % the level curves move with t
            if tCurves ~= t
                hGray.ZData = F(Xg, Yg, t);
                tCurves = t;
            end
            str = '{\itx}';
            if stopped && ~atLimit
                hLater.ZData = F(Xg, Yg, t + dt);
                str = sprintf('{\\itx}        (blue: the level curves of {\\it%s} after \\Delta{\\itt})', z);
            end
            hLater.Visible = onoff(stopped && ~atLimit);
            setText(axM.XLabel, str)
        end
        setText(hSub, sprintf('{\\itt} = %s,   {\\itx} = %s,   {\\ity} = %s,   {\\it%s} = %s', ...
            num(t), num(x0), num(y0), z, num(F(x0, y0, t))))
        if ~isempty(E.calc1)               % plug in first, then differentiate
            setText(axM.XLabel, sprintf('{\\itx}        Calculus 1 way:  {\\itd}/{\\itdt} [ %s ] = %s', ...
                E.calc1, num(Diff_f(@(s) F(E.x(s), E.y(s), s), t))))
        end

        % Tree
        for i = moves
            setText(hNum(1,i), num(slope(i)))
            if i < 3, setText(hNum(2,i), num(speed(i))), end
            setText(hProd(i), product(slope(i), speed(i), i))
        end
        setText(hSum, ['= ' num(total)])

        % Why each chain is a product, or why only the direct one is left
        if stopped
            str = sprintf('$x$ and $y$ stay the same, so \\ $\\frac{D%s}{Dt}=\\frac{\\partial %s}{\\partial t}$', z, z);
            col = colBox(3,:);
        else
            str = sprintf(['$x$-move: \\ $\\frac{\\Delta %s}{\\Delta x}\\cdot\\frac{\\Delta x}{\\Delta t}' ...
                '\\ \\longrightarrow\\ \\frac{\\partial %s}{\\partial x}\\cdot\\frac{dx}{dt}$ \\ as $\\Delta t\\to 0$'], z, z);
            col = colBox(1,:);
        end
        if ~strcmp(hWhy.String, str), set(hWhy, 'String', str, 'BackgroundColor', col), end

        % Rates, head to tail
        n = numel(moves);
        drawRates(1, rate,  slope,  speed,  n + 0.7)
        drawRates(2, rateR, slopeR, speedR, 0)
        set(hGuide, 'XData', total*[1 1], 'YData', axB.YLim)
        arrow = '=';
        if atLimit, arrow = '\rightarrow'; end
        setText(hRowText(1), {'Chain rule', sprintf('{\\it%s%s}/{\\it%st} = %s', totalD(), z, totalD(), num(total))})
        setText(hRowText(2), {'Actual step', sprintf('\\Delta{\\it%s}/\\Delta{\\itt} %s %s', z, arrow, num(totalR))})
        drawnow limitrate
    end

    % One row of rates: each arrow starts where the last one ended
    function drawRates(row, r, slope, speed, yLow)
        n  = numel(moves);
        XL = axB.XLim;
        px = getpixelposition(axB);
        perPx = diff(XL)/px(3);
        tail = 0;
        tEnd = sum(r(moves));
        for k = 1:n
            i  = moves(k);
            yc = yLow + n - k + 0.5;
            tip = tail + r(i);
            hd  = sign(r(i))*min(abs(r(i)), 14*perPx);
            hRate(row,i).Vertices = [tail, yc-0.27; tip-hd, yc-0.27; tip-hd, yc-0.45; tip, yc; ...
                tip-hd, yc+0.45; tip-hd, yc+0.27; tail, yc+0.27];
            % The numbers go inside the arrow if they fit, else beside it
            str = product(slope(i), speed(i), i);
            if i < 3, str = [str ' = ' num(r(i))]; end %#ok<AGROW>
            w  = (8.2*numel(str) + 4)*perPx;   % about the width of the text
            lo = min(tail, tip);
            hi = max(tail, tip);
            gap  = 5*perPx;
            back = 'w';
            fitsL = lo - gap - w > XL(1);
            fitsR = hi + gap + w < XL(2);
            hides = tEnd > hi && tEnd < hi + gap + w;   % would cover the line of the total
            if hi - lo > w
                xc = (lo + hi)/2;
                back = 'none';
            elseif fitsR && ~(hides && fitsL)
                xc = hi + gap + w/2;
            elseif fitsL
                xc = lo - gap - w/2;
            else                               % no room: only the product, on the arrow
                xc = (lo + hi)/2;
                back = 'none';
                str = product(slope(i), speed(i), i);
            end
            set(hRateText(row,i), 'Position', [xc, yc], 'BackgroundColor', back)
            setText(hRateText(row,i), str)
            tail = tip;
        end
        set(hTotal(row), 'XData', tail*[1 1], 'YData', yLow + [0, n])
        hRowText(row).Position = [XL(1) - 0.02*diff(XL), yLow + n/2];
    end
end

%% ========================================================================
% Stateless helpers
% =========================================================================

function setText(h, str)
% Drawing text is slow, so only text that changed is set
if ~isequal(h.String, str), h.String = str; end
end

function s = num(v)
% A number with at most 3 digits (at most 2 decimals) and a real minus sign
if abs(v) >= 99.95
    s = sprintf('%.0f', v);
elseif abs(v) >= 9.995
    s = sprintf('%.1f', v);
else
    s = sprintf('%.2f', v);
end
if contains(s, '.'), s = regexprep(s, '\.?0+$', ''); end
if strcmp(s, '-0'), s = '0'; end
s = strrep(s, '-', char(8722));
end

function s = product(a, b, i)
% Text for a times b, such as 5 . 1 or 5 . (-2). Direct t (i = 3) has no b
s = num(a);
if i == 3, return, end
q = num(b);
if q(1) == char(8722), q = ['(' q ')']; end
s = [s ' ' char(183) ' ' q];
end

function V = mapArrow(p, v, H)
% Corners of an arrow from p to p + v on a map of height H. Drawn as a patch
% because moving a quiver takes about 6 ms
L = norm(v);
if L < 1e-9*H, V = repmat(p, 7, 1); return, end
u  = v/L;
n  = [-u(2), u(1)];
hd = min(0.055*H, 0.6*L);                   % head length
w  = 0.006*H;                              % half the width of the shaft
b  = p + (L - hd)*u;
V  = [p + w*n; b + w*n; b + 0.4*hd*n; p + v; b - 0.4*hd*n; b - w*n; p - w*n];
end

function treeArrow(ax, p, q, col)
% Arrow from node p to node q, stopping short of both names
u = (q - p)/norm(q - p);
p = p + 0.75*u;
q = q - 0.75*u;
n = [-u(2), u(1)];
b = q - 0.5*u;                             % base of the head
plot(ax, [p(1) b(1)], [p(2) b(2)], 'Color', col, 'LineWidth', 5)
patch(ax, 'Vertices', [q; b + 0.25*n; b - 0.25*n], 'Faces', 1:3, 'FaceColor', col, 'EdgeColor', 'none')
end

function s = pathHeads(E, t, n)
% Triangles along the path that show the direction of increasing t
X = E.x(t);
Y = E.y(t);
L = [0, cumsum(hypot(diff(X), diff(Y)))];
size = 0.034*diff(E.ylims);
V = zeros(3*n, 2);
for k = 1:n
    j = find(L >= (k - 0.5)/n*L(end), 1);  % evenly spaced along the path
    u = [X(j) - X(j-1), Y(j) - Y(j-1)];
    u = u/norm(u);
    m = [-u(2), u(1)];
    c = [X(j), Y(j)];
    V(3*k-2:3*k, :) = [c + 0.6*size*u; c - 0.4*size*u + 0.45*size*m; c - 0.4*size*u - 0.45*size*m];
end
s = struct('Vertices', V, 'Faces', reshape(1:3*n, 3, n).');
end
