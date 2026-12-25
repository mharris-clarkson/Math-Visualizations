function S13_3_Curvature_Definition_with_Osculating_Circle()
close all;

%% Load helper functions
run('setup.m')

%% ================== User parameters =====================
curve1 = @(t) 2*[cos(t)./(1 + 0.5*sin(t));
                 sin(t)./(1 + 0.5*sin(t))+0.5];

curve2 = @(t) [(sin(2.^t)-1.7).*cos(t);
               (sin(2.^t)-1.7).*sin(t)];

r_fun = curve1;

tlims = [0 2*pi];
s0 = 0;
kappaTol = 1e-6;   % below this the curve is straight: no osculating circle

%% Build app
headText = 'Definition of Curvature ($\kappa$) in 2D';
app = uiFigure(headText,1);
% The heading is a text above the plot: rewriting a real title is slow enough
% to make dragging lag
title(app.ax, ' ')
hHead = text(app.ax, 0.5, 1.01, '', 'Units', 'normalized', 'Interpreter', 'latex', ...
    'FontSize', app.ax.FontSize*app.ax.TitleFontSizeMultiplier, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');

% Derivatives (replaced when the curve switches)
r_prime  = @(t) Diff_f(r_fun,t);
r_double = @(t) Diff2_f(r_fun,t);

t_samples = linspace(tlims(1), tlims(2), 10000);
[s_samples, sMax] = arclength_param(r_fun,t_samples);
t_of_s = @(s) interp1(s_samples, t_samples, s, 'linear', 'extrap');

%% Plot curve
r = r_fun(t_samples);
hCurve = plot(app.ax, r(1,:), r(2,:),'b','LineWidth',2);

%% Initial geometry
[r0,T,N,kappa,R,C] = computeVectors_s(s0);

hPoint = plot(app.ax,r0(1), r0(2), '.r', 'MarkerSize', 24);
hT = quiver(app.ax,r0(1), r0(2), T(1), T(2), 0, 'r','LineWidth',2);
hN = quiver(app.ax,r0(1), r0(2), abs(kappa)*N(1), abs(kappa)*N(2), 0, 'm','LineWidth',2);   % dT/ds = kappa*N

theta = linspace(0,2*pi,200);
hCircle = plot(app.ax,NaN, NaN, 'k--','LineWidth',1.5);   % filled by updatePlot_s

legend(app.ax,[hT,hN,hCircle], {'$\vec{T}$','$d\vec{T}/ds$','Osculating Circle'},'FontSize',16);

Pretty_Plot(app.ax);
xlim(app.ax,[-5,5])
ylim(app.ax,[-5,5])
daspect(app.ax,[1 1 1])

%% ================= UI =====================
NumControls = 2;

sSlider = app.addControl('slider', 'Arc Length: $s = $', 1, NumControls, @updatePlot_s,...
    'Default', s0,'Min', 0, 'Max',sMax);

app.addControl('button','Switch to Mr. Polar Face',2,NumControls,@updatePlot_switchCurve, ...
    'Toggle', ["Switch to Mr. Polar Face", "Switch to Ellipse"]);

%% Initial draw
updatePlot_s();

% Drag the point along the curve. The line is read each time, so either curve works
Drag_Point_On_Curve(app.ax, hCurve, @curveParams, @dragPoint, 'DragEndFcn', @refreshLabel, 'RestFcn', @refreshLabel, ...
    'Point', hPoint, 'Color', [1 0 0])

%% ================= Functions =====================

function [r0,T,N,kappa,R,C] = computeVectors_s(s_val)
    t_val = t_of_s(s_val);
    r0 = r_fun(t_val);
    r1 = r_prime(t_val);
    r2 = r_double(t_val);

    T = r1 / norm(r1);

    kappa = (r1(1)*r2(2) - r1(2)*r2(1)) / (norm(r1)^3);

    N = [-r1(2); r1(1)]/norm(r1);
    N = sign(kappa)*N;

    R = abs(1/kappa);
    C = r0 + R*N;
end

function updatePlot_s(~,~)
    s_val = sSlider.Value;
    [r0,T,N,kappa,R,C] = computeVectors_s(s_val);

    set(hPoint,'XData',r0(1),'YData',r0(2));
    set(hT,'XData',r0(1),'YData',r0(2),'UData',T(1),'VData',T(2));
    set(hN,'XData',r0(1),'YData',r0(2),'UData',abs(kappa)*N(1),'VData',abs(kappa)*N(2));

    % Osculating circle (hidden where the curve is straight and R is infinite)
    if abs(kappa) < kappaTol
        set(hCircle,'Visible','off');
    else
        set(hCircle,'XData',C(1) + R*cos(theta),'YData',C(2) + R*sin(theta),'Visible','on');
    end

    % kappa is the signed 2D curvature; the title shows |dT/ds|
    hHead.String = sprintf('%s: $\\kappa = |d\\vec{T}/ds| = %.3f$', headText, abs(kappa));
end

function updatePlot_switchCurve(src,~)
    if src.Value
        r_fun = curve2;
    else
        r_fun = curve1;
    end
    r_prime  = @(t) Diff_f(r_fun,t);
    r_double = @(t) Diff2_f(r_fun,t);

    [s_samples, sMax] = arclength_param(r_fun, t_samples);
    t_of_s = @(s) interp1(s_samples, t_samples, s, 'linear', 'extrap');

    r = r_fun(t_samples);
    set(hCurve,'XData',r(1,:),'YData',r(2,:));

    app.UpdateUISlider(sSlider,0,'Max',sMax);
  
    updatePlot_s();
end

% s values of the samples of the curve now showing
function s = curveParams()
    s = s_samples;
end

% The mouse moves the slider. Its label is slow to draw, so it waits until the mouse rests
function dragPoint(s_val,~,~,~)
    sSlider.UserData.holdLabel = true;
    sSlider.Value = min(max(s_val, sSlider.Min), sSlider.Max);
    updatePlot_s();
end

function refreshLabel()
    sSlider.UserData.holdLabel = false;
    sSlider.UserData.updateLabel(true)
end

% Arc length s(t) on the samples t
function [s, sMax] = arclength_param(r_fun,t_samples)
    r_prime_squared = Diff_f(r_fun,t_samples).^2;
    ds = sqrt(r_prime_squared(1,:) + r_prime_squared(2,:));
    s = cumtrapz(t_samples, ds);
    sMax = s(end);
end

end