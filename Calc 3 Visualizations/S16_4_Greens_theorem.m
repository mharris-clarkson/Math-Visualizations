function S16_4_Greens_theorem()
%% Visualizes Green's theorem.
%
%  For a closed curve C (counterclockwise) bounding a region D:
%
%    line integral of F . dr around C  =  double integral of the curl over D
%
%    oint_C F . dr  =  iint_D ( dQ/dx - dP/dy ) dA
%
%  Field:   F = (P, Q) = (-y, x^2)        curl = dQ/dx - dP/dy = 2x + 1
%  Region:  the unit disk D, with C the unit circle.
%  Both sides equal pi (the 2x term vanishes by symmetry, leaving area(D)).
%
%    Left   : the boundary C and the field F. A dot walks around C. The chords
%             of the current partition are colored by the sign of F . dr
%             (blue aids the motion, red opposes it) and are dim until the dot
%             has passed them.
%    Middle : the curl of F as a heat map over the whole plane, so it is clear
%             the curl belongs to the field everywhere. The boundary of D is
%             the black circle.
%    Right  : one box per chord over its arc length. The box height is F . T
%             (so its area is the term F . dr) and the running total of the
%             areas converges to the double integral.
%
%  Controls:
%    n slider - number of chords. Its last value shows n -> infinity.
%    s slider - arc length the dot has traveled around C, in multiples of
%               pi (e.g. s = 1.25 pi).
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
%
close all

%% Load libraries (before the first helper, curl2_f, is used)
run('setup.m')

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% Field F = (P, Q); its curl dQ/dx - dP/dy is computed numerically (curl2_f)
% and the double integral of the curl over D is computed with integral2.
% If you change F or D also update the boundary curve C below.
P    = @(x,y) -y;
Q    = @(x,y)  x.^2;
curl = @(x,y) curl2_f(P, Q, x, y);

% Region D (the unit disk): x in xRange, yBot(x) <= y <= yTop(x)
xRange = [-1 1];
yBot   = @(x) -sqrt(1 - x.^2);
yTop   = @(x)  sqrt(1 - x.^2);
exact  = integral2(curl, xRange(1), xRange(2), yBot, yTop);  % iint_D curl dA

% Boundary curve C, counterclockwise for t in [0, tEnd]
xC   = @(t) cos(t);
yC   = @(t) sin(t);
tEnd = 2*pi;

% Slider settings
n_min = 3;      % smallest number of chords
n_max = 60;     % largest finite n on the slider. One step past it is "infinity"
n0    = n_max + 1; % initial slider value. n_max + 1 is the n -> infinity step
N_inf = 1000;   % number of chords used to represent n -> infinity
nHeads  = 14;   % arrowheads drawn along the path when n -> infinity
headLen = 0.26; % length of those arrows (data units)

% Window shown in the two xy plots
lims = [-1.2 1.2];

% Colors
cPos   = [0   0   0.7];   % blue  -- positive F.dr term
cNeg   = [0.7 0   0  ];   % red   -- negative F.dr term
cExact = [0   0.5 0  ];   % green -- exact value
cTrail = [0.2 0.2 0.2];   % dark gray -- part of C already traveled
cDot   = [1   0.6 0  ];   % orange -- the moving dot

% Curl heat map: cmocean balance, flipped so blue is positive like the F.dr terms
curlMap = '-balance';

% Field arrows in the middle plot
nCols      = 15;                   % arrows across the plot
arrowFrac  = 0.9;                  % longest arrow / grid spacing on screen
arrowReach = 1.4;                  % arrows drawn where x^2 + y^2 <= arrowReach
arrowInset = 0.04;                 % arrows start this fraction of the window in
fieldColor = [0.3 0.3 0.3];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================

%% Build an applet that holds the figure, plots and all UI elements
app = uiFigure('Green''s Theorem', 3);   % repositioned below
axC = app.ax(1); % curl heat map
axM = app.ax(2); % boundary and field
axR = app.ax(3); % boxes and running total

%% Optional math functions for plot computations
% Move quiver h to the entries selected by mask (NaN when none)
    function setArrows(h, x, y, u, v, mask, lw, head)
        if any(mask)
            x = x(mask); y = y(mask); u = u(mask); v = v(mask);
        else
            x = NaN; y = NaN; u = NaN; v = NaN;
        end
        set(h, 'XData', x, 'YData', y, 'UData', u, 'VData', v, ...
            'LineWidth', lw, 'MaxHeadSize', head);
    end

