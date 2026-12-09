function S2_8_Derivative_as_a_Function()
%% The derivative as a function: f' records the slope of f everywhere.
%  Top: f with its tangent line at x (slider). Bottom: the slope of that
%  tangent plotted as a height, f'(x). Sliding x traces out the graph of
%  f' (the faint curve shows all of it when the button is on). Read the
%  connections: f' = 0 where f has a horizontal tangent, f' > 0 where f
%  rises, f' < 0 where it falls. |x| has a corner and x^(1/3) a vertical
%  tangent at 0: f'(0) does not exist there, and f' jumps or blows up.
%  Previous/Next switch functions.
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
% Each function: f, points where f' does not exist, window, f' plot range
exs = struct( ...
    'f',    {@(x) x.^3 - 3*x, @(x) sin(x), @(x) exp(x), @(x) abs(x), @(x) nthroot(x, 3)}, ...
    'bad',  {[],              [],          [],          0,           0}, ...
    'xWin', {[-2.5 2.5],      [-2*pi 2*pi], [-3 2],     [-2 2],      [-2 2]}, ...
    'dWin', {[-4 12],         [-1.5 1.5],  [-0.5 8],    [-1.5 1.5],  [0 4]}, ...
    'name', {'$f(x) = x^3 - 3x$', '$f(x) = \sin x$ (so $f'' = \cos x$)', '$f(x) = e^x$ (so $f'' = f$)', ...
             '$f(x) = |x|$ (corner at 0)', '$f(x) = \sqrt[3]{x}$ (vertical tangent at 0)'});

nx      = 600;
tanHalf = 1;      % half length of the tangent segment (in x)
colD    = [0.85 0.15 0.15];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('The Derivative as a Function', 2, "col");
axF = app.ax(1);   % f and its tangent
axD = app.ax(2);   % f'

%% Make the initial plots
yline(axF, 0, 'k-', 'LineWidth', 1);
hF    = plot(axF, NaN, NaN, 'b', 'LineWidth', 3);
hTan  = plot(axF, NaN, NaN, '-', 'Color', colD, 'LineWidth', 2.5);
hPF   = plot(axF, NaN, NaN, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 10);
ylabel(axF, '$f(x)$')

yline(axD, 0, 'k-', 'LineWidth', 1);
hDall = plot(axD, NaN, NaN, '-', 'Color', [0.8 0.8 0.8], 'LineWidth', 2);
hDsof = plot(axD, NaN, NaN, '-', 'Color', colD, 'LineWidth', 3);
hPD   = plot(axD, NaN, NaN, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 10);
hX    = [xline(axF, 0, 'k:', 'LineWidth', 1.5), xline(axD, 0, 'k:', 'LineWidth', 1.5)];
ylabel(axD, '$f''(x)$');  xlabel(axD, '$x$')

E = exs(1);
xs = [];  dx = [];

%% Build UI
NumControls = 4;

xSlider = app.addControl('slider', '$x = $', 1, NumControls, @updatePlot, ...
    'Default', -2, 'Min', -2.5, 'Max', 2.5);

allBtn = app.addControl('button', 'Show all of $f''$', 2, NumControls, @updatePlot, ...
    'Toggle', ["Show all of $f'$", "Hide the rest of $f'$"]);

app.addPrevNext(3, NumControls, numel(exs), @setExample);

setExample(1);

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Functions for UI elements
    function setExample(k)
        E  = exs(k);
        xs = linspace(E.xWin(1), E.xWin(2), nx);
        dx = Diff_f(E.f, xs);
        for b = E.bad                                  % no derivative here: break the curve
            dx(abs(xs - b) < 2*diff(E.xWin)/nx) = NaN;
        end
        set(hF, 'XData', xs, 'YData', E.f(xs))
        set(hDall, 'XData', xs, 'YData', dx)
        fv = E.f(xs);
        set([axF axD], 'XLim', E.xWin)
        ylim(axF, [min(fv), max(fv)] + 0.15*(max(fv) - min(fv))*[-1 1]);  ylim(axD, E.dWin)
        app.UpdateUISlider(xSlider, E.xWin(1) + 0.1*diff(E.xWin), 'Min', E.xWin(1), 'Max', E.xWin(2));
        title(axF, E.name)
        updatePlot();
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        x  = xSlider.Value;
        fx = E.f(x);
        isBad = any(abs(x - E.bad) < 0.02);
        m  = Diff_f(E.f, x);

        set(hPF, 'XData', x, 'YData', fx)
        set(hX, 'Value', x)
        set(hDall, 'Visible', onoff(allBtn.Value))
        in = xs <= x;
        set(hDsof, 'XData', xs(in), 'YData', dx(in))

        if isBad
            set(hTan, 'XData', NaN, 'YData', NaN)
            set(hPD,  'XData', NaN, 'YData', NaN)
            title(axD, sprintf('$f''(%.2f)$ does NOT exist (corner or vertical tangent)', x))
        else
            tl = x + tanHalf*[-1 1];
            set(hTan, 'XData', tl, 'YData', fx + m*(tl - x))
            set(hPD,  'XData', x, 'YData', m)
            title(axD, sprintf('Slope of the tangent at $x = %.2f$:  $f''(%.2f) = %.4f$', x, x, m))
        end
    end
end
