function [h, k, ppu] = Field_Arrows_On_Screen(ax, P, Q, xlims, ylims, nCols, options)
%% Background arrows of a 2D field, even and correctly scaled on screen
% Draws (or updates) one quiver of F = <P, Q> on a grid that is even on
% screen, with arrows scaled in pixels so they point the way F does on
% screen and never touch (see Field_Arrow_Grid for the math). The grid
% depends on the pixel size of the axes, so call it again from the
% figure's SizeChangedFcn, passing the handle back in to update the same
% quiver in place instead of making a new one:
%
%   hField = Field_Arrows_On_Screen(ax, P, Q, [-1.3 1.3], [-1 1], 9);
%   app.fig.SizeChangedFcn = @(~,~) Field_Arrows_On_Screen(ax, P, Q, ...
%       [-1.3 1.3], [-1 1], 9, 'Handle', hField);
%
% Call drawnow before the first call so the axes have their final size.
% If the axes have no size yet, nothing is drawn and k is NaN.
%
%% Syntax
%
% [h, k, ppu] = Field_Arrows_On_Screen(ax, P, Q, xlims, ylims, nCols)
% [...] = Field_Arrows_On_Screen(..., 'Handle', h, 'ArrowFrac', 0.9, ...
%            'Mask', @(x,y) x.^2 + y.^2 <= 1.7, 'Color', [0.3 0.3 0.3], ...
%            'LineWidth', 1.3, 'MaxHeadSize', 0.6, 'Bottom', true)
%
% Inputs:
%
% ax            - 2D axes (its x and y limits should already be set).
% P, Q          - function handles P(x,y), Q(x,y) (elementwise).
% xlims         - [xmin xmax] of the first and last column of arrows.
% ylims         - [ymin ymax] the rows of arrows must lie in.
% nCols         - number of columns of arrows.
% 'Handle'      - an existing quiver to update in place (from an earlier call).
%                 If it is not a valid quiver a new one is made.
% 'ArrowFrac'   - longest arrow / grid spacing on screen (default 0.9).
% 'Mask'        - mask(x,y) -> logical, keep only those grid points.
% 'Color', 'LineWidth', 'MaxHeadSize' - quiver style (defaults 'k', 1.3, 0.6).
% 'Bottom'      - move the arrows below the other plots (default true).
%
% Outputs:
%
% h             - the quiver handle (clicks pass through it).
% k             - pixels per unit of F, to draw other arrows to the same
%                 scale: quiver(..., k*u/ppu(1), k*v/ppu(2), 0, ...).
% ppu           - [ppuX ppuY] pixels per data unit in x and y.
%
%% Author Info
%
% Written by Claude for Dr Matthew Harris, assistant professor at
% Clarkson University, for MA 231: Calculus 3, following the style of his
% Math-Visualizations scripts.

arguments
    ax
    P                    function_handle
    Q                    function_handle
    xlims                (1,2) double
    ylims                (1,2) double
    nCols                (1,1) double
    options.Handle       = gobjects(0)
    options.ArrowFrac    (1,1) double = 0.9
    options.Mask         = []
    options.Color        = 'k'
    options.LineWidth    (1,1) double = 1.3
    options.MaxHeadSize  (1,1) double = 0.6
    options.Bottom       (1,1) logical = true
end

h = options.Handle;
k = NaN;
pos = getpixelposition(ax);
ppu = [pos(3)/diff(xlim(ax)), pos(4)/diff(ylim(ax))];   % pixels per data unit
if ~(ppu(1) > 0 && ppu(2) > 0)
    return
end

[X, Y, U, V, k] = Field_Arrow_Grid(P, Q, xlims, ylims, nCols, ppu(1), ppu(2), ...
    'ArrowFrac', options.ArrowFrac, 'Mask', options.Mask);

if ~isempty(h) && isscalar(h) && isgraphics(h, 'quiver')
    set(h, 'XData', X, 'YData', Y, 'UData', U, 'VData', V)
else
    h = quiver(ax, X, Y, U, V, 0, 'Color', options.Color, ...
        'LineWidth', options.LineWidth, 'MaxHeadSize', options.MaxHeadSize, ...
        'AutoScale', 'off', 'HitTest', 'off', 'PickableParts', 'none');
end
if options.Bottom
    uistack(h, 'bottom')
end
end
