function S16_9_Divergence_Volume_Render()
%% Smooth volume rendering of div F inside the unit ball.
%  For the vector field F set in the user parameters, the value of
%  div F (scaled to [-1, 1]) sets the color (blue sink to red source), and
%  the opacity grows with |div F| and fades toward the sphere, so the
%  regions where the field spreads out or piles up glow like clouds.
%
%  Every pixel is a ray through the volume that blends color and opacity
%  front to back, shown as an image.
%    Drag on the picture - rotate (draws a quick low-resolution preview)
%    Azimuth / Elevation - set the viewing direction exactly
%    Opacity slider      - overall opacity scale
%
%% Author Info
%
% Ported/cleaned up by Claude from an original visualization written by
% Dr Matthew Harris, assistant professor at Clarkson University,
% for MA 231: Calculus 3.
%
close all

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
F1 = @(x,y,z) x.^2 - y;        % vector field F = <F1, F2, F3>
F2 = @(x,y,z) y.^2 - z;
F3 = @(x,y,z) z.^2 - x;
FTex = '\langle x^2 - y,\ y^2 - z,\ z^2 - x \rangle';   % LaTeX of F (title)

N         = 60;                % grid points per side of the volume
gammaA    = 0.8;               % opacity = |div F|^gammaA
opacity0  = 0.35;              % overall opacity scale
bgColor   = [0.8 0.8 0.8];     % background
dragFps   = 30;                % most pictures per second while dragging

az0 = pi/4; el0 = pi/9;        % starting view (radians)
nPix     = 260;                % picture resolution (pixels per side)
nPixDrag = 110;                % resolution while dragging
dragRate = deg2rad(0.4);       % radians of rotation per pixel dragged

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Divergence inside the ball', 1);
ax  = app.ax(1);
app.fig.Color = bgColor;

%% Optional math functions for plot computations
divF = @(x,y,z) div_f(F1, F2, F3, x, y, z);

%% Precompute math for updates
% div F on the unit ball, scaled to [-1, 1]; color limits centered at 0
vol = Volume_Render_Field(divF, 'N', N, 'Gamma', gammaA);
vol.CLim = max(abs(vol.CLim)) * [-1 1];
cmap = Pretty_Colormap('balance');       % blue (sink) to red (source)
tLast = tic;                             % time of the last picture, to throttle dragging

%% Make the initial plots
hImg = image(ax, [-1.1 1.1], [-1.1 1.1], repmat(reshape(bgColor, 1, 1, 3), 2, 2));
set(ax, 'YDir', 'normal')
axis(ax, 'image', 'off')
disableDefaultInteractivity(ax)
colormap(ax, cmap);  clim(ax, vol.CLim)
cb = colorbar(ax);
cb.Label.Interpreter = 'latex';         % before String
cb.Label.String = '$\nabla\cdot\mathbf{F}$ (scaled)';

%% Plot elements are done - Make pretty
title(ax, {['$\nabla\cdot\mathbf{F}$ inside the unit ball, $\mathbf{F} = ' FTex '$'], 'Drag in the image to rotate the view'})

%% Build UI
NumControls = 3;
sAz = app.addControl('slider', 'Azimuth $= $', 1, NumControls, @(~,~) render(nPix), ...
    'Default', az0, 'Min', -pi, 'Max', pi, 'Number_format', 'pi', ...
    'colOrRow', 'row');
sEl = app.addControl('slider', 'Elevation $= $', 2, NumControls, @(~,~) render(nPix), ...
    'Default', el0, 'Min', -pi/2, 'Max', pi/2, 'Number_format', 'pi', ...
    'colOrRow', 'row');
sOp = app.addControl('slider', 'Opacity: ', 3, NumControls, @(~,~) render(nPix), ...
    'Default', opacity0, 'Min', 0.05, 'Max', 1, 'colOrRow', 'row');

% Drag to rotate
dragging = false;  lastPt = [0 0];
hImg.ButtonDownFcn            = @startDrag;
app.fig.WindowButtonMotionFcn = @dragMove;
app.fig.WindowButtonUpFcn     = @stopDrag;

render(nPix)

%% Functions for UI elements
    function startDrag(~, ~)
        dragging = true;
        lastPt = app.fig.CurrentPoint;
    end

    function dragMove(~, ~)
        if ~dragging
            return
        end
        pt = app.fig.CurrentPoint;
        d  = pt - lastPt;
        lastPt = pt;
        azNew = mod(sAz.Value - dragRate*d(1) + pi, 2*pi) - pi;    % wrap to [-pi, pi)
        elNew = min(max(sEl.Value - dragRate*d(2), -pi/2), pi/2);
        sAz.Value = azNew;
        sEl.Value = elNew;
        if toc(tLast) < 1/dragFps, return, end   % throttle: skip pictures that come too fast
        render(nPixDrag)
    end

    function stopDrag(~, ~)
        if dragging
            dragging = false;
            render(nPix)              % full resolution on release
        end
    end

%% Main Draw update function.
% Cast one ray per pixel and blend color and opacity front to back
    function render(np)
        img = Volume_Render(vol, sAz.Value, sEl.Value, np, [], ...
            'Opacity', sOp.Value, 'Colormap', cmap, 'Background', bgColor);
        set(hImg, 'CData', img)
        drawnow limitrate
        tLast = tic;
    end

end
