function S16_3_FTC_spline_interactive()
%% Fundamental Theorem of Calculus for line integrals, with a path you can reshape.
%
%  Potential:  f(x,y) = x^2/2 + y^2/3 (any elementwise f works)
%  Field:      F = grad f (computed numerically with Grad_f)
%
%  Two paths go from A to B. Path 1 is the straight segment and Path 2 is a
%  spline through control points that you can drag.
%
%    Left   : the field F = grad f and both paths in the xy-plane. Drag the
%             diamonds to reshape Path 2.
%    Middle : the potential surface with both paths lifted onto it. The black
%             curves are level sets of f.
%    Right  : F . dr/dsigma versus the normalized arc length sigma = s/L
%             (sigma runs from 0 at A to 1 at B on every path, and
%             F . dr/dsigma = L F . T). The area under each curve is the line
%             integral of F along that path. By the Fundamental Theorem both
%             areas equal f(B) - f(A), no matter which path is chosen. The
%             exact values in the legend are computed symbolically when the
%             Symbolic Math Toolbox is available.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% Potential f; the field F = grad f = [Fx, Fy] is computed from it
% (Diffx_f / Diffy_f, the same differences Grad_f uses).
f  = @(x,y) x.^2/2 + y.^2/3;
Fx = @(x,y) Diffx_f(f, x, y);
Fy = @(x,y) Diffy_f(f, x, y);

% End points of the paths
A = [-1, 0];
B = [ 1, 1];

% Control points of the spline for Path 2 (drag these in the plot)
cpts = [-0.5, 0.30;
         0.0, 1.40;
         0.5, 0.60];

NFINE = 1000; % points used along each path

% Colors
C1 = [0.10 0.25 0.80]; % Path 1
C2 = [0.80 0.10 0.10]; % Path 2
CG = [0.00 0.60 0.20]; % Fundamental Theorem highlight

% Plot window around the paths (the control points can be dragged anywhere in it)
winPad    = 0.35;   % padding as a fraction of the larger extent of A, B and the control points
arrowInset = 0.08;  % field arrows start this fraction of the window in
surfInset  = 0.30;  % the surface is drawn on the window shrunk by this fraction of the padding

