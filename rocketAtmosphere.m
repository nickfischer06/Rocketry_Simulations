function [rho,P,T,a] = rocketAtmosphere(h)

% This script takes the Simple International Standard Atmosphere
% troposphere model, and returns air density (kg/m^3), pressure (Pa),
% temperature (K), and the speed of sound (m/s) at a geometric altitude
% input at h (m). This is valid for a launch altitude between [0, 11000] m.
% This should be a good enough range for model rocket flights.

T0 = 288.15; %K, sea level standard temperature
P0 = 101325; %Pa, sea level standard pressure
L = 0.0065; %K/m, temperature lapse rate
R = 287.05; %J/(kg K), specific gas constant for air
g = 9.80665; %m/s^2

h = max(h,0);
T = T0 - L*h;
P = P0*(T/T0)^(g/(L*R));
rho = P/(R*T);
a = sqrt(1.4*R*T);
end
