function S4_8_Newtons_Method()
%% Newton's method for solving f(x) = 0.
%  From a guess x_n, follow the tangent line down to the x-axis:
%      x_{n+1} = x_n - f(x_n) / f'(x_n).
%  Each red step goes up to the curve and slides down the tangent to the
%  next guess. Near a root the number of correct decimal places roughly
%  doubles each step (quadratic convergence): the title counts them for
%  every guess, measured against the true root r. It can also fail: from
%  x0 = 0 the iterates for x^3 - 2x + 2 cycle between 0 and 1 forever, and
%  for arctan x a start with |x0| > 1.39 throws the guesses farther out
%  every step. x^2 - 1 has two roots: negative starts find -1, positive
%  ones find 1, and from x0 = 0 (horizontal tangent) there is no next guess.
%  Previous/Next switch functions.
%  Drag the diamond along the x-axis to change the first guess x0.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for Calculus 1, following the style of his
% Math-Visualizations scripts.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
exs = struct( ...
    'f',    {@(x) x.^3 - 2*x - 5, @(x) cos(x) - x, @(x) x.^3 - 2*x + 2, @(x) atan(x), @(x) x.^2 - 1}, ...
    'xWin', {[0 4],               [-1 3],          [-2.5 2],            [-6 6],       [-3 3]}, ...
    'yWin', {[-10 40],            [-3 1.5],        [-6 6],              [-1.6 1.6],   [-2 8]}, ...
    'x0',   {3.5,                 2.5,             0,                   1.5,          2.5}, ...
    'r0',   {2,                   0.7,             -1.7,                0,            [1 -1]}, ...   % a guess near each root (refined by fzero)
    'name', {'$f(x) = x^3 - 2x - 5$', '$f(x) = \cos x - x$', ...
             '$f(x) = x^3 - 2x + 2$', '$f(x) = \arctan x$', '$f(x) = x^2 - 1$'}, ...
    'allowOffWindow', {false, false, true, false, true});   % true: x0 range ignores whether a converging run leaves the window

nMax = 50;    % most steps shown
nConv = 5000;   % iterations run (once per start) to decide Converging / Diverging
tolConv = 1e-6;   % converged when the step |x_{k+1} - x_k| is below this (relative)
tolRoot = 1e-8;   % ... and the limit is a root: |f| < tolRoot*max(1, |f(x0)|)
padFrac = 0.10;   % padding around the algorithm's points when the window is fitted
n0   = 1;     % starting number of steps
colS = [0.85 0.15 0.15];
colG = [0.10 0.65 0.20];   % starting point
colBasinG = [0.85 1 0.85];   % shading: starts that converge
colBasinB = [0.80 0.88 1];   % shading: starts that converge to the second root (if there is one)
colBasinR = [1 0.87 0.87];   % shading: starts that diverge
nBasin = 600;              % grid of starts used for the shading

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Newton''s Method', 1);
ax  = app.ax(1);

%% Make the initial plots
yline(ax, 0, 'k-', 'LineWidth', 1);
hBasinG = patch(ax, 'Vertices', [NaN NaN], 'Faces', [1 1 1 1], 'FaceColor', colBasinG, 'FaceAlpha', 0.6, ...
    'EdgeColor', 'none', 'HitTest', 'off', 'PickableParts', 'none', 'Visible', 'off');
hBasinR = patch(ax, 'Vertices', [NaN NaN], 'Faces', [1 1 1 1], 'FaceColor', colBasinR, 'FaceAlpha', 0.6, ...
    'EdgeColor', 'none', 'HitTest', 'off', 'PickableParts', 'none', 'Visible', 'off');
hBasinB = patch(ax, 'Vertices', [NaN NaN], 'Faces', [1 1 1 1], 'FaceColor', colBasinB, 'FaceAlpha', 0.6, ...
    'EdgeColor', 'none', 'HitTest', 'off', 'PickableParts', 'none', 'Visible', 'off');
uistack([hBasinG hBasinR hBasinB], 'bottom')
hF     = plot(ax, NaN, NaN, 'b', 'LineWidth', 3);
hSteps = plot(ax, NaN, NaN, '-', 'Color', colS, 'LineWidth', 1.5);
hGuess = plot(ax, NaN, NaN, 'o', 'Color', colS, 'MarkerFaceColor', colS, 'MarkerSize', 7, 'LineStyle', 'none');
hTan   = plot(ax, NaN, NaN, ':', 'Color', [0.1 0.1 0.1], 'LineWidth', 1.5);   % current tangent, drawn across the whole x window
hLast  = plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 11);
hStart = plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', colG, 'MarkerSize', 9);

