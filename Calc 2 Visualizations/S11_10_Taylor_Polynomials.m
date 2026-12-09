function S11_10_Taylor_Polynomials()
%% Taylor polynomials, their error and Taylor's inequality.
%  Top: f (black) and its Taylor polynomial of degree n about x = a,
%      T_n(x) = sum_{k=0}^n f^(k)(a)/k! (x - a)^k   (blue),
%  which matches f's value and first n derivatives at a. Raising n widens
%  the stretch where T_n hugs f; for ln x and 1/(1 - x) it never gets past
%  the radius of convergence, however large n is. Moving a moves the
%  region of good fit with it.
%  Bottom: the error |f(x) - T_n(x)| on a log scale, and (button) the
%  Taylor's inequality bound M |x - a|^(n+1)/(n+1)!, where M is the
%  largest |f^(n+1)| between a and x. The bound always sits above the
%  true error. Previous/Next switch functions.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for Calculus 2, following the style of his
% Math-Visualizations scripts.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% Each function: f, its k-th derivative at a (exact, so high n is safe),
% M(n, a, x) = max |f^(n+1)| between a and x, window and range of a
fns = struct( ...
    'f',    {@(x) exp(x), @(x) sin(x), @(x) cos(x), @(x) log(max(x, 0)) + 0./(x > 0), @(x) 1./(1 - x)}, ...
    'dk',   {@(k, a) exp(a), @(k, a) sin(a + k*pi/2), @(k, a) cos(a + k*pi/2), ...
             @(k, a) (k == 0)*log(a) + (k > 0)*(-1)^(k-1)*factorial(max(k-1, 0))/a^k, ...
             @(k, a) factorial(k)/(1 - a)^(k + 1)}, ...
    'M',    {@(n, a, x) exp(max(a, x)), @(n, a, x) 1 + 0*x, @(n, a, x) 1 + 0*x, ...
             @(n, a, x) factorial(n)./min(a, x).^(n + 1) + 0./(x > 0), ...
             @(n, a, x) factorial(n + 1)./min(abs(1 - a), abs(1 - x)).^(n + 2) + 0./((x < 1) == (a < 1))}, ...
    'xWin', {[-4 4], [-2*pi 2*pi], [-2*pi 2*pi], [0 4], [-2 2]}, ...
    'yWin', {[-2 12], [-2 2], [-2 2], [-3 2], [-3 6]}, ...
    'aLims', {[-2 2], [-pi pi], [-pi pi], [0.5 3], [-1 0.8]}, ...
    'a0',   {0, 0, 0, 1, 0}, ...
    'dx1',  {1, 1, 1, 0.5, -0.5}, ...   % title reports the error at x = a + dx1
    'name', {'$f(x) = e^x$', '$f(x) = \sin x$', '$f(x) = \cos x$', ...
             '$f(x) = \ln x$ (radius of convergence $a$)', '$f(x) = \frac{1}{1-x}$ (radius $|1 - a|$)'});

n0    = 3;      % starting degree
n_max = 20;     % largest degree
nx    = 600;    % x samples

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Taylor Polynomials', 2, "col");
axF = app.ax(1);   % f and T_n
axE = app.ax(2);   % error

%% Make the initial plots
% Top
yline(axF, 0, 'k-', 'LineWidth', 1);
hF   = plot(axF, NaN, NaN, 'k', 'LineWidth', 3);
hT   = plot(axF, NaN, NaN, 'b', 'LineWidth', 2.5);
hA   = plot(axF, NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 10);
legend(axF, [hF hT], {'$f(x)$', '$T_n(x)$'}, 'Location', 'northwest')