% Columns of M selected by mask, or one column of NaN when nothing is selected
    function Mo = pick(M, mask)
        if any(mask)
            Mo = M(:, mask);
        else
            Mo = NaN(size(M,1), 1);
        end
    end

% Lighter color for the chords the dot has not reached yet
    function c = tint(c)
        c = 0.35*c + 0.65*[1 1 1];
    end

%% ============== Make the initial plots =================================
% Arc length along C. tArc maps between the parameter t and the arc length s.
tArc = linspace(0, tEnd, 5001);
sArc = [0, cumsum(hypot(diff(xC(tArc)), diff(yC(tArc))))];
L    = sArc(end); % total length of C

% Boundary curve for display
tFine = linspace(0, tEnd, 500);
xBnd  = xC(tFine);
yBnd  = yC(tFine);

% max |F . T| along C, for the y limits of the right plot
dxF = diff(xC(tArc));
dyF = diff(yC(tArc));
mxF = 0.5*(xC(tArc(1:end-1)) + xC(tArc(2:end)));
myF = 0.5*(yC(tArc(1:end-1)) + yC(tArc(2:end)));
ftMax = max(abs((P(mxF,myF).*dxF + Q(mxF,myF).*dyF)./hypot(dxF,dyF)));

%% ---- Left panel: curl of F over the whole plane ----
xvec = linspace(lims(1), lims(2), 300);
yvec = linspace(lims(1), lims(2), 300);
[Xg, Yg] = meshgrid(xvec, yvec);
Curl_grid = curl(Xg, Yg);
% Keep only the region D (same region as the exact integral)
inD = Xg >= xRange(1) & Xg <= xRange(2) & Yg >= yBot(Xg) & Yg <= yTop(Xg);
Curl_grid(~inD) = NaN;
imagesc(axC, xvec, yvec, Curl_grid, 'AlphaData', inD);
set(axC, 'YDir', 'normal');

% Diverging map centred on zero
colormap(axC, Pretty_Colormap(curlMap));
clim(axC, max(abs(Curl_grid(inD)))*[-1 1]);
cb = colorbar(axC, 'Location', 'southoutside'); % below, so the panels can be wider
cb.Label.String = '$\mathrm{curl}\,\vec{F}$';
cb.Label.Interpreter = 'latex';
cb.Label.FontSize = 18;

% The boundary of D and the label for D
plot(axC, xBnd([1:end 1]), yBnd([1:end 1]), 'k-', 'LineWidth', 2.5);
text(axC, 0.1, 0, '$D$', 'FontSize', 26, 'HorizontalAlignment', 'center');

%% ---- Middle panel: boundary, field and the moving dot ----
hField = gobjects(0); % drawn by buildField
plot(axM, xBnd([1:end 1]), yBnd([1:end 1]), 'k-', 'LineWidth', 1.2);
hTrail = plot(axM, NaN, NaN, '-', 'Color', cTrail, 'LineWidth', 3);
% Colored chords for n -> infinity, one NaN-separated line per color
chordCol = {cPos, tint(cPos), cNeg, tint(cNeg)}; % passed+, ahead+, passed-, ahead-
hChord = gobjects(1,4);
for g = 1:4
    hChord(g) = plot(axM, NaN, NaN, '-', 'Color', chordCol{g}, 'LineWidth', 3);
end
% Chord arrows, one quiver per color group
hArr = gobjects(1,4);
for g = 1:4
    hArr(g) = quiver(axM, NaN, NaN, NaN, NaN, 0, 'Color', chordCol{g}, 'AutoScale', 'off');
end
hDot   = plot(axM, NaN, NaN, 'o', 'MarkerSize', 8, ...
    'MarkerFaceColor', cDot, 'MarkerEdgeColor', 'k', 'LineWidth', 1.2);

doubleStr = sprintf('Double integral $=%.4f$', exact);
lastInf = []; % last n mode, so the labels change only when it changes

%% ---- Right panel: boxes over arc length and the running total ----
yline(axR, 0, 'k-', 'LineWidth', 1.2);
hExact  = yline(axR, exact, '--', 'Color', cExact, 'LineWidth', 2);
boxAlpha = [0.60 0.20 0.60 0.20]; % passed+, ahead+, passed-, ahead-
hBox = gobjects(1,4);
for g = 1:4
    hBox(g) = patch(axR, NaN(4,1), NaN(4,1), chordCol{1 + 2*(g > 2)}, ...
        'FaceAlpha', boxAlpha(g), 'EdgeColor', 'k', 'LineWidth', 0.6);
