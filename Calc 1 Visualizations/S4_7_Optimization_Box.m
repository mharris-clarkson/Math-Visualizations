function S4_7_Optimization_Box()
%% Optimization: the largest open box from a sheet of paper.
%  Cut a square of side x from each corner of an 8.5 x 11 inch sheet and
%  fold up the sides. The box (left) has volume
%      V(x) = x (11 - 2x)(8.5 - 2x),   0 <= x <= 4.25.
%  Small x gives a flat box, large x a narrow one, so the best x is in
%  between. The flat sheet with its cut corners is drawn under the box.
%  Right: every box tried leaves a dot (x, V(x)), so the class builds the
%  graph of V by experiment and can guess the best x before seeing it.
%  The button then reveals the whole curve V(x) and its maximum, where
%  V'(x) = 0 (star); "Clear dots" starts a new round.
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
Ls = 11;          % sheet length (in)
Ws = 8.5;         % sheet width (in)
x0 = 0.5;         % starting cut size
boxCol = [0.95 0.80 0.55];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Optimization: the Largest Box', 2);
ax3 = app.ax(1);   % the box
axV = app.ax(2);   % V(x)
view(ax3, -30, 30)

%% Precompute math for updates
V     = @(x) x.*(Ls - 2*x).*(Ws - 2*x);
xMax  = Ws/2;
xBest = Roots_1D(@(x) Diff_f(V, x), [0.01 xMax - 0.01]);
xBest = xBest(1);                            % the first root of V' is the maximum
VBest = V(xBest);

%% Make the initial plots
% Left: flat sheet outline (with corner cuts) and the folded box
hSheet = plot3(ax3, NaN, NaN, NaN, 'k--', 'LineWidth', 1);
hBox   = patch(ax3, 'Faces', 1:4, 'Vertices', NaN(4,3), 'FaceColor', boxCol, ...
    'EdgeColor', 'k', 'LineWidth', 1.5, 'FaceAlpha', 0.9);
axis(ax3, 'equal')
xlim(ax3, [0 Ls]);  ylim(ax3, [0 Ws]);  zlim(ax3, [0 xMax])

% Right: dots for the boxes tried, V(x) and its maximum (hidden at first)
xs = linspace(0, xMax, 400);
hTried = plot(axV, NaN, NaN, 'o', 'Color', [0.3 0.3 0.3], 'MarkerFaceColor', [0.7 0.7 0.7], ...
    'MarkerSize', 7, 'LineStyle', 'none');
hCurve = plot(axV, xs, V(xs), 'b', 'LineWidth', 3, 'Visible', 'off');
hBest  = plot(axV, xBest, VBest, 'p', 'MarkerFaceColor', 'y', 'MarkerEdgeColor', 'k', ...
    'MarkerSize', 20, 'Visible', 'off');
hNow   = plot(axV, NaN, NaN, 'ko', 'MarkerFaceColor', 'r', 'MarkerSize', 10);
hNowL  = xline(axV, x0, 'r:', 'LineWidth', 1.5);
xlim(axV, [0 xMax]);  ylim(axV, [0 1.15*VBest])
xlabel(axV, 'cut size $x$ (in)');  ylabel(axV, '$V(x)$ (in$^3$)')

triedX = [];      % cut sizes tried so far (rounded to 0.05 in)

%% Build UI
NumControls = 4;

xSlider = app.addControl('slider', 'Cut $x = $', 1, NumControls, @updatePlot, ...
    'colOrRow', 'row', 'Default', x0, 'Min', 0, 'Max', xMax, 'AddToEnd', ' in');

showBtn = app.addControl('button', 'Show $V(x)$ and the best $x$', 2, NumControls, @updatePlot, ...
    'colOrRow', 'row', 'Toggle', ["Show $V(x)$ and the best $x$", "Hide $V(x)$"]);

app.addControl('button', 'Jump to the best $x$', 3, NumControls, @jumpBest, 'colOrRow', 'row');
app.addControl('button', 'Clear dots', 4, NumControls, @clearDots, 'colOrRow', 'row');

updatePlot();

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Functions for UI elements
    function jumpBest(~, ~)
        xSlider.Value = xBest;
        if ~showBtn.Value                      % jumping gives the answer away: show it
            showBtn.Value = true;
            showBtn.String = "Hide $V(x)$";
            showBtn.UserData.setColor(true);
        end
        updatePlot();
    end

    function clearDots(~, ~)
        triedX = [];
        updatePlot();
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        x = xSlider.Value;

        % Flat sheet with the four corner squares removed
        sx = [x, Ls-x, Ls-x, Ls, Ls, Ls-x, Ls-x, x, x, 0, 0, x, x];
        sy = [0, 0,    x,    x,  Ws-x, Ws-x, Ws, Ws, Ws-x, Ws-x, x, x, 0];
        set(hSheet, 'XData', sx, 'YData', sy, 'ZData', 0*sx)

        % Open box: bottom and four sides, sitting over the middle of the sheet
        P = [x x 0; Ls-x x 0; Ls-x Ws-x 0; x Ws-x 0];          % bottom corners
        T = P + [0 0 x];                                       % top corners
        Vt = [P; T];
        F  = [1 2 3 4; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
        set(hBox, 'Vertices', Vt, 'Faces', F)

        % Every box tried leaves a dot on the V(x) graph
        triedX = unique([triedX, round(20*x)/20]);
        set(hTried, 'XData', triedX, 'YData', V(triedX))
        set(hNow, 'XData', x, 'YData', V(x))
        set(hNowL, 'Value', x)

        shown = logical(showBtn.Value);
        set([hCurve hBest], 'Visible', onoff(shown))
        if shown
            title(axV, {sprintf('Maximum where $V''(x) = 0$:  $x = %.4f$ in', xBest), ...
                sprintf('$V = %.3f$ in$^3$  (the ends give $V(0) = V(%.2f) = 0$)', VBest, xMax)})
        else
            [Vtop, iTop] = max(V(triedX));
            title(axV, {'Each box tried adds a dot $(x, V(x))$', 'Where is the top?', ...
                sprintf('Best so far: $x = %.2f$ in, $V = %.3f$ in$^3$', triedX(iTop), Vtop)})
        end

        title(ax3, {sprintf('$%.2f \\times %.2f \\times %.2f$ box', Ls - 2*x, Ws - 2*x, x), ...
            sprintf('$V = %.3f$ in$^3$', V(x))})
    end
end
