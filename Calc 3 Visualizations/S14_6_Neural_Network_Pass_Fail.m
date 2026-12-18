function S14_6_Neural_Network_Pass_Fail()
%% A small neural network learns a pass/fail rule by gradient descent.
%  Each fake student has four scores (Homework, Exam 1, Exam 2, Final).
%  The true rule is: PASS when the exam average is at least passMark AND
%  the weighted course average is at least passMark. The network sees only
%  the four (standardized) scores and the true labels. It has one hidden
%  layer of tanh neurons and a sigmoid output, so its output is a
%  probability P(pass). It is trained by gradient descent on the
%  cross-entropy loss, with the gradient found by the chain rule
%  (backpropagation).
%
%  The students fall in four quadrants around the pass lines:
%    Q1 exam avg >= passMark, course avg >= passMark : PASS
%    Q2 exam avg <  passMark, course avg >= passMark : FAIL (homework
%       carried the course average, but the exams are too low)
%    Q3 both below passMark                          : FAIL
%    Q4 exam avg >= passMark, course avg <  passMark : FAIL (homework
%       sank the course average)
%  quadFrac sets the share of students in each quadrant. Exams lie in
%  [scoreMin, scoreMax]; homework has a wider range [hwMin, hwMax], which
%  lets the two averages disagree. For each student a target pair (exam
%  avg, course avg) is drawn uniformly from the quadrant, Exam 1 and Exam 2
%  are drawn at random, and the Final and Homework are solved for so the
%  student hits the pair exactly. Targets that no in-range scores can
%  reach are dropped. Optionally, gap > 0 leaves an empty band of gap
%  points around each pass line.
%
%  Training: every epoch is one full-batch step theta_new = theta - lr*grad L
%  (no momentum). With lrType = 'fixed' the step size is lr0. With
%  lrType = 'adaptive' ("bold driver") a step that would raise the loss is
%  undone and retried with lr*lrDown (rejected tries are not epochs); after
%  each accepted step the next try starts from min(lr*lrUp, lrMax).
%  initType = 'orthogonal' starts the hidden weight vectors at right angles
%  to each other; 'random' uses initScale*randn.
%
%  The network is trained once, up front, for epochsMax epochs. The epochs
%  slider picks how many epochs are shown, and every panel shows the
%  network as it was after that many steps. The student slider (or a click
%  on a dot in the student plot) selects one student, who is then followed
%  through the network at the shown epoch.
%    Top left     : students by exam average vs course average, coloured
%                   by their TRUE result (green passed, red failed). A
%                   black x marks each student the network gets wrong
%                   (P(pass) >= 0.5 disagrees with the truth). Dashed
%                   lines are the true rule (PASS is top right); the large
%                   black ring is the selected student.
%    Top middle   : loss (cross-entropy, log scale) against epoch; grey is
%                   the whole run, blue the part up to the shown epoch.
%                   With training details on, the right axis (log scale)
%                   shows the gradient size in each layer, ||dL/dW1,dL/db1||
%                   (dashed) and ||dL/dW2,dL/db2|| (solid), and the step
%                   size (grey dotted), with dots at the shown epoch.
%    Bottom left  : accuracy against epoch, drawn the same way.
%    Bottom middle: the loss landscape on the plane of the training path
%                   (the PCA method of Li et al., "Visualizing the Loss
%                   Landscape of Neural Nets", 2018). All weights and
%                   biases form one vector theta. The two directions d1,
%                   d2 in which theta_k - theta_final varies most (from the
%                   SVD) span a plane through theta_final; the panel shows
%                   log(loss) at theta_final + a*d1 + b*d2 (dark = low
%                   loss). The path is projected onto this plane, with the
%                   start (yellow), the shown epoch (red dot) and the final
%                   weights (white star). The plane and contours are
%                   computed once. The magenta arrow is the next step,
%                   -lr*grad L, projected on the plane and magnified to
%                   stay between arrowLen(1) and arrowLen(2) of the plane
%                   width; the title gives the factor. It is only a
%                   projection, so it need not point straight downhill.
%    Right        : the network itself.
%                   Weights: band width = size of the weight relative to
%                   the largest in its layer, blue positive, red negative.
%                   Forward pass: the thin core line in each band carries
%                   the selected student's signal (input x weight, or
%                   activation x weight), blue +, red -, fading as the
%                   signal shrinks. Each input label shows the raw score;
%                   each hidden node shows its tanh activation a and a
%                   ring coloured by it; the output shows P(pass), the
%                   predicted and true label, and a ring coloured from
%                   red (0) to green (1).
%
%  Controls:
%    "Show training details" (off by default) adds the backpropagation
%    layer: magenta error numbers delta_out = p - y and
%    delta_j = delta_out*W2(j)*(1 - a_j^2) at each node (the chain rule
%    through tanh), magenta triangles on the edges showing the training
%    gradient at the shown epoch (up = the weight grows next step, size =
%    |dL/dw| relative to the largest in its layer), the gradient and
%    step-size curves, and the next-step arrow on the landscape.
%    "Show weight sizes" (off by default) fills each node by its total
%    outgoing |weight| (relative to the layer's largest; output node =
%    accuracy) and adds each node's percent share of its layer's weight.
%  A short key under the network explains whatever is switched on. The
%  command window lists a few test students scored by the trained network.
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
seed       = 42;     % random seed (same students and weights every run)
N          = 1000;   % number of fake students
scoreMin   = 40;     % exam scores lie in [scoreMin, scoreMax]
scoreMax   = 100;
hwMin      = 0;      % homework has its own, wider range [hwMin, hwMax]
hwMax      = 100;
quadFrac   = [0.4 0.2 0.2 0.2];   % share of students in Q1 (pass), Q2, Q3, Q4
gap        = 0;      % empty margin (points) around each pass line; 0 = none
nTries     = 50;     % tries per target pair before it is dropped
H          = 2;      % hidden neurons (0 = a single neuron)
lrType     = 'fixed';      % 'fixed' | 'adaptive' (bold driver)
lr0        = 5;      % starting learning rate (step size)
lrUp       = 1.1;    % adaptive: step size grows by this after a good step
lrMax      = 100;    % adaptive: largest step size allowed
lrDown     = 0.5;    % adaptive: step size shrinks by this after a bad step
initType   = 'orthogonal';   % starting hidden weights: 'orthogonal' | 'random'
initScale  = 0.5;    % typical size of a starting weight
epochsMax  = 2000;   % gradient descent steps computed (largest slider value)
epochStep  = 1;      % the epoch slider moves in steps of this many epochs
epochStart = 2000;   % epoch shown when the applet opens
studentStart = 1;    % student selected when the applet opens
showDetails = false; % start with the training details shown?
showWeights = false; % start with the weight sizes shown?
labelNoise = 0.00;   % fraction of labels flipped at random (try 0.03)

