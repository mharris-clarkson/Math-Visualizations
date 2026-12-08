function S16_5_Curl()
%% Visualizes the curl of a vector field as local rotation.
%
%  The background is the curl dQ/dx - dP/dy of F = (P, Q), shown with the
%  cmocean balance map (white = zero curl). Each paddle wheel spins at half
%  the curl at its center (counterclockwise for positive curl, clockwise for
%  negative), so it stops where the curl is zero. The arrows in the ring
%  around each wheel are the field itself, which shows WHY it turns: the
%  field pushes harder on one side of the wheel than on the other.
%  The wheels can be dragged. The buttons at the bottom switch the field.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
% Each field is F = (P, Q); its curl dQ/dx - dP/dy is computed numerically
% (curl2_f), so only P and Q need to be edited.
fieldNames = {'Shear', 'Rotation', 'Curl-free'};
fieldsP    = {@(x,y) 0*x,      @(x,y) -y,      @(x,y) x};
fieldsQ    = {@(x,y) x.^2,     @(x,y)  x,      @(x,y) y};

lims = [-2 2];                       % window for both x and y
pts  = [-1 0; 0 0; 1 0];             % starting wheel centers
spin = 0.10;                         % radians per frame at curl = 2 (spin is curl/2)
framePause = 0.03;                   % seconds between frames (timer period)
wheelFrac  = 0.045;                  % wheel arm length as a fraction of the smaller panel side
nRing      = 8;                      % arrows in the ring around each wheel
ringFrac   = 1.9;                    % ring radius in wheel arm lengths
nCols      = 17;                     % background field arrows across the plot
arrowFrac  = 0.9;                    % longest background arrow as a fraction of the grid spacing
grabPixels = 30;                     % how close a click must be to grab a wheel

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Curl and Local Rotation', 1);
ax  = app.ax(1);

%% Make the initial plots
nW = size(pts, 1);                   % number of wheels
ang = zeros(nW, 1);                  % current angle of each wheel

% Curl heat map
xvec = linspace(lims(1), lims(2), 300);
yvec = linspace(lims(1), lims(2), 300);
[Xg, Yg] = meshgrid(xvec, yvec);
% One color range for all fields: 1.125 times the largest curl of any field
climAll = 0;
for j = 1:numel(fieldsP)
    climAll = max(climAll, max(abs(reshape(curl2_f(fieldsP{j}, fieldsQ{j}, Xg, Yg), [], 1))));
end
climAll = 1.125*max(climAll, 1);
hImg = imagesc(ax, xvec, yvec, zeros(300));
set(ax, 'YDir', 'normal');
colormap(ax, Pretty_Colormap('balance'));
cb = colorbar(ax, 'Location', 'eastoutside');
cb.Label.String = '$\mathrm{curl}\,\vec{F}$';
cb.Label.Interpreter = 'latex';
cb.Label.FontSize = 18;

hField = gobjects(0);                % background field, made once by buildField
kF = 1;                              % pixels per unit of F, set by buildField

% Wheels, their hubs, the rings of field arrows and the curl readouts
hArm  = gobjects(nW, 2);
hHub  = gobjects(nW, 1);
hRing = gobjects(nW, 1);
hTxt  = gobjects(nW, 1);
for i = 1:nW
    hRing(i) = quiver(ax, NaN(nRing,1), NaN(nRing,1), NaN(nRing,1), NaN(nRing,1), 0, ...
        'Color', 'k', 'LineWidth', 1.6, 'MaxHeadSize', 0.6, 'AutoScale', 'off');
    hArm(i,1) = plot(ax, [NaN NaN], [NaN NaN], 'k-', 'LineWidth', 3);
    hArm(i,2) = plot(ax, [NaN NaN], [NaN NaN], 'k-', 'LineWidth', 3);
    hHub(i)   = plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
    hTxt(i)   = text(ax, 0, 0, '', 'FontSize', 16, ...
        'HorizontalAlignment', 'center', 'BackgroundColor', 'w', 'EdgeColor', 'none', 'Margin', 1);
end
lastTxt = repmat({''}, nW, 1);       % last label text of each wheel

% The pixel scale is measured again only after a resize or field change,
% and a wheel's hub, ring and label only move when it is dragged
pxX = 1; pxY = 1; pxL = 1;           % pixels per data unit in x, y and wheel arm length
layoutDirty = true;
drawnPts = NaN(nW, 2);               % wheel centers at the last full redraw
dwPhi = (0:nRing-1)'*2*pi/nRing;     % ring arrow angles

%% Plot elements are done - Make pretty
Pretty_Plot(ax);
grid(ax, 'off')
xlim(ax, lims); ylim(ax, lims)
title(ax, 'Curl of $\vec{F}$ and local rotation (drag the wheels)', 'FontSize', 15)

%% Build UI
NumControls = numel(fieldNames);
btns = cell(1, NumControls);
for j = 1:NumControls
    btns{j} = app.addControl('button', fieldNames{j}, j, NumControls, @(~,~) setField(j), 'ColorChange', true, 'colOrRow', 'row');
end

ax.Position = [0.07, 0.22, 0.78, 0.68];

%% Dragging state
dragging = false;
dragIdx  = 0;
set(app.fig, 'WindowButtonDownFcn',   @mouseDown);
set(app.fig, 'WindowButtonUpFcn',     @mouseUp);
set(app.fig, 'WindowButtonMotionFcn', @mouseMove);
app.fig.SizeChangedFcn = @(~,~) buildField();