% Light, neutral colormap for the potential surface
surfMap = [linspace(0.96, 0.50, 256)', linspace(0.97, 0.55, 256)', linspace(0.99, 0.66, 256)'];
nLevels = 12; % number of black level curves of f on the surface

% Field arrows (gray so the paths stand out)
nCols     = 9;    % field arrows across the plot
arrowFrac = 0.9;  % longest arrow / grid spacing on screen
fieldGray = [0.55 0.55 0.55];

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plots and all UI elements
app = uiFigure('Fundamental Theorem of Calculus for Line Integrals', 3);
axF = app.ax(1); % field and paths in the xy-plane
axS = app.ax(2); % potential surface
axB = app.ax(3); % areas under F . dr/dsigma

%% Optional math functions for plot computations
% Cubic spline through the points pts (one point per row), chord-length
% parameterization, N samples (columns of the result are x and y)
    function [px, py] = splinePath(pts, N)
        d  = max(hypot(diff(pts(:,1)), diff(pts(:,2))), 1e-6);   % avoid repeated knots
        tp = [0; cumsum(d)];
        tq = linspace(0, tp(end), N);
        px = spline(tp, pts(:,1), tq);
        py = spline(tp, pts(:,2), tq);
    end

% Pieces of the line integral along a path given by points (px,py):
%   sEdge - normalized arc length sigma = s/L at each point (0 at A, 1 at B)
%   sMid  - normalized arc length at the middle of each piece
%   ft    - F . dr/dsigma on each piece, which equals L (F . T)
%   I     - the line integral of F along the path = sum of ft*dsigma
% The area of a piece under ft is ft*dsigma = F . dr, so the total area is I.
    function [sEdge, sMid, ft, I] = pathTerms(px, py)
        dx = diff(px);
        dy = diff(py);
        ds = hypot(dx, dy);
        keep = ds > 1e-9; % drop zero-length pieces
        dx = dx(keep);
        dy = dy(keep);
        ds = ds(keep);
        mx = 0.5*(px(1:end-1) + px(2:end));
        my = 0.5*(py(1:end-1) + py(2:end));
        mx = mx(keep);
        my = my(keep);
        dsigma = ds/sum(ds);
        [fxm, fym] = Grad_f(f, mx, my);
        dw = fxm.*dx + fym.*dy;
        ft = dw./dsigma;
        sEdge = [0; cumsum(dsigma)];
        sMid  = 0.5*(sEdge(1:end-1) + sEdge(2:end));
        I = sum(dw);
    end

% LaTeX fraction for a number (without the Symbolic Math Toolbox)
    function str = ratLatex(v)
        [num, den] = rat(v);
        if den == 1
            str = sprintf('%d', num);
        else
            str = ['\frac{', sprintf('%d', num), '}{', sprintf('%d', den), '}'];
        end
    end

%% ============== Make the initial plots =================================
% Values for the Fundamental Theorem
fA = f(A(1), A(2));
fB = f(B(1), B(2));
FTC_val = fB - fA;

% Exact values as LaTeX strings: symbolic if available, else nearest fractions
useSym = license('test', 'Symbolic_Toolbox') && ~isempty(ver('symbolic'));
fLatex = '';
if useSym
    % F = grad f by construction, so the exact gradient comes from f itself
    symX = sym('x', 'real');
    symY = sym('y', 'real');
    symT = sym('t', 'real');
    symF = gradient(f(symX,symY), [symX, symY]);
    fLatex = latex(f(symX,symY));
    symA = sym(A);
    symB = sym(B);
    symfA = f(symA(1), symA(2));
    symfB = f(symB(1), symB(2));
    symFTC = symfB - symfA;
    % Path 1: integrate F . dr directly along the straight segment
    symx1 = symA(1) + symT*(symB(1) - symA(1));
    symy1 = symA(2) + symT*(symB(2) - symA(2));
    symI1 = int(subs(symF(1), [symX symY], [symx1 symy1])*diff(symx1,symT) + ...
                subs(symF(2), [symX symY], [symx1 symy1])*diff(symy1,symT), symT, 0, 1);
    % Path 2: any path from A to B gives f(B) - f(A) since F = grad f
    fAstr  = latex(symfA);
    fBstr  = latex(symfB);
    FTCstr = latex(symFTC);
    I1str  = latex(simplify(symI1));
    I2str  = FTCstr;
else
    % no symbolic toolbox: show the function text itself, e.g. x.^2/2 + y.^2/3
    fLatex = strrep(regexprep(func2str(f), '^@\([^)]*\)', ''), '.', '');
    fAstr  = ratLatex(fA);
    fBstr  = ratLatex(fB);
    FTCstr = ratLatex(FTC_val);
    I1str  = FTCstr;
    I2str  = FTCstr;
end

% Path 1: the straight segment from A to B (never changes)
t1  = linspace(0, 1, NFINE)';
p1x = A(1) + t1*(B(1) - A(1));
p1y = A(2) + t1*(B(2) - A(2));
[sE1, sM1, ft1] = pathTerms(p1x, p1y);

%% ---- Left panel: field and paths ----
hField = gobjects(0); % drawn by buildField (Field_Arrows_On_Screen)
plot(axF, A(1), A(2), 'ks', 'MarkerFaceColor', 'k', 'MarkerSize', 9);
plot(axF, B(1), B(2), 'k^', 'MarkerFaceColor', 'k', 'MarkerSize', 9);
text(axF, A(1)-0.18, A(2)-0.13, '$A$', 'FontSize', 20);
text(axF, B(1)+0.07, B(2)-0.13, '$B$', 'FontSize', 20);

h2p1  = plot(axF, p1x, p1y, '-', 'Color', C1, 'LineWidth', 3);
h2p2  = plot(axF, NaN, NaN, '-', 'Color', C2, 'LineWidth', 3);
hDiam = plot(axF, NaN, NaN, 'd', 'Color', C2, 'MarkerFaceColor', C2, 'MarkerSize', 11);
hFieldLeg = plot(axF, NaN, NaN, '-', 'Color', fieldGray, 'LineWidth', 1.3); % legend entry

%% ---- Middle panel: potential surface, level curves and lifted paths ----
ptsAll = [A; cpts; B];
span0  = max(max(ptsAll) - min(ptsAll));
pad    = winPad*span0;
xWin   = [min(ptsAll(:,1)) max(ptsAll(:,1))] + pad*[-1 1];
yWin   = [min(ptsAll(:,2)) max(ptsAll(:,2))] + pad*[-1 1];
xSurf  = xWin + surfInset*pad*[1 -1];
ySurf  = yWin + surfInset*pad*[1 -1];
[xg, yg] = meshgrid(linspace(xSurf(1), xSurf(2), 80), linspace(ySurf(1), ySurf(2), 80));
Zg = f(xg, yg);
surf(axS, xg, yg, Zg, 'EdgeColor', 'none', 'FaceColor', 'interp', ...
    'FaceLighting', 'gouraud', 'AmbientStrength', 0.6, ...
    'DiffuseStrength', 0.7, 'SpecularStrength', 0.05);
colormap(axS, surfMap);
light(axS, 'Position', [-1 -3 4], 'Style', 'infinite');

% Level curves of f, slightly above the surface
liftEps = 0.01*max(Zg(:));
levels  = linspace(0, max(Zg(:)), nLevels + 2);
levels  = levels(2:end-1);
% (the contour of f + liftEps at level c + liftEps is the level curve of f at c)
[~, hLev] = contour3(axS, xg, yg, Zg + liftEps, levels + liftEps);
set(hLev, 'LineColor', [0.25 0.25 0.25], 'LineWidth', 0.8);

% Points A and B on the surface
plot3(axS, A(1), A(2), fA + liftEps, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 8);
plot3(axS, B(1), B(2), fB + liftEps, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 8);
text(axS, A(1)-0.18, A(2), fA+0.08, '$A$', 'FontSize', 20);
text(axS, B(1)+0.06, B(2), fB+0.08, '$B$', 'FontSize', 20);

h3p1 = plot3(axS, NaN, NaN, NaN, '-', 'Color', C1, 'LineWidth', 3);
h3p2 = plot3(axS, NaN, NaN, NaN, '-', 'Color', C2, 'LineWidth', 3);

%% ---- Right panel: F . dr/dsigma versus normalized arc length with the areas shaded ----
yline(axB, 0, 'k-', 'LineWidth', 1.2);
hArea1 = patch(axB, NaN, NaN, C1, 'FaceAlpha', 0.30, 'EdgeColor', 'none');
hArea2 = patch(axB, NaN, NaN, C2, 'FaceAlpha', 0.30, 'EdgeColor', 'none');
hW1 = plot(axB, sM1, ft1, '-', 'Color', C1, 'LineWidth', 2.5);
hW2 = plot(axB, NaN, NaN, '-', 'Color', C2, 'LineWidth', 2.5);

%% Plot elements are done - Make pretty
Pretty_Plot(axF);
Pretty_Plot(axS);
Pretty_Plot(axB);

xlim(axF, xWin); ylim(axF, yWin)
xlim(axS, xWin); ylim(axS, yWin); view(axS, 0, 26)
xlabel(axF, '$x$'); ylabel(axF, '$y$')
xlabel(axS, '$x$'); ylabel(axS, '$y$')

zlabel(axS, '$f$')
xlabel(axB, 'Normalized arc length $\sigma=s/L$')
ylabel(axB, '$\mathbf{F}\cdot\frac{d\mathbf{r}}{d\sigma}$')

title(axF, {'Field $\mathbf{F}=\nabla f$ and Two Paths from $A$ to $B$', ...
    'Drag the diamonds to reshape Path $C_2$'}, 'FontSize', 16)
title(axS, {['Potential Surface $f(x,y)=', fLatex, '$'], ...
    'Paths Lifted onto the Surface, Level Curves in Black'}, 'FontSize', 16)
title(axB, {'Line Integral of $\mathbf{F}$ = Potential at $B$ $-$ Potential at $A$', ...
    'Shaded area under each curve $=\int_C \mathbf{F}\cdot d\mathbf{r}$'}, 'FontSize', 15)

% The right legend shows the exact value of each line integral
legend(axF, [hFieldLeg, h2p1, h2p2, hDiam], ...
    {'$\mathbf{F}=\nabla f$', 'Path $C_1$ (line)', 'Path $C_2$ (spline)', 'Control points'}, 'Location', 'northwest', 'FontSize', 13, 'AutoUpdate', 'off');
legend(axB, [hW1, hW2], ...
    {['Path $C_1$: $\int_{C_1}\mathbf{F}\cdot d\mathbf{r}=', I1str, '$'], ...
     ['Path $C_2$: $\int_{C_2}\mathbf{F}\cdot d\mathbf{r}=', I2str, '$']}, 'Location', 'southeast', 'FontSize', 14, 'AutoUpdate', 'off');

%% Build UI
% Three equal panels
panelW = 0.275;
panelH = 0.74;
panelB = 0.12;
panelGap = 0.047;
panelX0  = 0.045;
axF.Position = [panelX0,                         panelB, panelW, panelH];
axS.Position = [panelX0 +   (panelW + panelGap), panelB, panelW, panelH];
axB.Position = [panelX0 + 2*(panelW + panelGap), panelB, panelW, panelH];

% Fundamental Theorem box in the headroom above the right plot's curves
boxH = 0.19; % fraction of the plot height
axBox = axes(app.fig, 'Units', 'normalized', ...
    'Position', [axB.Position(1), axB.Position(2) + axB.Position(4)*(1 - boxH), axB.Position(3), axB.Position(4)*boxH], ...
    'XLim', [0 1], 'YLim', [0 1], 'Visible', 'off', 'HitTest', 'off', 'PickableParts', 'none');
patch(axBox, [0 1 1 0], [0 0 1 1], [0.88 0.97 0.88], 'EdgeColor', CG, 'LineWidth', 2);
text(axBox, 0.5, 0.5, ...
    {'$\int_C \nabla f\cdot d\mathbf{r} = f(B)-f(A)$', ...
     ['$= ', fBstr, ' - ', fAstr, ' = ', FTCstr, '$']}, 'FontSize', 16, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');

% The field depends on the panel's pixel size, so redraw it on resize
app.fig.SizeChangedFcn = @(~,~) buildField();
drawnow
buildField();

updatePlot()

% Drag the control points of Path 2 with the mouse (after all plots exist)
Drag_Control_Points(axF, hDiam, @movePoint, 'GrabRadius', 0.04, 'Margin', 0.02)

%% Functions for UI elements
% Field arrows on a grid that is even on screen (Field_Arrows_On_Screen);
% the arrow range comes from the plot window
    function buildField()
        xg2 = xWin + arrowInset*diff(xWin)*[1 -1];
        yg2 = yWin + arrowInset*diff(yWin)*[1 -1];
        hField = Field_Arrows_On_Screen(axF, Fx, Fy, xg2, yg2, nCols, ...
            'Handle', hField, 'ArrowFrac', arrowFrac, 'Color', fieldGray);
    end

    function movePoint(i, x, y)
        cpts(i,:) = [x y];
        updatePlot()
    end

%% Main Draw update function. All initial plot functions are updated below.
    function updatePlot(~, ~)
        [p2x, p2y] = splinePath([A; cpts; B], NFINE);
        p2x = p2x(:);
        p2y = p2y(:);
        [sE2, sM2, ft2] = pathTerms(p2x, p2y);

        %% Update plots
        set(h2p2,  'XData', p2x, 'YData', p2y);
        set(hDiam, 'XData', cpts(:,1), 'YData', cpts(:,2));

        set(h3p1, 'XData', p1x, 'YData', p1y, 'ZData', f(p1x,p1y) + liftEps);
        set(h3p2, 'XData', p2x, 'YData', p2y, 'ZData', f(p2x,p2y) + liftEps);

        set(hW2,    'XData', sM2, 'YData', ft2);
        set(hArea1, 'XData', [sE1(1); sM1; sE1(end)], 'YData', [0; ft1; 0]);
        set(hArea2, 'XData', [sE2(1); sM2; sE2(end)], 'YData', [0; ft2; 0]);

        % Headroom at the top for the Fundamental Theorem box
        allFT = [ft1; ft2];
        lo = min([0; allFT]);
        hi = max([0; allFT]);
        span = max(hi - lo, eps);
        xlim(axB, [0 1])
        ylim(axB, [lo - 0.08*span, hi + 0.35*span])

        drawnow limitrate
    end
end