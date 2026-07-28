function [CP, marginCal, CNalpha_total] = stabilityAnalysis(Xn, CNalpha_nose, Xf, CNalpha_fins, CG, bodyDiameter)

%Combining nose and fin contributions into a overall center of pressure,
%and computes the stability margin in calibers (body diameters between CP
%and CG).

%Rule of thumb: 1-2 calibers is typically stable and reccomended;
%less than 1 is marginal/unstable, and much more than 2-3 makes rocket
%unstable increasing drag/mass to no benefit.

CNalpha_total = CNalpha_nose + CNalpha_fins;

% Ensure CNalpha_total is not zero to avoid division by zero
if CNalpha_total == 0
    error('Total aerodynamic stability derivative (CNalpha_total) cannot be zero.');
end

CP = (CNalpha_nose*Xn + CNalpha_fins*Xf)/CNalpha_total;
marginCal = (CP - CG)/bodyDiameter;
end
