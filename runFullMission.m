%%runFullMission.m
%Run this AFTER optimizeRocket.m has produced best design and motors.

load('rocketOptimizationResults.mat', 'bestDesign', 'motors');

params = deriveFlightParams(bestDesign, motors);
results = trajectorySim3DOF(params);

fprintf('Apogee: %.1f m\n', results.apogee);
fprintf('Max velocity: %.1f m/s\n', results.maxVelocity);
fprintf('Landing downrange: %.1f m at t=%.1f s\n', results.landingDownRange, results.landingTime);

plotFlightData(results);
animateFlight(results, params);