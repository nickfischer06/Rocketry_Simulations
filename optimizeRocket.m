%optimizeRocket
%Main driver: multi-objective (altitude vs. stability) rocket geometry
%optimization, mixed-integer (discrete nose shape, fin count, and motor
%choice; continuous everything else).

%Requires: Global Optimization Toolbox (gamultiobj), base MATLAB (ode45).
%Simulink is optional -- see buildSimulinkModel.m

clear; clc;
addpath(pwd);

motors = motorDatabase();
targetStabilityMargin = 1.5; %common range is 1-2

nVars = 10;
%Order: [noseType, Lnose, Dbody, Lbody, finN, Cr, Ct, s, sweep, motorIdx]
lb = [1, 0.05, 0.02, 0.15, 3, 0.03, 0.01, 0.02, 0.00, 1];
ub = [5, 0.30, 0.10, 0.60, 4, 0.15, 0.08, 0.10, 0.10, numel(motors)];
IntCon = [1 5 10]; %nose shape choice, fin count, motor are discrete

opts = optimoptions('gamultiobj', ...
    'PopulationSize', 80, ...
    'MaxGenerations', 60, ...
    'Display', 'iter', ...
    'UseParallel', false);
objfun = @(x) objectiveFunction(x, motors, targetStabilityMargin);
nonlcon = @(x) nonlconStability(x, motors, targetStabilityMargin);

[x_pareto, fval_pareto] = gamultiobj(objfun, nVars, [],[],[],[], lb, ub, nonlcon, IntCon, opts);

%Plot the Pareto front
apogee = -fval_pareto(:,1);
marginErr = fval_pareto(:,2);

figure;
scatter(apogee, marginErr, 40, 'filled');
xlabel('Apogee (m)');
ylabel('Stability margin - target (calibers)');
title('Pareto Front: Altitude vs. Stability');
grid on;

%Pick the best normalized trade-off design
norm_a = (apogee - min(apogee))/ (max(apogee) - min(apogee) + eps);
norm_m = (marginErr - min(marginErr)) / (max(marginErr) - min(marginErr) + eps);
dist = sqrt((1-norm_a).^2 + norm_m.^2);
[~, bestIdx] = min(dist);

bestDesign = x_pareto(bestIdx,:);

fprintf('\n Selected Design');
noseTypes = {'conic','ogive','parabolic','powerseries','vonkarman'};
fprintf('Nose type: %s, Nose length: %.3f m\n', noseTypes{round(bestDesign(1))}, bestDesign(2));
fprintf('Body diameter: %.3f m, Body length: %.3f m\n', bestDesign(3), bestDesign(4));
fprintf('Fins: %d, Root: %.3f m, Tip: %.3f m, Span: %.3f m, Sweep: %.3f m\n', ...
    round(bestDesign(5)), bestDesign(6), bestDesign(7), bestDesign(8), bestDesign(9));
fprintf('Motor: %s\n', motors(round(bestDesign(10))).name);
fprintf('Predicted apogee: %.1f m, |margin error|: %.2f cal\n', apogee(bestIdx), marginErr(bestIdx));

save('rocketOptimizationResults.mat','x_pareto','fval_pareto','bestDesign','motors');

%% Export geometry to CAD ready spreadsheet
exportToCAD(bestDesign, motors, 'rocketDesignExport.xlsx');

%If you wish to explore other points on the Pareto front
%index x_pareto directly, e.g.: exportToCAD(x_pareto(5,:), motors,
%'NAME_of_SHEET.xlsx');