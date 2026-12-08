function S2_2_Limits_One_Sided()
%% The limit of a function and one-sided limits.
%  Two points walk toward x = a along the graph: the red one from the left
%  (x = a - h) and the blue one from the right (x = a + h). Their heights
%  approach the left- and right-hand limits. lim_{x->a} f(x) exists only
%  when both one-sided limits exist and are equal, and it never depends on
%  the value f(a) itself (filled dot, if f(a) is defined at all). The h
%  slider is logarithmic, from h = 1 down to h = 10^-4, and its last step
%  is h -> 0. Previous/Next switch between a removable hole, a jump, an
%  infinite limit, endless oscillation and a misplaced value f(a).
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
% Each example: f (away from a), the value f(a) (NaN = undefined), the
% left and right limits (Inf allowed, NaN = does not exist) and a y window
a = 1;
exs = struct( ...
    'f',    {@(x) (x.^2 - 1)./(x - 1), @(x) x + (x >= 1), @(x) 1./(x - 1).^2, @(x) sin(1./(x - 1)), @(x) x.^2 + 1}, ...
    'fa',   {NaN,                      2,                 NaN,                NaN,                   3}, ...
    'L',    {[2 2],                    [1 2],             [Inf Inf],          [NaN NaN],             [2 2]}, ...
    'yWin', {[0 4],                    [-0.5 3.5],        [0 20],             [-1.5 1.5],            [0 4]}, ...
    'name', {'$f(x) = \frac{x^2 - 1}{x - 1}$ (hole)', 'jump: $f(x) = x$ for $x < 1$, $x + 1$ for $x \ge 1$', ...
             '$f(x) = \frac{1}{(x - 1)^2}$ (infinite limit)', '$f(x) = \sin\frac{1}{x - 1}$ (oscillates)', ...
             '$f(x) = x^2 + 1$'});

decades = 4;            % h goes from 1 down to 10^-decades
k0      = 0.0;         % starting slider position
halfW   = 1.5;          % x window: a +- halfW
nSide   = 3000;         % samples on each side (log spaced, dense near a)

colL = [0.85 0.15 0.15];
colR = [0.00 0.35 0.85];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Limits and One-Sided Limits', 1);
ax  = app.ax(1);

%% Make the initial plots
d  = logspace(-decades - 1, log10(halfW), nSide);
xs = [a - fliplr(d), NaN, a + d];                    % never evaluates at a itself

hCurve = plot(ax, NaN, NaN, 'k', 'LineWidth', 2.5);
xline(ax, a, 'k:', 'LineWidth', 1.5);
hLimL  = plot(ax, NaN, NaN, '--', 'Color', colL, 'LineWidth', 1.5);
hLimR  = plot(ax, NaN, NaN, '--', 'Color', colR, 'LineWidth', 1.5);
hHoles = plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 10, 'LineWidth', 2, 'LineStyle', 'none');
hFa    = plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 10);
hPL    = plot(ax, NaN, NaN, 'o', 'Color', colL, 'MarkerFaceColor', colL, 'MarkerSize', 11);
hPR    = plot(ax, NaN, NaN, 'o', 'Color', colR, 'MarkerFaceColor', colR, 'MarkerSize', 11);
xlim(ax, a + halfW*[-1 1])

E = exs(1);

%% Build UI
NumControls = 3;

hSlider = app.addControl('slider', '$h$', 1, NumControls, @updatePlot, ...
    'Default', k0, 'Min', 0, 'Max', 1, 'LimitLabel', '$h \to 0$', 'Number_format', '%.4f');

app.addPrevNext(2, NumControls, numel(exs), @browseTo);

setExample(1);

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Functions for UI elements
    function setExample(k)
        E = exs(k);
        set(hCurve, 'XData', xs, 'YData', E.f(xs))
        ylim(ax, E.yWin)
        xlim(ax, a + halfW*[-1 1])
        Lf = E.L(isfinite(E.L));                       % open circles at finite limits
        set(hHoles, 'XData', a + 0*Lf, 'YData', Lf)
        set(hFa, 'XData', a, 'YData', E.fa)            % NaN: not drawn
        title(ax, E.name)
        updatePlot();
    end

    % Gallery Previous/Next: switch example, then put h at its maximum (the limit end)
    function browseTo(k)
        setExample(k);
        app.UpdateUISlider(hSlider, k0);
        updatePlot();
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        atLim = app.isAtLimit(hSlider);
        h  = 10^(-decades*hSlider.Value);
        if ~atLim
            hSlider.UserData.label.String = sprintf('$h = %.4f$', h);
        end
        yL = E.f(a - h);  yR = E.f(a + h);

        set(hPL, 'XData', a - h, 'YData', yL)
        set(hPR, 'XData', a + h, 'YData', yR)

        % Infinite limit: let the window follow the points as h shrinks
        % (width of the x window ~ 4h, y window grows to hold both heights)
        wx = halfW;
        if any(isinf(E.L))
            wx = min(halfW, 4*h);
            xlim(ax, a + wx*[-1 1])
            yv = [yL yR];  yv = yv(isfinite(yv));
            lo = min([E.yWin(1), yv]);  hi = max([E.yWin(2), yv]);
            pad = 0.15*(hi - lo);
            ylim(ax, [lo, hi + pad])
        end
        set(hLimL, 'XData', [a - wx, a], 'YData', yL*[1 1])
        set(hLimR, 'XData', [a, a + wx], 'YData', yR*[1 1])

        if ~atLim
            title(ax, {E.name, sprintf('$f(a - h) = %.6g$,  $f(a + h) = %.6g$', yL, yR)})
            return
        end

        % h -> 0: the verdict
        sideStr = {limStr(E.L(1)), limStr(E.L(2))};
        if isnan(E.fa), faStr = 'undefined'; else, faStr = sprintf('%g', E.fa); end
        if any(isnan(E.L))
            verdict = 'the limit does NOT exist (no single height is approached)';
        elseif E.L(1) ~= E.L(2)
            verdict = 'left $\ne$ right, so the limit does NOT exist';
        elseif isinf(E.L(1))
            verdict = '$\lim f(x) = \infty$ (grows without bound; not a number)';
        else
            verdict = sprintf('$\\lim_{x \\to %g} f(x) = %g$', a, E.L(1));
        end
        title(ax, {E.name, sprintf('$\\lim_{x \\to a^-} f(x) = %s$,  $\\lim_{x \\to a^+} f(x) = %s$:  %s', ...
            sideStr{1}, sideStr{2}, verdict)})
    end

    % Text for a one-sided limit value
    function s = limStr(L)
        if isnan(L)
            s = '\mathrm{DNE}';
        elseif isinf(L)
            s = '\infty';
        else
            s = sprintf('%g', L);
        end
    end
end
