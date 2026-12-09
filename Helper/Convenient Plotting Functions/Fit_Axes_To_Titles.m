function Fit_Axes_To_Titles(app)
%% Keep every plot's title and axis labels inside its own part of the window
% uiFigure places the plots by their inner Position, so a title with two
% or three lines (or long tick labels) can run off the top of the window
% or into the plot above it. This gives each plot its own slot (the
% window left free by the controls, split half-way between neighbouring
% plots) and lets MATLAB shrink the plot inside that slot until its title
% and labels fit, as subplot does. MATLAB keeps doing this when a title
% changes later, so call it once, after the last control is added.
%
%% Syntax
%
% Fit_Axes_To_Titles(app)
%
% Inputs:
%
% app  - a uiFigure, after all of its controls have been added.
%
% A title line that is wider than its slot still sticks out sideways:
% MATLAB does not wrap titles, so shorten or split that line instead.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

fig = app.fig;
ax  = findobj(fig, 'Type', 'axes', '-not', 'Tag', 'uiFigureControl');
if isempty(ax), return, end

%% Free part of the window: left of the column of controls, above the row
region = [0 0 1 1];                    % [left bottom right top]
% Controls are uicontrols (sliders) plus the axes that draw LaTeX buttons
% and slider labels (Tag 'uiFigureControl'); the real uicontrol behind a
% LaTeX button has size zero, so the axes must be counted too.
ctrl = [findobj(fig, 'Type', 'uicontrol'); ...
        findobj(fig, 'Type', 'axes', 'Tag', 'uiFigureControl')];
% When the figure only has a row (or only a column) of controls, trust that
% instead of guessing from where each control sits
ud = fig.UserData;
hasRow = isstruct(ud) && isfield(ud, 'SubplotsMovedRow') && ud.SubplotsMovedRow;
hasCol = isstruct(ud) && isfield(ud, 'SubplotsMovedCol') && ud.SubplotsMovedCol;
for c = ctrl'
    oldUnits = c.Units;  c.Units = 'normalized';  p = c.Position;  c.Units = oldUnits;
    if p(3) <= 0 || p(4) <= 0, continue, end     % hidden control
    if hasRow && ~hasCol
        isCol = false;
    elseif hasCol && ~hasRow
        isCol = true;
    else
        isCol = p(1) > 0.5;
    end
    if isCol                           % column on the right
        region(3) = min(region(3), p(1) - 0.01);
    elseif p(2) < 0.3                  % row along the bottom
        region(2) = max(region(2), p(2) + p(4) + 0.01);
    end
end

%% One slot per plot, split half-way between neighbours
set(ax, 'Units', 'normalized');
P = reshape([ax.Position], 4, []).';  % [x y w h] of every plot, one row each
L = P(:,1);  B = P(:,2);  R = L + P(:,3);  T = B + P(:,4);
n = numel(ax);
slot = repmat(region, n, 1);
for i = 1:n
    for j = [1:i-1, i+1:n]
        sideBySide = min(T(i), T(j)) > max(B(i), B(j));   % share some height
        stacked    = min(R(i), R(j)) > max(L(i), L(j));   % share some width
        if sideBySide && R(j) <= L(i), slot(i,1) = max(slot(i,1), (R(j) + L(i))/2); end
        if sideBySide && L(j) >= R(i), slot(i,3) = min(slot(i,3), (L(j) + R(i))/2); end
        if stacked    && T(j) <= B(i), slot(i,2) = max(slot(i,2), (T(j) + B(i))/2); end
        if stacked    && B(j) >= T(i), slot(i,4) = min(slot(i,4), (B(j) + T(i))/2); end
    end
end

for i = 1:n
    s = slot(i,:);
    set(ax(i), 'OuterPosition', [s(1), s(2), s(3) - s(1), s(4) - s(2)], ...
        'PositionConstraint', 'outerposition');
end
end