%% Pick the first field and draw everything
fP = []; fQ = []; fCurl = [];
drawnow
setField(1);

%% Animation: a timer turns the wheels until the window is closed
tmr = timer('ExecutionMode', 'fixedRate', 'Period', framePause, ...
    'BusyMode', 'drop', 'TimerFcn', @(~,~) tick());
app.fig.DeleteFcn = @(~,~) stopTimer();
start(tmr)

%% Functions for UI elements
% Switch to field number idx
    function setField(idx)
        fP = fieldsP{idx};
        fQ = fieldsQ{idx};
        fCurl = @(x,y) curl2_f(fP, fQ, x, y);
        curlGrid = fCurl(Xg, Yg);
        set(hImg, 'CData', curlGrid);
        clim(ax, climAll*[-1 1]);
        % Only the active button is highlighted
        for b = 1:numel(btns)
            btns{b}.Value = (b == idx);
            btns{b}.UserData.setColor(b == idx);
        end
        buildField();
        drawWheels();
    end

% One frame of the animation (called by the timer)
    function tick()
        if ~ishghandle(ax), return, end
        drawWheels();
        drawnow limitrate
    end

    function stopTimer()
        if isvalid(tmr)
            stop(tmr)
            delete(tmr)
        end
    end

% Background field on a grid that is even on screen, scaled in pixels so
% each arrow points the way F does on screen. Made once, then updated in place.
    function buildField()
        layoutDirty = true;
        if isempty(fP)
            return
        end
        isNew = ~(isscalar(hField) && isgraphics(hField));
        [hField, kNew] = Field_Arrows_On_Screen(ax, fP, fQ, lims, lims, nCols, ...
            'Handle', hField, 'ArrowFrac', arrowFrac, 'Color', [0.3 0.3 0.3], ...
            'LineWidth', 1.1, 'Bottom', false);
        if isnan(kNew)
            return
        end
        kF = kNew;                       % pixels per unit of F
        if isNew
            % Heat map at the bottom, then the field, then the wheels
            uistack(hField, 'bottom')
            uistack(hImg, 'bottom')
            uistack(hRing, 'top')
            uistack(hArm(:), 'top')
            uistack(hHub, 'top')
            uistack(hTxt, 'top')
        end
    end

% Turn the wheels a little and place them (sized in pixels so they stay round)
    function drawWheels()
        if isempty(fCurl) || ~ishghandle(ax)
            return
        end
        if layoutDirty
            dwPos = getpixelposition(ax);
            pxX = dwPos(3)/diff(xlim(ax));
            pxY = dwPos(4)/diff(ylim(ax));
            pxL = wheelFrac*min(dwPos(3), dwPos(4)); % wheel arm length in pixels
        end
        dwX = pxX; dwY = pxY; dwL = pxL;
        for i = 1:nW
            cx = pts(i,1);
            cy = pts(i,2);
            curlHere = fCurl(cx, cy);
            ang(i) = mod(ang(i) + spin*curlHere/2, 2*pi); % spins at half the curl
            wc = cos(ang(i));
            ws = sin(ang(i));

            % The two arms of the wheel
            set(hArm(i,1), 'XData', cx + dwL*wc*[-1 1]/dwX, 'YData', cy + dwL*ws*[-1 1]/dwY);
            set(hArm(i,2), 'XData', cx - dwL*ws*[-1 1]/dwX, 'YData', cy + dwL*wc*[-1 1]/dwY);

            % The rest only changes when the wheel moved
            if ~layoutDirty && isequal(pts(i,:), drawnPts(i,:))
                continue
            end
            set(hHub(i),   'XData', cx, 'YData', cy);

            % Ring of field arrows around the wheel
            rx = cx + ringFrac*dwL*cos(dwPhi)/dwX;
            ry = cy + ringFrac*dwL*sin(dwPhi)/dwY;
            ru = fP(rx, ry);
            rv = fQ(rx, ry);
            set(hRing(i), 'XData', rx, 'YData', ry, 'UData', kF*ru/dwX, 'VData', kF*rv/dwY);

            str = ['$\mathrm{curl}=', sprintf('%.2f', curlHere), '$'];
            if ~strcmp(str, lastTxt{i})
                set(hTxt(i), 'String', str);
                lastTxt{i} = str;
            end
            set(hTxt(i), 'Position', [cx, cy + (ringFrac+1.2)*dwL/dwY + 0.02, 0]);
        end
        drawnPts = pts;
        layoutDirty = ~(pxX > 0 && pxY > 0);
    end

% Click detection in pixels
    function mouseDown(~, ~)
        cp = ax.CurrentPoint(1, 1:2);
        if cp(1) < lims(1) || cp(1) > lims(2) || cp(2) < lims(1) || cp(2) > lims(2)
            return
        end
        mdPos = getpixelposition(ax);
        mdX = mdPos(3)/diff(xlim(ax));
        mdY = mdPos(4)/diff(ylim(ax));
        dpx = hypot((pts(:,1) - cp(1))*mdX, (pts(:,2) - cp(2))*mdY);
        [minD, k] = min(dpx);
        if minD < grabPixels
            dragging = true;
            dragIdx = k;
        end
    end

    function mouseUp(~, ~)
        dragging = false;
        dragIdx = 0;
    end

    function mouseMove(~, ~)
        if dragging
            cp = ax.CurrentPoint(1, 1:2);
            pts(dragIdx, :) = min(max(cp, lims(1)), lims(2));
        end
    end
end