% Bottom
hErr   = plot(axE, NaN, NaN, 'b', 'LineWidth', 2.5);
hBound = plot(axE, NaN, NaN, 'r--', 'LineWidth', 2);
hAE    = xline(axE, 0, 'r:', 'LineWidth', 1.5);
set(axE, 'YScale', 'log')
ylim(axE, [1e-18 1e4])
xlabel(axE, '$x$');  ylabel(axE, '$|f(x) - T_n(x)|$')
legend(axE, [hErr hBound], {'true error', 'Taylor''s inequality bound'}, 'Location', 'north')

%% Precompute math for updates (filled in by setFunction)
Fn = fns(1);
xs = [];  fx = [];

%% Build UI
NumControls = 5;

nSlider = app.addControl('slider', 'Degree $n = $', 1, NumControls, @updatePlot, ...
    'Default', n0, 'Min', 0, 'Max', n_max, 'Number_format', '%d', 'Step', 1);

aSlider = app.addControl('slider', 'Center $a = $', 2, NumControls, @updatePlot, ...
    'Default', 0, 'Min', -2, 'Max', 2);

boundBtn = app.addControl('button', 'Show error bound', 3, NumControls, @updatePlot, ...
    'Toggle', ["Show error bound", "Hide error bound"]);

app.addPrevNext(4, NumControls, numel(fns), @setFunction);

setFunction(1);

% Shrink the plots so every title and label fits in the window
Fit_Axes_To_Titles(app);

%% Functions for UI elements
    function setFunction(k)
        Fn = fns(k);
        xs = linspace(Fn.xWin(1), Fn.xWin(2), nx);
        fx = Fn.f(xs);
        set(hF, 'XData', xs, 'YData', fx)
        xlim(axF, Fn.xWin);  ylim(axF, Fn.yWin);  xlim(axE, Fn.xWin)
        app.UpdateUISlider(aSlider, Fn.a0, 'Min', Fn.aLims(1), 'Max', Fn.aLims(2));
        title(axF, Fn.name)
        updatePlot();
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        n = round(nSlider.Value);
        a = aSlider.Value;

        % T_n(x) = sum f^(k)(a)/k! (x - a)^k, built term by term
        T    = zeros(size(xs));
        term = ones(size(xs));                   % (x - a)^k / k!
        for k = 0:n
            T = T + Fn.dk(k, a)*term;
            term = term.*(xs - a)/(k + 1);
        end
        set(hT, 'XData', xs, 'YData', T)
        set(hA, 'XData', a, 'YData', Fn.f(a))
        set(hAE, 'Value', a)

        % True error and Taylor's inequality bound
        err = abs(fx - T);
        err(err < 1e-16) = 1e-16;                % log scale; NaN (outside the domain) stays NaN
        set(hErr, 'XData', xs, 'YData', err)
        if boundBtn.Value
            B = Fn.M(n, a, xs).*abs(xs - a).^(n + 1)/factorial(n + 1);
            B(B < 1e-16) = 1e-16;
            set(hBound, 'XData', xs, 'YData', B, 'Visible', 'on')
        else
            set(hBound, 'Visible', 'off')
        end

        % Error at one sample point near a
        x1 = a + Fn.dx1;
        T1 = 0;  t1 = 1;
        for k = 0:n
            T1 = T1 + Fn.dk(k, a)*t1;
            t1 = t1*(x1 - a)/(k + 1);
        end
        line1 = sprintf('Degree $n = %d$ about $a = %.2f$:  at $x = %.2f$, $T_n = %.6f$, $f = %.6f$', ...
            n, a, x1, T1, Fn.f(x1));
        if boundBtn.Value
            % Taylor's inequality at the same point: the bound is never below the error
            B1 = Fn.M(n, a, x1)*abs(x1 - a)^(n + 1)/factorial(n + 1);
            line2 = sprintf('error $= %.2e \\le$ bound $\\frac{M}{(n+1)!}|x - a|^{n+1} = %.2e$', ...
                abs(Fn.f(x1) - T1), B1);
        else
            line2 = sprintf('error $= %.2e$', abs(Fn.f(x1) - T1));
        end
        title(axE, {line1, line2})
    end
end
