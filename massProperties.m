function [totalMass, CG] = massProperties(masses, cgLocations)

%massProperties returns total mass (kg) and overall CG location (meters
%from the tip)

totalMass = sum(masses);
CG = sum(masses(:).*cgLocations(:))/totalMass;
end