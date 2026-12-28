function V = View_Buttons(app, ax, view3D)
%% Four buttons that turn a 3D axes to a standard view
% Adds "3D View", "xy-plane", "yz-plane" and "xz-plane" in a row at the
% bottom of the window. The button of the present view is coloured. A click
% turns the camera there with Animate_View; a click during a turn takes over.
% Turning the view by hand leaves no button coloured.
%
%% Syntax
%
% V = View_Buttons(app, ax, [45 30])
% V.reset([45 30])      % new default view, set at once with "3D View" coloured
%
% Inputs:
%
% app          - uiFigure that gets the buttons.
% ax           - axes to turn.
% view3D       - [azimuth, elevation] of the 3D view.
%
% Outputs:
%
% V            - struct with reset and buttons (the four button handles).
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

names   = {'3D View', '$xy$-plane', '$yz$-plane', '$xz$-plane'};
views   = [view3D; 0 90; 90 0; 0 0];
buttons = gobjects(1, 4);
minY = 0.01;
if isappdata(app.fig, 'ViewButtonsMinY'), minY = getappdata(app.fig, 'ViewButtonsMinY'); end
for i = 1:4
    buttons(i) = app.addControl('button', names{i}, i, 4, @(~,~) turnTo(i), ...
        'colOrRow', 'row', 'ColorChange', true, 'minX', 0.05, 'maxX', 0.80, 'minY', minY);
end
% Keep the plot and its axis names above the buttons
bottom = minY + 0.20;
if ax.Position(2) < bottom
    ax.Position([2 4]) = [bottom, ax.Position(2) + ax.Position(4) - bottom];
end

expected = view3D;          % the view this function set last
turn     = 0;               % counts the turns: an older one stops
addlistener(ax, 'View', 'PostSet', @(~,~) viewChanged());
V = struct('reset', @reset, 'buttons', buttons);
reset(view3D)

    function reset(v)
        turn = turn + 1;
        views(1,:) = v;
        colour(1)
        setView(v)
    end

    function turnTo(i)
        turn = turn + 1;
        mine = turn;
        colour(i)
        from = ax.View;
        to   = views(i,:);
        to(1) = from(1) + mod(to(1) - from(1) + 180, 360) - 180;   % the short way round
        nFrames = 40;
        for k = 1:nFrames
            if mine ~= turn || ~isvalid(ax), return, end
            expected = from + k/nFrames*(to - from);
            Animate_View(ax, expected(1), expected(2), 'Frames', 1, 'Duration', 1/nFrames)
        end
        if mine == turn && isvalid(ax), setView(views(i,:)), end
    end

    function setView(v)
        expected = v;
        view(ax, v(1), v(2))
    end

    % Colour button i only (0 = none)
    function colour(i)
        for j = 1:4
            buttons(j).Value = j == i;
            buttons(j).UserData.setColor(j == i)
        end
    end

    % A view set by someone else (turned by hand) is no longer a button's view
    function viewChanged()
        d = ax.View - expected;
        d(1) = mod(d(1) + 180, 360) - 180;
        if any(abs(d) > 1e-4)
            turn = turn + 1;
            colour(0)
        end
    end
end
