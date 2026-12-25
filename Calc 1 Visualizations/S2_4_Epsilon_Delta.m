function S2_4_Epsilon_Delta()
%% The precise definition of a limit (epsilon-delta).
%  lim_{x->a} f(x) = L means: for every epsilon > 0 there is a delta > 0
%  such that 0 < |x - a| < delta  forces  |f(x) - L| < epsilon.
%  The green band is L +- epsilon (the target), the blue band a +- delta
%  (your choice). Over the blue band the graph is drawn green where it
%  stays inside the target and red where it escapes. A delta works when
%  there is no red. The button shows the largest delta that works for
%  this epsilon (found numerically). Shrink epsilon and the delta has to
%  shrink too. For the jump no delta works once epsilon is smaller than
%  half the jump: the limit does not exist. Previous/Next switch examples.
%
%  Drag the diamonds on the edges of the bands: green ones up and down
%  (epsilon), blue ones left and right (delta). Both edges of a band move
%  together, because it is centered on L or on a.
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
    'f',    {@(x) 2*x + 1, @(x) x.^2, @(x) sqrt(max(x, 0)), @(x) 1 + 0.5*sign(x - 1)}, ...
    'a',    {1,            2,         1,                    1}, ...
    'L',    {3,            4,         1,                    1}, ...     % (candidate) limit
    'name', {'$\lim_{x \to 1} (2x + 1) = 3$ (here $\delta = \varepsilon/2$ works)', ...
             '$\lim_{x \to 2} x^2 = 4$', '$\lim_{x \to 1} \sqrt{x} = 1$', ...
             'jump at $x = 1$: is the limit 1?'});

eps0   = 0.5;           % starting epsilon
delta0 = 0.4;           % starting delta
halfW  = 1.2;           % x window: a +- halfW
nS     = 4000;          % samples on each side when testing delta

colOK  = [0.10 0.60 0.10];
colBad = [0.85 0.15 0.15];
colDel = [0.20 0.40 0.90];
epsAt  = 1.1;           % the epsilon diamonds sit this far left and right of a
delAt  = 1.35;          % the delta diamonds sit this far above and below L

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('The Precise Definition of a Limit', 1);
ax  = app.ax(1);

%% Make the initial plots
hEpsBand = patch(ax, NaN, NaN, colOK, 'FaceAlpha', 0.15, 'EdgeColor', colOK, 'LineStyle', '--');
hDelBand = patch(ax, NaN, NaN, colDel, 'FaceAlpha', 0.12, 'EdgeColor', colDel, 'LineStyle', '--');
hCurve   = plot(ax, NaN, NaN, '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 2);
hIn      = plot(ax, NaN, NaN, '-', 'Color', colOK,  'LineWidth', 4);
hOut     = plot(ax, NaN, NaN, '-', 'Color', colBad, 'LineWidth', 4);
hPt      = plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 10, 'LineWidth', 2);

E = exs(1);
hDrag = [];                            % the diamonds, made below the sliders
d  = linspace(1e-6, halfW, nS);        % distances |x - a| tested

xlabel(ax, '$x$ \quad (drag a diamond to change $\varepsilon$ or $\delta$)')

%% Build UI
NumControls = 5;

epsSlider = app.addControl('slider', '$\varepsilon = $', 1, NumControls, @updatePlot, ...
    'Default', eps0, 'Min', 0.02, 'Max', 1, 'Number_format', '%.3f');

delSlider = app.addControl('slider', '$\delta = $', 2, NumControls, @updatePlot, ...
    'Default', delta0, 'Min', 0.005, 'Max', 1, 'Number_format', '%.3f');

app.addControl('button', 'Use largest $\delta$', 3, NumControls, @useBest);

app.addPrevNext(4, NumControls, numel(exs), @setExample);

