function S13_2_vector_derivative
%% Script showing the idea behind the definition of the vector derivative
% of a curve in R3. Drag the diamond at r(t_0 + dt) along the curve: at
% r(t_0) it shows the limit dt -> 0, and it can go on to negative dt.
% In the 3D view, dragging anywhere else turns the view.
%
%% Author Info
%
% This function was written by Dr Matthew Harris an assistant professor at
% Clarkson university for visually teaching MA 231: Calculus 3.
close all;

%% User parameters for math objects.
% Adjust these to modify selected math objects below.
r = @(t) [cos(t); sin(t); 0.5*t];

t0  = pi/2;
dt0 = 0.5;          % starting and largest dt

t_Plot_range = [0, pi-.25];
Min_dt = 1e-8;      % dt below this counts as 0
snapTol = 10*Min_dt;  % a slider value this small snaps to the limit dt -> 0 (as in S13_2_Calc_1_derivative)
dragSnap = 0.1;     % the dragged point sticks near multiples of this dt (0 is the limit)
axisPad = 0.25;     % padding around the curve in every direction
nCurve  = 300;      % points on the plotted curve

%% ==== Below this we build the UI, compute the needed math functions for future updates and update ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Definition for $\vec r\,''(t)$ (2D view; use the button to change to 3D)',1);
title(app.ax,app.fig.Name)

%% ============== Make the initial plots =================================
view(app.ax,0,90)

tPlot = linspace(t_Plot_range(1), t_Plot_range(2), nCurve);
curve = r(tPlot);
p1 = r(t0);
p2 = r(t0 + dt0);

hCurve = plot3(app.ax,curve(1,:),curve(2,:),curve(3,:), ...
    'b','LineWidth',2);

% Tangent vector and tangent line
drdt = Diff_f_forward(r,t0);
hdrdt = quiver3(app.ax,p1(1),p1(2),p1(3), ...
    drdt(1),drdt(2),drdt(3), ...
    1,'g','AutoScale','off','LineWidth',2,'MaxHeadSize',0.5);

tangentLength = 1.2;
linePoints = p1 + drdt(:) * tangentLength * [-1 1];
hTangent = plot3(app.ax, linePoints(1,:), linePoints(2,:), linePoints(3,:), ...
    'k--','LineWidth',1);

% Vector: r(t0)
Vec_R_t0 = quiver3(app.ax,0,     0, 0,...
    p1(1), p1(2), p1(3),...
    1,'k','AutoScale','off','LineWidth',2,'MaxHeadSize',0.5);

% Vector: r(t0 + dt)
Vec_R_t0dt = quiver3(app.ax,0,     0, 0,...
    p2(1), p2(2), p2(3),...
    1,'m','AutoScale','off','LineWidth',2,'MaxHeadSize',0.5);