E = exs(1);
hDrag = [];       % the diamond, made below the slider
rootR = NaN;      % true roots of the current example (set in setExample)
seqX0 = NaN;      % start the cached iterate sequence belongs to (NaN: recompute)
xAll = [];  fAll = [];  slope = [];  convAll = false;  xl = E.xWin;

%% Build UI
NumControls = 5;   % x0, n, Prev, Next, basins toggle

x0Slider = app.addControl('slider', '$x_0 = $', 1, NumControls, @updatePlot, ...
    'Default', E.x0, 'Min', E.xWin(1), 'Max', E.xWin(2), 'Step', 0.01);

nSlider = app.addControl('slider', 'Steps $n = $', 2, NumControls, @updatePlot, ...
    'Default', n0, 'Min', 0, 'Max', nMax, 'Number_format', '%d', 'Step', 1);

app.addPrevNext(3, NumControls, numel(exs), @browseTo);

basinBtn = app.addControl('button', 'Show basins', 5, NumControls, @toggleBasins, ...
    'Toggle', ["Show basins", "Hide basins"]);

basinIntervals = cell(1, 3);   % {converging, diverging, converging to the second root} [lo hi] rows
setExample(1);

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Draggable diamond on the first guess
xlabel(ax, '$x$ \quad (drag the diamond to change $x_0$)')
hDrag = Drag_Handles_On_Curves(ax, x0Slider, @() [round(20*x0Slider.Value)/20, 0], ...
    @guessLine, @updatePlot);

    % The x-axis, at the multiples of 0.05 that updatePlot uses
    function [C, t] = guessLine(~)
        t = (ceil(20*x0Slider.Min - 1e-9):floor(20*x0Slider.Max + 1e-9))'/20;
        C = [t 0*t];
    end