setExample(1);

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Draggable diamonds on the edges of the two bands
% The two of a pair sit at opposite ends, so they never cover each other,
% however thin the band gets.
hDrag = Drag_Handles_On_Curves(ax, [epsSlider epsSlider delSlider delSlider], ...
    @diamondPoints, @diamondCurve, @updatePlot, ...
    'Colors', [colOK; colOK; colDel; colDel], 'Snap', [0.1 0.1 0.05 0.05]);

    % Top and bottom edge (epsilon), right and left edge (delta)
    function P = diamondPoints()
        ep = epsSlider.Value;  dl = delSlider.Value;
        P  = [E.a - epsAt, E.L + ep
              E.a + epsAt, E.L - ep
              E.a + dl,    E.L - delAt
              E.a - dl,    E.L + delAt];
    end

    % The vertical (epsilon) or horizontal (delta) line diamond i moves on
    function [C, t] = diamondCurve(i)
        if i <= 2
            t = linspace(epsSlider.Min, epsSlider.Max, 1001)';
        else
            t = linspace(delSlider.Min, delSlider.Max, 1001)';
        end
        one = ones(size(t));
        switch i
            case 1, C = [(E.a - epsAt)*one, E.L + t];
            case 2, C = [(E.a + epsAt)*one, E.L - t];
            case 3, C = [E.a + t, (E.L - delAt)*one];
            case 4, C = [E.a - t, (E.L + delAt)*one];
        end
    end

%% Functions for UI elements
    function setExample(k)
        E  = exs(k);
        xs = linspace(E.a - halfW, E.a + halfW, 800);
        set(hCurve, 'XData', xs, 'YData', E.f(xs))
        set(hPt, 'XData', E.a, 'YData', E.L)
        xlim(ax, E.a + halfW*[-1 1]);  ylim(ax, E.L + [-1.6 1.6])
        view(ax, 2)                        % tells the diamonds the window has changed
        updatePlot();
    end

    % Largest delta for the current epsilon: up to the first escape on either side
    function dBest = bestDelta(ep)
        bad = abs(E.f(E.a - d) - E.L) >= ep | abs(E.f(E.a + d) - E.L) >= ep;
        iBad = find(bad, 1);
        if isempty(iBad)
            dBest = halfW;
        elseif iBad == 1
            dBest = 0;                                 % fails even right next to a
        else
            dBest = d(iBad - 1);  dBad = d(iBad);      % halve the gap in between
            for i = 1:30
                dm = (dBest + dBad)/2;
                if any(abs(E.f(E.a + dm*[-1 1]) - E.L) >= ep), dBad = dm; else, dBest = dm; end
            end
        end
    end

    function useBest(~, ~)
        dB = bestDelta(epsSlider.Value);
        if dB > 0
            app.UpdateUISlider(delSlider, dB, 'Min', min(delSlider.Min, dB));
        end
        updatePlot();
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        ep = epsSlider.Value;
        dl = delSlider.Value;
        xw = E.a + halfW*[-1 1];

        set(hEpsBand, 'XData', xw([1 2 2 1]), 'YData', E.L + ep*[-1 -1 1 1])
        set(hDelBand, 'XData', E.a + dl*[-1 1 1 -1], 'YData', E.L + 1.6*[-1 -1 1 1])

        % Graph over 0 < |x - a| < delta, split into inside / outside the target
        in = dl*(1 - 1e-9);                            % the ends themselves are not included
        xd = [linspace(E.a - in, E.a - 1e-9, 300), NaN, linspace(E.a + 1e-9, E.a + in, 300)];
        yd = E.f(xd);
        inside = abs(yd - E.L) < ep;
        yIn = yd;  yIn(~inside) = NaN;
        yOut = yd; yOut(inside) = NaN;
        set(hIn,  'XData', xd, 'YData', yIn)
        set(hOut, 'XData', xd, 'YData', yOut)

        dB = bestDelta(ep);
        if any(~inside & ~isnan(xd))
            verdict = sprintf('$\\delta = %.3f$ FAILS (red part escapes the band)', dl);
        else
            verdict = sprintf('$\\delta = %.3f$ WORKS (so does any smaller $\\delta$)', dl);
        end
        if dB > 0
            bestStr = sprintf('largest working $\\delta \\approx %.4f$ for this $\\varepsilon$', dB);
        else
            bestStr = 'NO $\delta$ works for this $\varepsilon$';
        end
        title(ax, {E.name, sprintf('$\\varepsilon = %.3f$:  %s;  %s', ep, verdict, bestStr)})
        if ~isempty(hDrag), hDrag.update(), end
    end
end