% Difference quotient (approximate r')
Tan_r_Vec = Diff_f_forward(r,t0,'Dt', dt0);
hTan_r = quiver3(app.ax,p1(1),    p1(2),    p1(3),...
    Tan_r_Vec(1),Tan_r_Vec(2),Tan_r_Vec(3),...
    1,'r','AutoScale','off','LineWidth',4,'MaxHeadSize',0.5);

% r(t + dt) - r(t)
Sec_vec = p2 - p1;
hSec_vec = quiver3(app.ax,p1(1),    p1(2),    p1(3),...
    Sec_vec(1),Sec_vec(2),Sec_vec(3),...
    1,'c','AutoScale','off','LineWidth',2,'MaxHeadSize',0.5);

% Origin, r(t0) and r(t0 + dt)
plot3(app.ax,0,0,0, ...
    'ko','MarkerSize',8,...
    'MarkerFaceColor','k',...
    'LineWidth',2);
text(app.ax, 0.01, 0.01, 0.01, '$(0,0,0)$', ...
    'FontSize', 18)

plot3(app.ax,p1(1),p1(2),p1(3), ...
    'ko','MarkerSize',8,...
    'MarkerFaceColor','k',...
    'LineWidth',2);

Point_R_t0dt = plot3(app.ax,p2(1),p2(2),p2(3), ...
    'mo','MarkerSize',8,...
    'MarkerFaceColor','m',...
    'LineWidth',2);

% Direction of the curve
Vec = Diff_f_forward(r,t_Plot_range(2));
quiver3(app.ax,curve(1,end), curve(2,end), curve(3,end),...
    Vec(1),       Vec(2), Vec(3),...
    0.25,'b','AutoScale','off','LineWidth',2,'MaxHeadSize',0.5);

%% Plot elements are done - Make pretty
% Twins of the moving arrows, far outside the plot, for the legend. With the
% arrows themselves it would be rebuilt at every move (slow)
twins = copyobj([Vec_R_t0dt, hTan_r, hSec_vec], app.ax);
set(twins, 'XData', 1e3)
legend(app.ax, [hCurve; hdrdt; hTangent; Vec_R_t0; twins(:)], ...
    {'Curve $\vec r(t)$','$\vec r\,''(t)$','Tangent Line',...
    '$\vec r(t_0)$','$\vec r(t_0 + \Delta t)$', ...
    '$\frac{\vec r(t_0 + \Delta t)-\vec r(t_0)}{\Delta t}$', '$\vec r(t_0 + \Delta t)-\vec r(t_0)$'}, ...
    'FontSize', 24);
Pretty_Plot(app.ax);
xlim(app.ax,[min(curve(1,:))-axisPad max(curve(1,:))+axisPad]);
ylim(app.ax,[min(curve(2,:))-axisPad max(curve(2,:))+axisPad]);
zlim(app.ax,[min(curve(3,:))-axisPad max(curve(3,:))+axisPad]);

%% Build UI
NumControls = 3;

dtSlider = app.addControl('slider', '$\Delta t = $', 1, NumControls, @updatePlot_dt,...
    'Default', dt0, 'Min', Min_dt, 'Max', dt0, ...
    'LimitLabel', '$\Delta t \to 0$', 'LimitAt', "zero");

app.addControl('button', 'Change Sign of $\Delta t$', 2, NumControls,  @updatePlot_btn_Swap_dt);

btn_view = app.addControl('button', 'Change to a 3D view', 3, NumControls,  @updatePlot_btn_view, ...
    'ColorChange', true, 'Toggle', ["Change to a 3D view", "Change to a 2D view"]);

%% Draggable diamond on r(t_0 + dt)
% dtSlider only covers one sign of dt, so the diamond has its own unseen
% slider that runs from -dt0 to dt0
dragSlider = uicontrol(app.fig, 'Style', 'slider', 'Visible', 'off', ...
    'Min', -dt0, 'Max', dt0, 'Value', dt0, ...
    'UserData', struct('updateLabel', @(~) dtSlider.UserData.updateLabel(true)));
dtCurve = linspace(-dt0, dt0, 1001)';

view(app.ax,-12,55)         % made in a 3D view, so that it can turn the view
hDrag = Drag_Handles_On_Curves(app.ax, dragSlider, @diamondPoint, @diamondCurve, ...
    @dragPoint, 'Snap', dragSnap, 'ShowCurve', false, 'OnRelease', @endDrag);
view(app.ax,0,90)
grabOrTurn = app.ax.ButtonDownFcn;
app.ax.ButtonDownFcn = @mousePress;
updatePlot()

%% Functions for UI elements
    function P = diamondPoint()
        P = r(t0 + dtSlider.Value).';
    end

    function [C, t] = diamondCurve(~)
        t = dtCurve;
        C = r(t0 + t.').';
    end

% The mouse sets dt. Passing through r(t_0) changes the slider to the other sign
    function dragPoint()
        dt = dragSlider.Value;
        if abs(dt) < Min_dt         % on r(t_0): the limit, from the side we came from
            dt = sign(dtSlider.Max)*Min_dt;
        end
        atLimit = app.isAtLimit(dtSlider);
        dtSlider.UserData.holdLabel = true;   % the label is slow: Drag_Handles_On_Curves redraws it
        if dt > 0
            set(dtSlider, 'Min', Min_dt, 'Max', dt0, 'Value', dt)
        else
            set(dtSlider, 'Min', -dt0, 'Max', -Min_dt, 'Value', dt)
        end
        if app.isAtLimit(dtSlider) ~= atLimit   % show the limit label at once
            dtSlider.UserData.updateLabel(true)
        end
        updatePlot()
    end

    function endDrag(~)
        dtSlider.UserData.holdLabel = false;
        dtSlider.UserData.updateLabel(true)
    end

% The 2D view stays flat when the mouse misses the diamond
    function mousePress(src, evt)
        grabOrTurn(src, evt)
        if ~btn_view.Value && ~dragSlider.UserData.holdLabel
            set(app.fig, 'WindowButtonMotionFcn', '', 'WindowButtonUpFcn', '')
        end
    end

% Snap tiny dt to the end of the slider (the limit dt -> 0)
    function updatePlot_dt(~,~)
        if abs(dtSlider.Value) < snapTol
            if dtSlider.Max > 0
                app.UpdateUISlider(dtSlider, dtSlider.Min)
            else
                app.UpdateUISlider(dtSlider, dtSlider.Max)
            end
        end
        updatePlot()
    end

    function updatePlot_btn_Swap_dt(~,~)
        if dtSlider.Max > 0
            app.UpdateUISlider(dtSlider, -dt0, "Min", -dt0, "Max", -Min_dt)
        else
            app.UpdateUISlider(dtSlider, dt0, "Min", Min_dt, "Max", dt0)
        end
        updatePlot()
    end

    function updatePlot_btn_view(~,~)
        if btn_view.Value
            Animate_View(app.ax,-12,55)
        else
            Animate_View(app.ax,0,90)
        end
    end

%% Main Draw update function. All initial plot functions are updated below.
    function updatePlot(~,~)
        dt = dtSlider.Value;
        p2 = r(t0 + dt);

        set(Vec_R_t0dt,'UData',p2(1),'VData',p2(2),'WData',p2(3));
        set(Point_R_t0dt,'XData',p2(1),'YData',p2(2),'ZData',p2(3));

        Tan_r_Vec = Diff_f_forward(r,t0,'Dt', dt);
        set(hTan_r,'UData',Tan_r_Vec(1),'VData',Tan_r_Vec(2),'WData',Tan_r_Vec(3));

        Sec_vec = p2 - p1;
        set(hSec_vec,'UData',Sec_vec(1),'VData',Sec_vec(2),'WData',Sec_vec(3));

        dragSlider.Value = dt;
        hDrag.update()
    end
end