%% Functions for UI elements
    % The window (xlim/ylim) of an example is fixed. When an example is
    % selected we (1) enlarge its window if the default start converges
    % but leaves it, then (2) scan starts across the window and limit the
    % x0 slider to the contiguous range around the default whose starts
    % either diverge or converge with every point inside the window (unless
    % the example sets allowOffWindow).
    function setExample(k)
        E  = exs(k);
        rootR = arrayfun(@(r) fzero(E.f, r), E.r0);    % the root(s) Newton is aiming for
        seqX0 = NaN;                                   % new function: recompute the iterates

        [xs0, fs0] = newtonSequence(E.f, E.x0, nConv);
        [cv, kc]   = classify(xs0, fs0);
        if cv                                          % default window too tight: enlarge it
            m  = min(kc, nMax + 1);
            px = xs0(1:m);  py = [fs0(1:m), 0];
            dx = padFrac*max(max(px) - min(px), 1e-3);  dy = padFrac*max(max(py) - min(py), 1e-3);
            if min(px) < E.xWin(1) || max(px) > E.xWin(2)
                E.xWin = [min(E.xWin(1), min(px) - dx), max(E.xWin(2), max(px) + dx)];
            end
            if min(py) < E.yWin(1) || max(py) > E.yWin(2)
                E.yWin = [min(E.yWin(1), min(py) - dy), max(E.yWin(2), max(py) + dy)];
            end
        end
        xl = E.xWin;
        xs = linspace(xl(1), xl(2), 600);
        set(hF, 'XData', xs, 'YData', E.f(xs))
        xlim(ax, E.xWin);  ylim(ax, E.yWin)
        view(ax, 2)                                    % tells the diamond the window has changed

        % Scan starts across the window (vectorized) and keep a good contiguous range
        g = unique([linspace(E.xWin(1), E.xWin(2), 400), E.x0]).';
        [Xg, Fg] = newtonSequence(E.f, g, nConv);
        [cg, kg] = classify(Xg, Fg);
        m   = min(kg, nMax + 1);
        use = (1:nConv + 1) <= m;                      % iterates 0..m-1 of each start
        inX = all((Xg >= E.xWin(1) & Xg <= E.xWin(2)) | ~use, 2);
        inY = all((Fg >= E.yWin(1) & Fg <= E.yWin(2)) | ~use, 2);
        good = ~cg | (inX & inY) | E.allowOffWindow;   % divergent starts stay allowed
        i0 = find(g == E.x0, 1);
        lo = i0;  while lo > 1 && good(lo-1), lo = lo - 1; end
        hi = i0;  while hi < numel(g) && good(hi+1), hi = hi + 1; end
        xMin = max(ceil(g(lo)*20 - 1e-9)/20, E.xWin(1));     % snap inward to the 0.05 step
        xMax = min(floor(g(hi)*20 + 1e-9)/20, E.xWin(2));
        app.UpdateUISlider(x0Slider, E.x0, 'Min', xMin, 'Max', xMax);
        setBasins();
        updatePlot();
    end

    % Shade the window by start x0 (once per example): green where the
    % verdict is Converging (blue: to the second root), red where it is
    % Diverging. Only Visible is toggled afterwards.
    function setBasins()
        xg = linspace(E.xWin(1), E.xWin(2), nBasin);
        [cv, x] = newtonVerdict(E.f, xg, nConv);
        v  = (cv.*whichRoot(x(:, end))).';             % 0: diverges, j: converges to rootR(j)
        edges = [xl(1), (xg(1:end-1) + xg(2:end))/2, xl(2)];
        a  = find([true, diff(v) ~= 0]);               % first grid point of each run
        lo = edges(a);  hi = edges([a(2:end), nBasin + 1]);
        vr = v(a);                                     % verdict of each run
        rows = @(j) [lo(vr == j).', hi(vr == j).'];
        basinIntervals = {rows(1), rows(0), rows(2)};
        setPatch(hBasinG, basinIntervals{1}, E.yWin)
        setPatch(hBasinR, basinIntervals{2}, E.yWin)
        setPatch(hBasinB, basinIntervals{3}, E.yWin)
        set([hBasinG hBasinR hBasinB], 'Visible', onoff(basinBtn.Value))
    end

    % Number of the root nearest to each limit x
    function j = whichRoot(x)
        [~, j] = min(abs(x(:) - rootR(:).'), [], 2);
    end

    function toggleBasins(~, ~)
        set([hBasinG hBasinR hBasinB], 'Visible', onoff(basinBtn.Value))
    end

    % Gallery Previous/Next: switch function, then reset the step slider to n = 0
    function browseTo(k)
        setExample(k);
        app.UpdateUISlider(nSlider, 0);
        updatePlot();
    end

    % Converging = the iterates have settled for good (every step from iterate
    % kc on is tiny, including the last one) AND the limit is a root. A cycle,
    % blow-up, NaN/Inf or wandering orbit has a large step at the end, so it
    % fails. Works row-wise on matrices of iterates; kc is the first iterate
    % after which the sequence stays settled (index into x, used for windows).
    function [isC, kc] = classify(x, fx)
        stp  = abs(diff(x, 1, 2));                     % NaN once a step was impossible
        ok   = stp < tolConv*(1 + abs(x(:, 1:end-1))); % false for NaN/Inf
        tail = fliplr(cumprod(fliplr(double(ok)), 2)) > 0;   % settled from here to the end
        [~, kc] = max(tail, [], 2);                    % first iterate of the settled tail
        fN   = fx(:, end);                             % f at the last iterate
        isC  = tail(:, end) & isfinite(x(:, end)) & abs(fN) < tolRoot*max(1, abs(fx(:, 1)));
        kc(~isC) = size(x, 2);                         % never settled: whole run is used
    end

    % Run Newton's method nConv steps from x0 (once per function/start change).
    function computeSequence(x0)
        % Title label: Newton's method is the fixed-point iteration
        % g(x) = x - f(x)/f'(x), with g'(x) = f(x) f''(x) / f'(x)^2. It
        % contracts (locally converges) where |g'(x)| < 1, i.e.
        % |f f''| < (f')^2. The run is "Converging" only if this holds on
        % the tail of the nConv iterates, so cycles and blow-up are caught.
        % f'' uses a step relative to |x|
        % (Diff2_f has a fixed step that loses precision for large |x|).
        [convAll, xAll, fAll, slope] = newtonVerdict(E.f, x0, nConv);
        seqX0 = x0;
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        x0 = round(20*x0Slider.Value)/20 + 0;          % exact multiples of 0.05 (x0 = 0 matters)
        n  = round(nSlider.Value);

        if x0 ~= seqX0, computeSequence(x0); end
        xk = xAll(1:n + 1);                            % the slider just indexes the stored iterates

        % Zig-zag: (x_k, 0) up to (x_k, f(x_k)), then along the tangent to (x_{k+1}, 0)
        X = reshape([xk(1:end-1); xk(1:end-1); xk(2:end)], 1, []);
        Y = reshape([0*xk(1:end-1); E.f(xk(1:end-1)); 0*xk(2:end)], 1, []);
        set(hSteps, 'XData', X, 'YData', Y)
        set(hGuess, 'XData', xk, 'YData', 0*xk)
        set(hLast,  'XData', xk(end), 'YData', 0)

        set(hStart, 'XData', x0, 'YData', 0)
        if n >= 1                                      % tangent at x_{n-1}, across the full window
            ty = fAll(n) + slope(n)*(xl - xAll(n));
            set(hTan, 'XData', xl, 'YData', ty)
        else
            set(hTan, 'XData', NaN, 'YData', NaN)
        end

        if convAll, verdict = 'Converging'; else, verdict = 'Diverging'; end
        if convAll && numel(rootR) > 1                 % more than one root: say which
            verdict = sprintf('Converging to $x = %.5g$', rootR(whichRoot(xAll(end))));
        elseif ~isfinite(xAll(2))                      % f'(x0) = 0
            verdict = 'Newton''s method stops at $x_0$';
        end
        if isfinite(xk(end))
            guess = sprintf('$x_{%d} = %.5g$', n, xk(end));
        else                                           % f' = 0: the tangent never meets the x-axis
            k = find(isfinite(xk), 1, 'last');         % (xk(k) is the guess x_{k-1})
            flat = '(almost) horizontal';
            if k == 1, flat = 'horizontal'; end
            guess = sprintf('no $x_{%d}$: the tangent at $x_{%d} = %.5g$ is %s', k, k-1, xk(k), flat);
        end
        title(ax, {E.name, guess, verdict})
        if ~isempty(hDrag), hDrag.update(), end
    end
end

%% Local helper: Newton iterates, f values and numerical slopes, one row per start in x0
%  (NaN once a step is impossible)
function [x, fx, fp] = newtonSequence(f, x0, N)
x0 = x0(:);
x = NaN(numel(x0), N + 1);  fx = x;  fp = x;
x(:, 1) = x0;
for k = 1:N + 1
    fx(:, k) = f(x(:, k));
    fp(:, k) = Diff_f(f, x(:, k));
    if k > N, break, end
    ok = isfinite(x(:, k)) & isfinite(fp(:, k)) & abs(fp(:, k)) >= 1e-12;   % else no next guess
    x(ok, k+1) = x(ok, k) - fx(ok, k)./fp(ok, k);
end
end

%% Local helper: Converging / Diverging verdict for every start in x0 (vectorized)
%  One verdict per start, from the whole N-step run: Converging if the
%  condition |f f''| < f'^2 (Newton's g(x) = x - f/f' contracts) holds on a
%  tail of >= 5 iterates, so cycles and blow-up are caught. f'' uses a step
%  relative to |x| (Diff2_f has a fixed step that loses precision for large
%  |x|). Also returns the iterates, f values and slopes (one row per start).
function [isConv, x, fx, fp] = newtonVerdict(f, x0, N)
[x, fx, fp] = newtonSequence(f, x0, N);
h    = 1e-4*max(1, abs(x));
fpp  = (f(x + h) - 2*fx + f(x - h))./h.^2;
cond = isfinite(x) & isfinite(fx) & isfinite(fpp) & abs(fp) > 1e-8 & abs(fx .* fpp) < fp.^2;
tailOK = logical(fliplr(cumprod(fliplr(cond), 2)));
isConv = sum(tailOK, 2) >= 5;
end

%% Local helper: fill a patch with one rectangle per [lo hi] row, spanning y = yw
function setPatch(hp, iv, yw)
m = size(iv, 1);
if m == 0
    set(hp, 'Vertices', [NaN NaN], 'Faces', [1 1 1 1]);
    return
end
V = [iv(:,1) yw(1)*ones(m,1); iv(:,2) yw(1)*ones(m,1); iv(:,2) yw(2)*ones(m,1); iv(:,1) yw(2)*ones(m,1)];
F = reshape(1:4*m, m, 4);
set(hp, 'Vertices', V, 'Faces', F);
end