w_course   = [0.2 0.2 0.2 0.4];   % course-average weights for HW, E1, E2, Final
passMark   = 60;

nGrid      = 60;     % landscape grid is nGrid x nGrid
nLevels    = 25;     % contour levels of log(loss)
padFrac    = 0.25;   % padding around the projected path (fraction of range)
arrowScale = 30;     % next-step arrow is drawn this many times longer ...
arrowLen   = [0.1 0.3];   % ... within these fractions of the plane width
colGrad    = [0.75 0 0.75];   % colour of backprop data (delta, gradients)
fontSize   = 14;     % font size of the panels
colPass    = [0 0.65 0];   % students who actually passed
colFail    = [0.85 0 0];   % students who actually failed

% Test students [HW E1 E2 Final], scored by the trained network
testStudents = [ 70  65 62 61;    % Q1 just over the lines  -> PASS
                100  58 56 57;    % Q2 homework carries     -> FAIL
                 60  55 58 59;    % Q3 just under the lines -> FAIL
                 10  65 70 66 ];  % Q4 homework sinks       -> FAIL

%% ==== Below this we build the UI, compute the needed math functions for future updates ================
%% Load libraries
run('setup.m')

%% Build an applet that holds the figure, plot and all UI elements
app = uiFigure('Neural Network: Pass/Fail by Gradient Descent', 5);
axS = app.ax(1);   % students
axL = app.ax(2);   % loss
axA = app.ax(3);   % accuracy
axP = app.ax(4);   % weight path on the loss surface
axN = app.ax(5);   % network diagram
set(app.ax, 'FontSize', fontSize)

% Plots in the left two columns, the network in the wide right column
axS.Position = [0.05 0.58 0.21 0.33];
axL.Position = [0.32 0.58 0.20 0.33];
axA.Position = [0.05 0.17 0.21 0.31];
axP.Position = [0.32 0.17 0.20 0.31];
axN.Position = [0.58 0.12 0.41 0.80];

%% Optional math functions for plot computations
% Forward pass: hidden activations A1, output logit z, probability p
    function [p, A1, z] = forward(Xin, W1, b1, W2, b2)
        if H > 0
            A1 = tanh(Xin*W1 + b1);       % hidden layer
        else
            A1 = Xin;                     % no hidden layer
        end
        z = A1*W2 + b2;
        p = 1 ./ (1 + exp(-z));           % sigmoid output
    end

% Cross-entropy written in terms of the logit z (no log(0) for large |z|):
% -[y log p + (1-y) log(1-p)] = log(1 + e^z) - y z. Works column by column.
    function L = crossEntropy(z)
        L = mean(max(z, 0) + log1p(exp(-abs(z))) - y.*z, 1);
    end

% All parameters in one column vector theta = [W1(:); b1(:); W2; b2], and back
    function theta = packTheta(W1, b1, W2, b2)
        theta = [W1(:); b1(:); W2(:); b2];
    end

    function [W1, b1, W2, b2] = unpackTheta(theta)
        nIn = size(X, 2);
        W1 = reshape(theta(1:nIn*H), nIn, H);
        b1 = reshape(theta(nIn*H + (1:H)), 1, H);
        W2 = theta(nIn*H + H + (1:nW2));
        b2 = theta(end);
    end

% Loss for many parameter vectors at once (one per column of Theta),
% vectorized over the columns: no loop over grid points
    function L = lossMany(Theta)
        nIn = size(X, 2);
        nT  = size(Theta, 2);
        b2v = Theta(end, :);                                % 1 x nT
        if H > 0
            W1v = reshape(Theta(1:nIn*H, :), nIn, H*nT);    % [W1 of col 1, W1 of col 2, ...]
            b1v = reshape(Theta(nIn*H + (1:H), :), 1, H*nT);
            A   = reshape(tanh(X*W1v + b1v), N, H, nT);      % hidden layer for every column
            W2v = reshape(Theta(nIn*H + H + (1:H), :), 1, H, nT);
            Z   = reshape(sum(A .* W2v, 2), N, nT) + b2v;   % N x nT logits
        else
            Z   = X*Theta(1:nIn, :) + b2v;
        end
        L = crossEntropy(Z);
    end

%% Make fake student data
rng(seed);
% Columns HW, Exam 1, Exam 2, Final. Stratified by quadrant: for quadrant q
% the target averages (Ea, Ca) are uniform in that quadrant's box; for each
% target, nTries random (E1, E2) pairs, with Final and HW solved so that
% mean(E1,E2,Final) = Ea and w_course*scores = Ca exactly. The first try
% with all four scores in range is kept; targets with none are dropped.
% Vectorized over a batch of targets and all tries at once.
if w_course(1) == 0
    error('S14_6_Neural_Network_Pass_Fail: w_course(1) (homework) must be nonzero to solve for HW.')
end
span   = scoreMax - scoreMin;
inExam = @(v) v >= scoreMin & v <= scoreMax;
inHW   = @(v) v >= hwMin & v <= hwMax;
% Smallest and largest course average any student can have
cMin = w_course * [hwMin; scoreMin*ones(3,1)];
cMax = w_course * [hwMax; scoreMax*ones(3,1)];
% Quadrant boxes [examLo examHi courseLo courseHi], in the order Q1..Q4
% (each box stops gap points short of the pass lines, so no student is
% closer than gap to either line)
pHi = passMark + gap;  pLo = passMark - gap;
quadBox = [pHi      scoreMax pHi  cMax;
           scoreMin pLo      pHi  cMax;
           scoreMin pLo      cMin pLo;
           pHi      scoreMax cMin pLo];