end
hBoxLeg = patch(axR, NaN, NaN, [0.55 0.55 0.55], 'FaceAlpha', 0.5, 'EdgeColor', 'k'); % legend entry
hCum    = plot(axR, NaN, NaN, 'k-o', 'LineWidth', 1.8, 'MarkerSize', 4, 'MarkerFaceColor', 'k');
hCumDot = plot(axR, NaN, NaN, 'o', 'MarkerSize', 8, ...
    'MarkerFaceColor', cDot, 'MarkerEdgeColor', 'k', 'LineWidth', 1.2);

%% Plot elements are done - Make pretty
Pretty_Plot(axC);
Pretty_Plot(axM);
Pretty_Plot(axR);
grid(axC, 'off')

% Same scale in x and y, so the unit circle is round
whole = ceil(lims(1)):floor(lims(2)); % short tick labels leave more room
set([axC axM], 'XLim', lims, 'YLim', lims, 'XTick', whole, 'YTick', whole, ...
    'DataAspectRatio', [1 1 1])

% Fixed arc length axis, with room below for the legend
yHi = 1.3*max(exact, ftMax);
yLo = -1.1*ftMax;
xlim(axR, [0 L])
ylim(axR, [yLo - 0.35*(yHi - yLo), yHi])

xlabel(axR, 'Arc length $s$ along $C$')

title(axC, 'Curl of $\vec{F}$', 'FontSize', 15)
title(axR, {'Green''s Theorem: Line Integral $=$ Double Integral', ...
    ['$\int_C \vec{F}\cdot d\vec{r}=\int\int_D \mathrm{curl}\,\vec{F}\,dA=', sprintf('%.4f', exact), '$']}, 'FontSize', 15)

% Legend strings change with n
leg = legend(axR, [hBoxLeg, hCum, hExact], {'', '', ''}, 'Location', 'southeast', 'FontSize', 13, 'AutoUpdate', 'off');

%% Build UI
NumControls = 2;

% Number of chords; the last value stands for n -> infinity
nSlider = app.addControl('slider', '$n = $', 1, NumControls, @updatePlot, ...
    'Default', n0, 'Min', n_min, 'Max', n_max + 1, 'Number_format', '%d', 'colOrRow', 'row', ...
    'Step', 1, 'LimitLabel', '$n \to \infty$');

% Arc length traveled by the dot; the slider holds s/pi
sSlider = app.addControl('slider', '$s = $', 2, NumControls, @updatePlot, ...
    'Default', L/pi, 'Min', 0, 'Max', L/pi, 'Number_format', '%.2f', ...
    'AddToEnd', '$\pi$', 'colOrRow', 'row');

% The square panels and the field depend on the window size, so redo both on resize
app.fig.SizeChangedFcn = @(~,~) resizePanels();
drawnow
resizePanels();

updatePlot()

%% Functions for UI elements
% Two square panels as large as the window allows and the graph beside them.
% The tops line up; the colorbar goes below the middle panel.
    function resizePanels()
        figPos = getpixelposition(app.fig);
        side   = min(0.278*figPos(3), 0.55*figPos(4)); % pixels
        w   = side/figPos(3);
        h   = side/figPos(4);
        top = 0.87;
        axM.Position = [0.330 - w, top - h, w, h];
        axC.Position = [0.650 - w, top - h, w, h];
        axR.Position = [0.713, top - h, 0.242, h];
        buildField();
    end

% Field arrows on a grid that is even on screen (Field_Arrows_On_Screen),
% only where x^2 + y^2 <= arrowReach; the grid range comes from lims
    function buildField()
        gw = lims + arrowInset*diff(lims)*[1 -1];
        hField = Field_Arrows_On_Screen(axM, P, Q, gw, gw, nCols, ...
            'Handle', hField, 'ArrowFrac', arrowFrac, 'Color', fieldColor, ...
            'Mask', @(x,y) x.^2 + y.^2 <= arrowReach);
    end

