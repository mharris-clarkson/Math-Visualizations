function S14_2_Limit_examples()
%% Path-dependent limits at (0,0): Ex 3, Ex 4 and Ex 5 in one figure.
%  A button steps through the three examples
%     Ex 3:  f(x,y) = (2x^2 - y^2)/(x^2 + 2y^2)
%     Ex 4:  f(x,y) = xy/(x^2 + 4y^2)
%     Ex 5:  f(x,y) = x^2 y/(x^4 + 3y^2)
%  and a slider sets the slope m of the path toward the origin. The two
%  ends of the slider stand for m -> -infinity and m -> +infinity: the path
%  is drawn with a very steep slope (+/- mInf), so it hugs the y-axis.
%  Ex 5 also has a button that switches the path between lines y = mx and
%  parabolas y = mx^2, which shows that every line can give the same limit
%  while a parabola gives another.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
mMax = 30;
ex(1) = struct('name', 'Ex 3', 'f', @(x,y) (2*x.^2 - y.^2) ./ (x.^2 + 2*y.^2), ...
    'tex', '\frac{2x^2-y^2}{x^2+2y^2}', 'parabola', false);
ex(2) = struct('name', 'Ex 4', 'f', @(x,y) (x.*y) ./ (x.^2 + 4*y.^2), ...
    'tex', '\frac{xy}{x^2+4y^2}', 'parabola', false);
ex(3) = struct('name', 'Ex 5', 'f', @(x,y) (x.^2 .* y) ./ (x.^4 + 3*y.^2), ...
    'tex', '\frac{x^2y}{x^4+3y^2}', 'parabola', true);
xmin = -1; xmax = 1;
ymin = -1; ymax = 1;
nGrid     = 200;    % surface resolution
m0        = 0;      % starting slope for every example
mInf      = 10^10;  % slope used for m -> +/- infinity at the slider ends
zeroTol   = 1e-3;   % limits smaller than this are shown as 0
pathColor = 'g';    % colour of the path toward (0,0)
zLiftFrac = 0.01;   % path drawn this fraction of the surface height above it
view3D    = [-37.5, 30];  % [azimuth elevation] of the 3D view (top view is [0 90])

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Path-Dependent Limits at $(0,0)$', 1);

%% State
k = 1;          % current example
zLift = 0;      % set from the surface's height range
lastKey = '';   % example/path/end state the title was last built for

%% Make the initial plots
[xg, yg] = meshgrid(linspace(xmin, xmax, nGrid));
zg = ex(k).f(xg, yg);
hSurf = surf(app.ax, xg, yg, zg);
shading(app.ax, 'flat')
Pretty_Color_Centered(app.ax, zg, 'colorbar', 'on');
zLift = zLiftFrac * (max(zg(:)) - min(zg(:)));
plot3(app.ax, 0, 0, 0.001, 'ko', 'MarkerSize', 10, 'LineWidth', 2)

t = linspace(-1, 1, 400);   % path reaches (0,0) at t = 0
hPath = plot3(app.ax, NaN, NaN, NaN, 'Color', pathColor, 'LineWidth', 2);

Pretty_Plot(app.ax)
xlim(app.ax, [xmin xmax])
ylim(app.ax, [ymin ymax])
view(app.ax, 0, 90)

%% Build UI
NumControls = 4;

% The max end of the slider is m -> +infinity (value mInf); the min end
% (m -> -infinity) is handled in updatePlot, as the slider has one limit end.
mSlider = app.addControl('slider', '$m = $', 1, NumControls, @updatePlot, ...
    'Default', m0, 'Min', -mMax, 'Max', mMax, 'colOrRow', 'row', ...
    'LimitLabel', '$m \to \infty$', 'LimitAt', "max", 'LimitValue', mInf);

btnEx = app.addControl('button', ['Example: ' ex(k).name], 2, NumControls, ...
    @nextExample, 'colOrRow', 'row');

btnPath = app.addControl('button', '', 3, NumControls, @(~,~) updatePlot(), ...
    'colOrRow', 'row', 'Toggle', ["Path: $y = mx$", "Path: $y = mx^2$"], ...
    'ColorChange', true, 'Visible', 'off');

% Opens in the top view, so the button first goes to 3D
btnView = app.addControl('button', '', 4, NumControls, @toggleView, ...
    'colOrRow', 'row', 'Toggle', ["3D View", "Top View"]);

% Room for the title's fraction
app.ax.Position(4) = app.ax.Position(4) - 0.05;

updatePlot();

%% Functions for UI elements
    function toggleView(~, ~)
        if logical(btnView.Value)
            Animate_View(app.ax, view3D(1), view3D(2))
        else
            Animate_View(app.ax, 0, 90)
        end
    end

    function nextExample(~, ~)
        k = mod(k, numel(ex)) + 1;
        btnEx.String = ['Example: ' ex(k).name];

        zg = ex(k).f(xg, yg);
        set(hSurf, 'ZData', zg, 'CData', zg)
        Pretty_Color_Centered(app.ax, zg, 'colorbar', 'on');
        zLift = zLiftFrac * (max(zg(:)) - min(zg(:)));

        % Line/parabola button only for Ex 5; every example starts on lines
        btnPath.Value   = false;
        btnPath.Visible = onoff(ex(k).parabola);

        app.UpdateUISlider(mSlider, m0);
        updatePlot();
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        E = ex(k);
        isParabola = E.parabola && btnPath.Value;

        % Max end: m -> +infinity (slider limit). Min end: m -> -infinity.
        atMax = app.isAtLimit(mSlider);
        atMin = mSlider.Value <= mSlider.Min + 1e-9*(mSlider.Max - mSlider.Min);
        m = app.getValue(mSlider);
        if atMin, m = -mInf; end

        if isParabola
            tt = t * min(1, 1/sqrt(abs(m)));
            yp = m * tt.^2;
        else
            tt = t * min(1, 1/abs(m));
            yp = m * tt;
        end
        xp = tt;
        zp = E.f(xp, yp);
        % Drawn slightly above the surface so steep paths do not dip into it
        set(hPath, 'XData', xp, 'YData', yp, 'ZData', zp + zLift);

        % At either end the path (and so the title) no longer changes
        key = sprintf('%d%d%d%d', k, isParabola, atMax, atMin);
        if (atMax || atMin) && strcmp(key, lastKey)
            return
        end
        lastKey = key;

        if atMax
            pathStr = '$x = 0$ $(m \to \infty)$';
        elseif atMin
            mSlider.UserData.label.String = '$m \to -\infty$';
            pathStr = '$x = 0$ $(m \to -\infty)$';
        elseif isParabola
            pathStr = sprintf('$y = %.2f x^2$', m);
        else
            pathStr = sprintf('$y = %.2f x$', m);
        end

        lv = Limit_Along_Path(zp, tt, 'ZeroTol', zeroTol);
        title(app.ax, sprintf('%s: $f(x,y) = %s$, limit along %s: $%.4f$', ...
            E.name, E.tex, pathStr, lv))
    end
end