nQuad = round(N*quadFrac(:)/sum(quadFrac));
nQuad(1) = N - sum(nQuad(2:4));                        % counts add up to N
S = zeros(0, 4);
for q = 1:4
    Sq = zeros(0, 4);
    bx = quadBox(q, :);
    nBatch = 0;
    while size(Sq, 1) < nQuad(q)
        nBatch = nBatch + 1;
        if nBatch > 50 && isempty(Sq)
            error(['S14_6_Neural_Network_Pass_Fail: no student can reach quadrant Q%d with these ' ...
                'score ranges and course weights; widen [hwMin, hwMax] or set quadFrac(%d) = 0.'], q, q)
        end
        nB  = max(200, 20*(nQuad(q) - size(Sq, 1)));   % targets in this batch
        Ea  = bx(1) + (bx(2) - bx(1))*rand(nB, 1);     % target exam average
        Ca  = bx(3) + (bx(4) - bx(3))*rand(nB, 1);     % target course average
        E1  = scoreMin + span*rand(nB, nTries);        % one column per try
        E2  = scoreMin + span*rand(nB, nTries);
        Fin = 3*Ea - E1 - E2;
        HW  = (Ca - w_course(2)*E1 - w_course(3)*E2 - w_course(4)*Fin) / w_course(1);
        ok  = inExam(Fin) & inHW(HW);
        [found, tryIdx] = max(ok, [], 2);              % first good try of each target
        idx = sub2ind([nB nTries], (1:nB).', tryIdx);
        Sq  = [Sq; HW(idx(found)), E1(idx(found)), E2(idx(found)), Fin(idx(found))]; %#ok<AGROW>
    end
    S = [S; Sq(1:nQuad(q), :)]; %#ok<AGROW>
end
S = S(randperm(N), :);                                 % mix the quadrants (student numbers are random)
S = S(1:N, :);

courseAvg = S * w_course';
examAvg   = mean(S(:,2:4), 2);
y = double(examAvg >= passMark & courseAvg >= passMark);   % true labels

flip = rand(N,1) < labelNoise;
y(flip) = 1 - y(flip);

fprintf('Pass rate: %.1f%%\n', 100*mean(y));
fprintf('Students with course avg >= %g but failing exams: %d\n', ...
        passMark, sum(courseAvg >= passMark & examAvg < passMark));

% Standardize inputs (mean 0, std 1)
mu = mean(S);  sd = std(S);
X  = (S - mu) ./ sd;

%% Train once with gradient descent, keeping the weights after every step
% State k (k = 0..epochsMax) is the network after k steps; it is stored in
% column/page k+1.
if H > 0
    switch lower(initType)
        case 'orthogonal'
            % Hidden neurons start pointing in different directions of input
            % space: orthonormal columns (H <= 4), or orthonormal rows when
            % there are more neurons than inputs. Scaled so a typical weight
            % is initScale, as for 'random'.
            if H <= 4
                [Q, ~] = qr(randn(4, H), 0);
                W1 = 2*initScale*Q;                 % columns of length 2*initScale = sqrt(4)*initScale
            else
                [Q, ~] = qr(randn(H, 4), 0);
                W1 = sqrt(H)*initScale*Q.';
            end
        otherwise
            W1 = initScale*randn(4, H);
    end
    b1 = zeros(1, H);        % standardized inputs: boundaries start at the centre
    W2 = initScale*randn(H, 1);
else
    W1 = zeros(4, 0);  b1 = zeros(1, 0);
    W2 = initScale*randn(4, 1);  % single neuron: inputs go straight to the output
end
b2 = 0;
nW2 = numel(W2);

Theta    = zeros(numel(packTheta(W1, b1, W2, b2)), epochsMax + 1);  % one column per epoch
Grad     = zeros(size(Theta));      % gradient dL/dtheta at every stored state (same packing)
lossHist = zeros(epochsMax + 1, 1);
accHist  = zeros(epochsMax + 1, 1);
lrHist   = zeros(epochsMax + 1, 1);   % step size used for the step leaving each state
Steps    = zeros(size(Theta));        % the actual step taken leaving each state
lrNow    = lr0;

for k = 1:epochsMax + 1
    % ---- store state k-1 ----
    Theta(:, k) = packTheta(W1, b1, W2, b2);

    % ---- forward pass ----
    [p, A1, z] = forward(X, W1, b1, W2, b2);
    lossHist(k) = crossEntropy(z);
    accHist(k)  = 100*mean((p >= 0.5) == y);

    % ---- backward pass (chain rule) ----
    dz2 = (p - y) / N;             % dLoss/dz for sigmoid + cross-entropy
    dW2 = A1' * dz2;
    db2 = sum(dz2);
    if H > 0
        dA1 = dz2 * W2';
        dZ1 = dA1 .* (1 - A1.^2);  % derivative of tanh
        dW1 = X' * dZ1;
        db1 = sum(dZ1, 1);
    else
        dW1 = zeros(4, 0);  db1 = zeros(1, 0);
    end
    Grad(:, k) = packTheta(dW1, db1, dW2, db2);   % also kept for the last state
    if k > epochsMax, break, end

    % ---- gradient descent step: theta_new = theta - lr * grad ----
    if strcmpi(lrType, 'adaptive')
        % Bold driver: try the step; if the loss would go up, undo it and
        % try again with a smaller step (these tries are not epochs); after
        % a step that lowers the loss, let the next step be a bit bigger.
        for tryNo = 1:60
            [~, ~, zTry] = forward(X, W1 - lrNow*dW1, b1 - lrNow*db1, W2 - lrNow*dW2, b2 - lrNow*db2);
            if crossEntropy(zTry) <= lossHist(k), break, end
            lrNow = lrNow*lrDown;
        end
    end
    lrHist(k) = lrNow;             % step size used to leave state k-1
    Steps(:, k) = -lrNow*Grad(:, k);
    W2 = W2 - lrNow*dW2;   b2 = b2 - lrNow*db2;
    if H > 0
        W1 = W1 - lrNow*dW1;   b1 = b1 - lrNow*db1;
    end
    if strcmpi(lrType, 'adaptive')
        lrNow = min(lrNow*lrUp, lrMax);
    end
end
% The step the next (not shown) epoch would try first
lrHist(end) = lrNow;  Steps(:, end) = -lrNow*Grad(:, end);
epochs = 0:epochsMax;

% Test students, scored by the fully trained network
pt = forward((testStudents - mu)./sd, W1, b1, W2, b2);
fprintf('\n  HW  E1  E2  Fin | P(pass)  Prediction (after %d epochs)\n', epochsMax);
for k = 1:size(testStudents, 1)
    lbl = 'FAIL'; if pt(k) >= 0.5, lbl = 'PASS'; end
    fprintf('%4d%4d%4d%5d | %6.3f   %s\n', testStudents(k,:), pt(k), lbl);
end

%% Precompute math for updates
% Loss landscape on the plane of the training path (PCA, Li et al. 2018).
% Rows of D are theta_k - theta_final; its top two right singular vectors
% d1, d2 (unit length) are the directions in which the path varies most.
thetaStar = Theta(:, end);
D = (Theta - thetaStar).';                       % (epochsMax+1) x nParams
[~, Sv, V] = svd(D, 'econ');
sv = diag(Sv);
d1 = V(:, 1);  d2 = V(:, 2);
aPath = D*d1;  bPath = D*d2;                      % projected path
% Orient the axes so the path runs from lower left toward the star at (0,0)
if aPath(1) > 0, d1 = -d1; aPath = -aPath; end
if bPath(1)  > 0, d2 = -d2; bPath  = -bPath;  end
explained = (sv(1)^2 + sv(2)^2) / sum(sv.^2);

% Grid over the projected path plus padding; loss computed once, in blocks
% of columns to keep memory small
padA = padFrac*max(max(aPath) - min(aPath), eps);
padB = padFrac*max(max(bPath)  - min(bPath),  eps);
ga = linspace(min(aPath) - padA, max(aPath) + padA, nGrid);
gb = linspace(min(bPath)  - padB, max(bPath)  + padB, nGrid);
[GA, GB] = meshgrid(ga, gb);
Lgrid = zeros(1, numel(GA));
blk = 500;
for i0 = 1:blk:numel(GA)
    idx = i0:min(i0 + blk - 1, numel(GA));
    Lgrid(idx) = lossMany(thetaStar + d1*GA(idx) + d2*GB(idx));
end
Lgrid = reshape(Lgrid, nGrid, nGrid);

% Gradient size per layer at every epoch: layer 1 = (W1, b1), layer 2 = (W2, b2)
nL1   = 4*H + H;                                 % parameters in layer 1
gNorm1 = vecnorm(Grad(1:nL1, :), 2, 1).';
gNorm2 = vecnorm(Grad(nL1+1:end, :), 2, 1).';
% Next step (the step actually taken, -lr*grad L) projected onto the PCA
% plane: components along d1 and d2
stepA = Steps.'*d1;
stepB = Steps.'*d2;

%% Make the initial plots
% ---- Students ----
cmapS = [linspace(0.85,0.1,64)' linspace(0.2,0.6,64)' linspace(0.2,0.3,64)'];   % red -> green (output ring)
% Dots coloured once by the true result (N x 3 RGB)
hSc = scatter(axS, examAvg, courseAvg, 30, colFail + y.*(colPass - colFail), ...
    'filled', 'MarkerEdgeColor', [.3 .3 .3]);
hX  = plot(axS, NaN, NaN, 'kx', 'MarkerSize', 11, 'LineWidth', 2.25, ...
    'HitTest', 'off', 'PickableParts', 'none');
hSel = plot(axS, NaN, NaN, 'ko', 'MarkerSize', 18, 'LineWidth', 2.5, ...
    'HitTest', 'off', 'PickableParts', 'none');           % selected student
xline(axS, passMark, 'k--', 'HitTest', 'off', 'PickableParts', 'none');
yline(axS, passMark, 'k--', 'HitTest', 'off', 'PickableParts', 'none');
% Legend from marker-only stand-ins (the scatter itself has per-point colours)
hLegP = plot(axS, NaN, NaN, 'o', 'MarkerFaceColor', colPass, 'MarkerEdgeColor', [.3 .3 .3]);
hLegF = plot(axS, NaN, NaN, 'o', 'MarkerFaceColor', colFail, 'MarkerEdgeColor', [.3 .3 .3]);
legend(axS, [hLegP hLegF hX hSel], {'passed', 'failed', 'network is wrong', 'selected student'}, ...
    'Location', 'northwest', 'FontSize', fontSize - 3, 'AutoUpdate', 'off');
xlabel(axS, 'Exam average');  ylabel(axS, 'Course average');
text(axS, 0.97, 0.97, '\textbf{PASS}', 'Units', 'normalized', 'FontSize', fontSize, ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', ...   % top-right = PASS region
    'HitTest', 'off', 'PickableParts', 'none');
axis(axS, [min(examAvg) max(examAvg) min(courseAvg) max(courseAvg)] + [-2 2 -2 2])
% Click a dot (or near one) to select that student. The default drag-to-pan
% and scroll-zoom are turned off here so a click is always a selection.
disableDefaultInteractivity(axS)
set([hSc axS], 'ButtonDownFcn', @pickStudent);

% ---- Loss ----
plot(axL, epochs, lossHist, '-', 'Color', [.8 .8 .8], 'LineWidth', 1);
hL  = plot(axL, NaN, NaN, 'b', 'LineWidth', 1.5);
hLd = plot(axL, NaN, NaN, 'bo', 'MarkerFaceColor', 'b', 'MarkerSize', 6);
set(axL, 'YScale', 'log');
xlabel(axL, 'Training step (epoch)');  ylabel(axL, 'Loss (lower is better)');
xlim(axL, [0 epochsMax]);
ylim(axL, [min(lossHist) max(lossHist)].*[0.8 1.25]);
% Right axis: gradient size per layer (log scale), dots at the shown epoch
yyaxis(axL, 'right');  hold(axL, 'on');
if H > 0
    hG1 = plot(axL, epochs, gNorm1, '--', 'Color', colGrad, 'LineWidth', 1);
    hG1d = plot(axL, NaN, NaN, 'o', 'Color', colGrad, 'MarkerSize', 5, 'LineStyle', 'none');
else
    hG1 = gobjects(0);  hG1d = gobjects(0);
end
hG2  = plot(axL, epochs, gNorm2, '-', 'Color', colGrad, 'LineWidth', 1);
hG2d = plot(axL, NaN, NaN, 'o', 'Color', colGrad, 'MarkerFaceColor', colGrad, 'MarkerSize', 5, 'LineStyle', 'none');
hLR  = plot(axL, epochs, lrHist, ':', 'Color', [0.35 0.35 0.35], 'LineWidth', 1.5);   % step size (learning rate)
hLRd = plot(axL, NaN, NaN, 's', 'Color', [0.35 0.35 0.35], 'MarkerFaceColor', [0.35 0.35 0.35], ...
    'MarkerSize', 5, 'LineStyle', 'none');
set(axL, 'YScale', 'log');
gAll = [gNorm1(gNorm1 > 0); gNorm2(gNorm2 > 0); lrHist(lrHist > 0)];
ylim(axL, [min(gAll) max(gAll)].*[0.8 1.25]);
ylabel(axL, 'Push (gradient size) and step size');
axL.YAxis(1).Color = [0 0 1];  axL.YAxis(2).Color = colGrad;
yyaxis(axL, 'left');


% ---- Accuracy ----
plot(axA, epochs, accHist, '-', 'Color', [.8 .8 .8], 'LineWidth', 1);
hA  = plot(axA, NaN, NaN, 'Color', [0 .6 0], 'LineWidth', 1.5);
hAd = plot(axA, NaN, NaN, 'o', 'Color', [0 .6 0], 'MarkerFaceColor', [0 .6 0], 'MarkerSize', 6);
xlabel(axA, 'Training step (epoch)');  ylabel(axA, 'Guessed right (\%)');
xlim(axA, [0 epochsMax]);  ylim(axA, [min(40, floor(min(accHist))) 100]);

% ---- Training path on the PCA plane of the loss landscape ----
contourf(axP, ga, gb, log(Lgrid), nLevels, 'LineColor', 'none');
colormap(axP, parula);
plot(axP, aPath, bPath, '-', 'Color', [1 1 1 0.5], 'LineWidth', 0.75);  % whole run, faint
hP    = plot(axP, NaN, NaN, 'r.-', 'LineWidth', 1, 'MarkerSize', 6);
hP0   = plot(axP, aPath(1), bPath(1), 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 8);
hStar = plot(axP, 0, 0, 'kp', 'MarkerFaceColor', 'w', 'MarkerSize', 14);
hNow  = plot(axP, NaN, NaN, 'ko', 'MarkerFaceColor', 'r', 'MarkerSize', 8);
hStep = quiver(axP, 0, 0, 0, 0, 0, 'Color', colGrad, 'LineWidth', 2, 'MaxHeadSize', 0.8);
axis(axP, [ga([1 end]) gb([1 end])]);
xlabel(axP, 'Main direction the weights moved');  ylabel(axP, 'Second direction');
grid(axP, 'off');  box(axP, 'on');
nParams = numel(thetaStar);

% ---- Network diagram ----
net = initNet(axN);

%% Build UI
% One row of controls along the bottom: the two sliders, then two toggles
NumControls = 4;

epochSlider = app.addControl('slider', 'Training step (epoch) $=$ ', 1, NumControls, @updatePlot, ...
    'Default', epochStart, 'Min', 0, 'Max', epochsMax, 'Number_format', '%d', ...
    'Step', epochStep, 'colOrRow', 'row');
% Redraw while dragging too
addlistener(epochSlider, 'ContinuousValueChange', @updatePlot);

studentSlider = app.addControl('slider', 'Selected student $=$ ', 2, NumControls, @updateStudent, ...
    'Default', studentStart, 'Min', 1, 'Max', N, 'Number_format', '%d', ...
    'Step', 1, 'colOrRow', 'row');
addlistener(studentSlider, 'ContinuousValueChange', @updateStudent);

btnDetails = app.addControl('button', '', 3, NumControls, @toggleLayers, ...
    'ColorChange', true, 'colOrRow', 'row', ...
    'Toggle', ["Show training details", "Hide training details"]);
btnWeights = app.addControl('button', '', 4, NumControls, @toggleLayers, ...
    'ColorChange', true, 'colOrRow', 'row', ...
    'Toggle', ["Show weight sizes", "Hide weight sizes"]);
btnDetails.Value = double(showDetails);   % text and highlight follow the value
btnWeights.Value = double(showWeights);

% One-line hint just above the controls (tagged as a control so the plots
% leave room for it)
axHint = axes(app.fig, 'Units', 'normalized', 'Position', [0 0.075 1 0.025], ...
    'Visible', 'off', 'Tag', 'uiFigureControl', 'HitTest', 'off');
text(axHint, 0.5, 0.5, ['\textit{Drag the training-step slider to watch the network learn; ' ...
    'click a student (dot) to follow them through the network.}'], ...
    'HorizontalAlignment', 'center', 'FontSize', fontSize - 2, 'Color', [.35 .35 .35]);

% Shrink the plots so every title and label fits
Fit_Axes_To_Titles(app);

% Weights at the shown epoch, shared with drawStudent (set by redraw)
curW1 = [];  curb1 = [];  curW2 = [];  curb2 = [];  curAcc = 0;
inShare = zeros(4, 1);  hidShare = zeros(H, 1);
curEp = epochStart;

applyLayers()
redraw(epochStart)

%% Functions for UI elements
% Network diagram: edges, nodes (white disc + fill patch + outline), labels
    function net = initNet(ax)
        hold(ax, 'on');  axis(ax, 'equal');  axis(ax, 'off');
        r = 0.4;  nIn = 4;
        xIn = 0;  xH = 2.5;  xOut = 5;
        yIn = linspace(3, -3, nIn)';
        if H > 0
            yH = linspace(3.5, -3.5, H)';
            if H == 1, yH = 0; end
        else
            yH = zeros(0, 1);
        end
        yOut = 0;
        edgeCol = [.7 .7 .7];

        % Edges first so the nodes sit on top. Each edge is a pale band
        % (width = |weight|) with a thin core line on top (colour = the
        % signal the selected student sends along it).
        if H > 0
            [net.e1, net.c1] = makeEdges(ax, xIn, yIn, xH, yH);
            [net.e2, net.c2] = makeEdges(ax, xH, yH, xOut, yOut);
        else
            net.e1 = gobjects(0);  net.c1 = gobjects(0);
            [net.e2, net.c2] = makeEdges(ax, xIn, yIn, xOut, yOut);
        end

        % Training gradient on each edge: a magenta triangle part way along
        % the edge (up = the weight grows next step, down = it shrinks)
        if H > 0
            [net.g1x, net.g1y] = edgePoints(xIn, yIn, xH, yH, 0.55);
            [net.g2x, net.g2y] = edgePoints(xH, yH, xOut, yOut, 0.62);
        else
            net.g1x = zeros(4, 0);  net.g1y = zeros(4, 0);
            [net.g2x, net.g2y] = edgePoints(xIn, yIn, xOut, yOut, 0.45);
        end
        gm = {'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 0.5};
        net.g1up = scatter(ax, NaN, NaN, 36, colGrad, '^', gm{:});
        net.g1dn = scatter(ax, NaN, NaN, 36, colGrad, 'v', gm{:});
        net.g2up = scatter(ax, NaN, NaN, 36, colGrad, '^', gm{:});
        net.g2dn = scatter(ax, NaN, NaN, 36, colGrad, 'v', gm{:});

        cx  = [xIn*ones(nIn,1); xH*ones(H,1); xOut];
        cy  = [yIn; yH; yOut];
        col = [repmat([0.95 0.6 0.1], nIn, 1); repmat([0.5 0.4 0.8], H, 1); [0.1 0.6 0.3]];
        t = linspace(0, 2*pi, 80);
        net.cx = cx;  net.cy = cy;  net.r = r;  net.nIn = nIn;
        net.fill = gobjects(numel(cx), 1);
        for k2 = 1:numel(cx)
            patch(ax, cx(k2) + r*cos(t), cy(k2) + r*sin(t), 'w', 'EdgeColor', 'none');
            net.fill(k2) = patch(ax, NaN, NaN, col(k2,:), 'EdgeColor', 'none');
            plot(ax, cx(k2) + r*cos(t), cy(k2) + r*sin(t), 'k-', 'LineWidth', 1.2);
        end

        % Selected student: a ring outside the hidden and output nodes
        % (colour = activation) and a number beside each hidden node
        rr = 1.3*r;
        net.ring = gobjects(H + 1, 1);
        net.txtH = gobjects(H, 1);
        for j = 1:H + 1
            k2 = nIn + j;
            net.ring(j) = plot(ax, cx(k2) + rr*cos(t), cy(k2) + rr*sin(t), '-', ...
                'Color', 'w', 'LineWidth', 4);
        end
        net.txtDH = gobjects(H, 1);
        for j = 1:H
            net.txtH(j) = text(ax, xH + rr + 0.08, yH(j) + 0.22, '', ...
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', ...
                'FontSize', fontSize - 4, 'BackgroundColor', 'w', 'Margin', 0.5);
            net.txtDH(j) = text(ax, xH + rr + 0.08, yH(j) - 0.22, '', ...   % backprop delta
                'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', ...
                'FontSize', fontSize - 4, 'Color', colGrad, 'BackgroundColor', 'w', 'Margin', 0.5);
        end
        net.txtDOut = text(ax, xOut + rr + 0.15, yOut - 1.7, '', ...         % output delta, under the output text
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
            'FontSize', fontSize - 3, 'Color', colGrad, 'BackgroundColor', 'w', 'Margin', 0.5);

        net.names = {'HW', 'Exam 1', 'Exam 2', 'Final'};
        net.txtIn = gobjects(nIn, 1);
        for i = 1:nIn
            net.txtIn(i) = text(ax, xIn - r - 0.15, yIn(i), net.names{i}, ...
                'HorizontalAlignment', 'right', 'FontSize', fontSize - 2);
        end
        net.txtOut = text(ax, xOut + rr + 0.15, yOut, '', 'FontSize', fontSize - 2);
        hdr = {'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', fontSize - 1};
        text(ax, xIn, 4.1, {'\textbf{Scores}', '(inputs)'}, hdr{:});
        if H > 0
            text(ax, xH, 4.1, {'\textbf{Middle layer}', '(hidden neurons)'}, hdr{:});
        end
        text(ax, xOut, 4.1, {'\textbf{Guess}', '(output)'}, hdr{:});
        % Key: plain-language meaning of whatever is switched on
        net.key = text(ax, (-3.3 + 8.8)/2, -4.25, '', 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'top', 'FontSize', fontSize - 4);
        xlim(ax, [-3.3 8.8]);  ylim(ax, [-6.0 5.6]);   % room for the labels on both sides
        title(ax, {'The network, with one student flowing through it', ...
                   'blue $=$ positive weight, red $=$ negative weight'}, 'FontWeight', 'normal');
    end

% Band (weight) and core (signal) line for every pair of nodes
    function [band, core] = makeEdges(ax, x1, y1, x2, y2)
        n1 = numel(y1);  n2 = numel(y2);
        band = gobjects(n1, n2);  core = gobjects(n1, n2);
        for i = 1:n1
            for j = 1:n2
                band(i,j) = plot(ax, [x1 x2], [y1(i) y2(j)], '-', 'Color', [.85 .85 .85]);
            end
        end
        for i = 1:n1
            for j = 1:n2
                core(i,j) = plot(ax, [x1 x2], [y1(i) y2(j)], '-', 'Color', [1 1 1 0], ...
                    'LineWidth', 1);
            end
        end
        if n2 == 1, band = band(:);  core = core(:);  end
    end

% Points a fraction f of the way along every edge from (x1,y1) to (x2,y2)
    function [px, py] = edgePoints(x1, y1, x2, y2, f)
        px = repmat(x1 + f*(x2 - x1), numel(y1), numel(y2));
        py = (1 - f)*y1(:) + f*y2(:).';
    end

% Gradient triangles for one layer: direction = sign of the next change
% -lr*g, size = |g| relative to the largest |g| in the layer
    function styleGrads(hUp, hDn, px, py, g)
        if isempty(g), return, end
        sz = (3 + 9*abs(g(:))/max(max(abs(g(:))), eps)).^2;
        up = -g(:) >= 0;                 % the weight moves opposite to its gradient
        set(hUp, 'XData', px(up),  'YData', py(up),  'SizeData', sz(up));
        set(hDn, 'XData', px(~up), 'YData', py(~up), 'SizeData', sz(~up));
    end

% Restyle the network diagram for one set of weights
    function updateNet(W1, W2, acc)
        if H > 0
            m1 = max(abs(W1(:)));
            for i = 1:4
                for j = 1:H
                    styleEdge(net.e1(i,j), net.c1(i,j), W1(i,j), m1);
                end
            end
            inImp  = sum(abs(W1), 2);     % total |weight| leaving each input
            hidImp = abs(W2);             % |weight| from each hidden node to output
        else
            inImp  = abs(W2);
            hidImp = zeros(0, 1);
        end
        m2 = max(abs(W2));
        for k2 = 1:numel(W2)
            styleEdge(net.e2(k2), net.c2(k2), W2(k2), m2);
        end

        % Fill relative to the largest node in the layer (strongest = full)
        inFill  = inImp  / max(max(inImp),  eps);
        hidFill = hidImp / max(max([hidImp; 0]), eps);
        fr = [inFill; hidFill; acc/100];
        for k2 = 1:numel(fr)
            [xf, yf] = circleFill(net.cx(k2), net.cy(k2), net.r, fr(k2));
            set(net.fill(k2), 'XData', xf, 'YData', yf);
        end

        % Labels: true share of the layer total (adds to 100% per layer)
        inShare  = 100 * inImp  / max(sum(inImp),  eps);
        hidShare = 100 * hidImp / max(sum(hidImp), eps);
    end

% Weight band: pale blue/red, width = |w| relative to the layer's largest;
% the signal core inside it is a little under half as wide
    function styleEdge(hBand, hCore, w, m)
        if w >= 0, c = [0.15 0.4 0.85]; else, c = [0.85 0.2 0.2]; end
        lw = 0.3 + 5*abs(w)/max(m, eps);
        set(hBand, 'Color', 0.4*c + 0.6, 'LineWidth', lw);     % 60% toward white
        set(hCore, 'LineWidth', max(0.75, 0.4*lw));
    end

% Core lines: colour = sign of the signal, opacity = |signal| relative to
% the largest signal in that layer (weak signals fade out)
    function colorCores(h, sig)
        mS = max(abs(sig(:)));
        for q = 1:numel(h)
            if sig(q) >= 0, c = [0.05 0.25 0.85]; else, c = [0.85 0.05 0.05]; end
            set(h(q), 'Color', [c, abs(sig(q))/max(mS, eps)]);
        end
    end

% Signed number with 2 significant digits for LaTeX math; tiny values in
% scientific form (deltas can be 1e-7 once a student is learned)
    function str = latexNum(v)
        if v ~= 0 && abs(v) < 1e-3
            ex = floor(log10(abs(v)));
            str = sprintf('{%+.1f}\\times 10^{%d}', v/10^ex, ex);
        else
            str = sprintf('{%+.2g}', v);
        end
    end

% Ring colour for an activation a in [-1, 1]: white blended toward blue
% (a > 0) or red (a < 0) by |a|
    function c = actColor(a)
        if a >= 0, base = [0.1 0.35 0.9]; else, base = [0.9 0.15 0.15]; end
        c = 1 - min(abs(a), 1)*(1 - base);
    end

% Part of a circle filled from the bottom so that the filled AREA is the
% fraction f of the disc. The filled part is a circular segment with
% central angle th, whose area fraction is (th - sin th)/(2 pi); th is
% found by bisection (the function increases from 0 to 1 on [0, 2 pi]).
    function [xc, yc] = circleFill(cx, cy, r, f)
        f = min(max(f, 0), 1);
        lo = 0;  hi = 2*pi;
        for it = 1:40
            th = (lo + hi)/2;
            if (th - sin(th))/(2*pi) < f, lo = th; else, hi = th; end
        end
        th = (lo + hi)/2;
        t = linspace(3*pi/2 - th/2, 3*pi/2 + th/2, 60);   % arc through the bottom
        xc = cx + r*cos(t);
        yc = cy + r*sin(t);
    end

% Either toggle button: read both and redraw
    function toggleLayers(~, ~)
        showDetails = logical(btnDetails.Value);
        showWeights = logical(btnWeights.Value);
        applyLayers()
        redraw(curEp)
    end

% Show/hide the optional layers, rebuild the legends and the key
    function applyLayers()
        dv = onoff(showDetails);
        set([net.g1up net.g1dn net.g2up net.g2dn], 'Visible', dv);
        set([net.txtDH(:); net.txtDOut], 'Visible', dv);
        set([hG1 hG1d hG2 hG2d hLR hLRd hStep], 'Visible', dv);
        axL.YAxis(2).Visible = dv;
        set(net.fill, 'Visible', onoff(showWeights));

        if showDetails
            if H > 0
                legend(axL, [hL hG1 hG2 hLR], {'loss', 'push on first-layer weights', ...
                    'push on last-layer weights', 'step size (learning rate)'}, ...
                    'Location', 'northeast', 'FontSize', fontSize - 3, 'AutoUpdate', 'off');
            else
                legend(axL, [hL hG2 hLR], {'loss', 'push on the weights', 'step size (learning rate)'}, ...
                    'Location', 'northeast', 'FontSize', fontSize - 3, 'AutoUpdate', 'off');
            end
            hLeg = [hP0 hP hNow hStar hStep];
            legStr = {'start', 'path so far', 'now', 'end of training', 'next step (magnified)'};
        else
            legend(axL, 'off');
            hLeg = [hP0 hP hNow hStar];
            legStr = {'start', 'path so far', 'now', 'end of training'};
        end
        legend(axP, hLeg, legStr, 'Location', 'southeast', 'FontSize', fontSize - 3, ...
            'AutoUpdate', 'off');

        key = {'Band $=$ a weight: thicker $=$ bigger, blue $= +$, red $= -$.', ...
               'Bright line $=$ what this student sends along it; ring $=$ how strongly a node fires.'};
        if showWeights
            key{end+1} = 'Node fill $=$ total weight out of a node (biggest is full); \% $=$ share of its layer.';
        end
        if showDetails
            key{end+1} = 'Magenta: triangle $=$ which way each weight moves next (bigger $=$ harder push);';
            key{end+1} = 'magenta numbers ($\leftarrow$) $=$ error sent back from the guess (backpropagation).';
        end
        set(net.key, 'String', key);
    end

% Percent chance with sensible rounding (never "100%" or "0%" for a guess)
    function str = pctStr(p)
        v = 100*p;
        if v > 99.5 && v < 100
            str = '$>$99\%';
        elseif v < 0.5 && v > 0
            str = '$<$1\%';
        else
            str = sprintf('%.0f\\%%', v);
        end
    end

%% Main Draw update function.
    function updatePlot(~, ~)
        redraw(app.getValue(epochSlider))
    end

    function redraw(ep)
        ep = min(max(round(ep), 0), epochsMax);
        curEp = ep;
        kk  = ep + 1;                          % column of state ep
        [W1k, b1k, W2k, b2k] = unpackTheta(Theta(:, kk));

        % ---- Students ----
        [pk, A1k] = forward(X, W1k, b1k, W2k, b2k);
        wrong = (pk >= 0.5) ~= y;
        set(hX,  'XData', examAvg(wrong), 'YData', courseAvg(wrong));
        title(axS, {'Students (green passed, red failed)', ...
            sprintf('step %d: network wrong on %d of %d (x)', ep, sum(wrong), N)});

        % ---- Loss and accuracy so far ----
        set(hL,  'XData', epochs(1:kk), 'YData', lossHist(1:kk));
        set(hLd, 'XData', ep, 'YData', lossHist(kk));
        set(hG2d, 'XData', ep, 'YData', gNorm2(kk));
        if H > 0, set(hG1d, 'XData', ep, 'YData', gNorm1(kk)); end
        set(hLRd, 'XData', ep, 'YData', lrHist(kk));
        title(axL, {'How wrong the network is (loss)', ...
            sprintf('now %.2g; step size now %.2g', lossHist(kk), lrHist(kk))});
        set(hA,  'XData', epochs(1:kk), 'YData', accHist(1:kk));
        set(hAd, 'XData', ep, 'YData', accHist(kk));
        title(axA, {'Students guessed right (accuracy)', sprintf('now %.0f\\%%', accHist(kk))});

        % ---- Path on the PCA plane so far ----
        set(hP,   'XData', aPath(1:kk), 'YData', bPath(1:kk));
        set(hNow, 'XData', aPath(kk),   'YData', bPath(kk));
        % Next step -lr*grad L projected on the plane, magnified so it is visible
        stepLen = hypot(stepA(kk), stepB(kk)) / diff(ga([1 end]));   % as a fraction of the plane width
        sc = arrowScale;
        if stepLen > 0
            sc = min(max(arrowScale, arrowLen(1)/stepLen), arrowLen(2)/stepLen);
        end
        set(hStep, 'XData', aPath(kk), 'YData', bPath(kk), ...
            'UData', sc*stepA(kk), 'VData', sc*stepB(kk));
        if showDetails
            line2 = sprintf('arrow $=$ next step (magnified %.0f times)', sc);
        else
            line2 = sprintf('dark $=$ low loss (flat slice, all %d weights)', nParams);
        end
        title(axP, {'Loss landscape and the weights'' path', line2});

        % ---- Network ----
        updateNet(W1k, W2k, accHist(kk));
        % Training gradient on the edges (averaged over all students)
        [dW1k, ~, dW2k] = unpackTheta(Grad(:, kk));
        styleGrads(net.g1up, net.g1dn, net.g1x, net.g1y, dW1k);
        styleGrads(net.g2up, net.g2dn, net.g2x, net.g2y, dW2k);
        curW1 = W1k;  curb1 = b1k;  curW2 = W2k;  curb2 = b2k;  curAcc = accHist(kk);
        drawStudent();
    end

% Student slider moved
    function updateStudent(~, ~)
        drawStudent();
    end

% Click in the student plot: select the nearest student, measured in
% normalized axis units so both axes count equally
    function pickStudent(~, ~)
        cp = axS.CurrentPoint;
        xl = axS.XLim;  yl = axS.YLim;
        d2 = ((examAvg - cp(1,1))/diff(xl)).^2 + ((courseAvg - cp(1,2))/diff(yl)).^2;
        [~, iBest] = min(d2);
        studentSlider.Value = iBest;     % label follows the value
        drawStudent();
    end

% Forward pass of the selected student through the network at the shown
% epoch: only text, ring colours and the highlight marker change
    function drawStudent()
        i  = app.getValue(studentSlider);
        xi = X(i, :);
        [pi1, a1] = forward(xi, curW1, curb1, curW2, curb2);

        set(hSel, 'XData', examAvg(i), 'YData', courseAvg(i));

        for j = 1:net.nIn
            str = {sprintf('%s: %.0f', net.names{j}, S(i, j))};
            if showWeights, str{end+1} = sprintf('%.0f\\%% of weight', inShare(j)); end %#ok<AGROW>
            if showDetails, str{end+1} = sprintf('(${%+.1f}$ sd from avg)', xi(j)); end %#ok<AGROW>
            set(net.txtIn(j), 'String', str);
        end
        for j = 1:H
            set(net.ring(j), 'Color', actColor(a1(j)));
            str = sprintf('fires ${%+.2f}$', a1(j));
            if showWeights, str = [str sprintf(', %.0f\\%%', hidShare(j))]; end %#ok<AGROW>
            set(net.txtH(j), 'String', str);
        end
        % Signals along the edges: x_i W1(i,j) into the hidden layer,
        % a_j W2(j) into the output (x_i W2(i) when there is no hidden layer)
        if H > 0
            colorCores(net.c1, xi(:) .* curW1);
            colorCores(net.c2, a1(:) .* curW2);
        else
            colorCores(net.c2, xi(:) .* curW2);
        end
        set(net.ring(H + 1), 'Color', cmapS(1 + round(pi1*(size(cmapS, 1) - 1)), :));

        % Backward pass for this student: delta_out = p - y, then the
        % chain rule through W2 and tanh gives each hidden delta
        dOut = pi1 - y(i);
        set(net.txtDOut, 'String', ['$\leftarrow ' latexNum(dOut) '$']);   % error sent back
        for j = 1:H
            dHid = dOut * curW2(j) * (1 - a1(j)^2);
            set(net.txtDH(j), 'String', ['$\leftarrow ' latexNum(dHid) '$']);   % error sent back
        end

        lbl = {'FAIL', 'PASS'};
        predStr = lbl{1 + (pi1 >= 0.5)};
        trueStr = lbl{1 + y(i)};
        if strcmp(predStr, trueStr), mark = '(right)'; else, mark = '(\textbf{wrong})'; end
        str = {[pctStr(pi1) ' chance'], 'to pass', ...
               sprintf('Guess: %s', predStr), sprintf('Actually: %s %s', trueStr, mark)};
        if showWeights, str{end+1} = sprintf('fill: %.0f\\%% right overall', curAcc); end
        set(net.txtOut, 'String', str);
    end
end