%% Main Draw update function. All initial plot functions are updated below.
    function updatePlot(~, ~)
        %% Number of chords from the slider
        nVal = round(nSlider.Value);
        if nSlider.Value ~= nVal
            nSlider.Value = nVal;
        end
        isInf = nVal > n_max;
        if isInf
            n = N_inf;
        else
            n = nVal;
        end

        % min: pi*(L/pi) can round to just above L
        s = min(pi*sSlider.Value, L);

        %% Update data
        tEdges = linspace(0, tEnd, n+1);
        tMid   = 0.5*(tEdges(1:n) + tEdges(2:n+1));

        xEdge = xC(tEdges);  yEdge = yC(tEdges);
        xMid  = xC(tMid);    yMid  = yC(tMid);
        dX = diff(xEdge);
        dY = diff(yEdge);

        % Arc length of each chord and the terms F(r_k^*) . Delta_r_k
        sEdge   = interp1(tArc, sArc, tEdges);
        dots    = P(xMid,yMid).*dX + Q(xMid,yMid).*dY;
        height  = dots./diff(sEdge);  % box area is the term
        cumDots = cumsum(dots);

        isPos  = dots >= 0;
        isDone = sEdge(2:end) <= s + 1e-9; % chords the dot has passed

        % Running total up to s
        sCum = unique([sEdge(sEdge <= s + 1e-9), s]);
        vCum = interp1(sEdge, [0, cumDots], sCum);

        %% Update plots: middle panel
        tS = interp1(sArc, tArc, s);
        tTrail = linspace(0, tS, 200);
        set(hTrail, 'XData', xC(tTrail), 'YData', yC(tTrail));
        set(hDot,   'XData', xC(tS),     'YData', yC(tS));

        mk = {isPos & isDone, isPos & ~isDone, ~isPos & isDone, ~isPos & ~isDone};
        if isInf
            % Colored path as line pieces, no arrows
            Xs = [xEdge(1:n); xEdge(2:n+1); NaN(1,n)];
            Ys = [yEdge(1:n); yEdge(2:n+1); NaN(1,n)];
            for g = 1:4
                set(hChord(g), 'XData', reshape(Xs(:,mk{g}),[],1), 'YData', reshape(Ys(:,mk{g}),[],1));
            end
            % A few arrows along the path to show the direction
            kk   = round(linspace(1, n, nHeads + 1));
            kk   = kk(1:end-1) + round(n/(2*nHeads));
            tlen = hypot(dX(kk), dY(kk));
            ux   = headLen*dX(kk)./tlen;
            uy   = headLen*dY(kk)./tlen;
            for g = 1:4
                setArrows(hArr(g), xMid(kk) - ux/2, yMid(kk) - uy/2, ux, uy, mk{g}(kk), 3, 1);
            end
        else
            set(hChord, 'XData', NaN, 'YData', NaN)
            for g = 1:4
                setArrows(hArr(g), xEdge(1:n), yEdge(1:n), dX, dY, mk{g}, 2.2, 0.7);
            end
        end
        uistack(hDot, 'top')

        title(axM, ['Line integral so far: $\int_{C_s}\vec{F}\cdot d\vec{r}=', ...
            sprintf('%.4f', vCum(end)), '$'], 'FontSize', 15)

        %% Update plots: right panel
        % One box per chord over its arc length; no outlines for n -> infinity
        edgeColor = 'k';
        if isInf
            edgeColor = 'none';
        end
        Xb = [sEdge(1:n); sEdge(2:n+1); sEdge(2:n+1); sEdge(1:n)];
        Yb = [zeros(1,n); zeros(1,n); height; height];
        for g = 1:4
            set(hBox(g), 'XData', pick(Xb, mk{g}), 'YData', pick(Yb, mk{g}), 'EdgeColor', edgeColor)
        end

        if isInf
            set(hCum, 'XData', sCum, 'YData', vCum, 'Marker', 'none')
        else
            set(hCum, 'XData', sCum, 'YData', vCum, 'Marker', 'o')
        end
        set(hCumDot, 'XData', s, 'YData', vCum(end))

        %% Discrete labels for finite n, continuous ones for n -> infinity
        if isequal(lastInf, isInf)
            drawnow limitrate
            return
        end
        lastInf = isInf;
        if isInf
            leg.String = {'Box: height $\vec{F}\cdot\vec{T}$, area $\vec{F}\cdot d\vec{r}$', ...
                          'Running total of the areas', ...
                          doubleStr};
            ylabel(axR, '$\vec{F}\cdot\vec{T}$')
        else
            leg.String = {'Box: area $\vec{F}(\vec{r}_k^*)\cdot\Delta\vec{r}_k$', ...
                          'Running total of the areas', ...
                          doubleStr};
            ylabel(axR, '$\vec{F}(\vec{r}_k^*)\cdot\Delta\vec{r}_k\,/\,\Delta s_k$')
        end

        drawnow limitrate
    end
end