function [Xf, CNalpha_fins, mass_fins, flutterVel, pts] = finGeometry(N,Cr,Ct,s,sweepLen,thickness,Xr,bodyRadius,density,matGshear,altitude_m)

%This finGeometry script calculates the aerodynamic center of pressure
%contribution from the fins. It also finds the vlutter velocity (estimate),
%mass and 2D outline points to import into CAD.

%N = number of fins
%Cr, Ct = root chord, tip chord (m)
%s = span (m)
%sweepLen = leading-edge sweep distance, root-LE to tip-LE, axial (m)
%thickness = fin thickness (m)
%Xr = axial distance from nose tip to fin root leading edge (m)
%bodyRadius = body tube radius at fin location (m)
%density = fin material density (kg/m^3)
%matGshear = fin material shear modulus (Pa)
%altitude_m = altitude for atmospheric pressure ratio in flutter calc

%Returned values:
%Xf = fin CP axial location from the nose tip (m)
%CNalpha_fins = fin normal force coefficient slope contribution
%mass_fins = total mass of all N fins (kg)
%flutterVel = estimated flutter onset velocity (m/s)
%pts = Nx2 outline points (chordwise, spanwise) of ONE fin for CAD.

Rs = bodyRadius;

%Barrowman fin normal force slope
CNalpha_fins = (1 + Rs/(s+Rs)) * (4*N*(s/(2*Rs))^2) / (1 + sqrt(1 + (2*sweepLen/(Cr+Ct))^2));

%Barrowman fin CP location (from fin root to leading edge)
Xb = sweepLen;
Xf_local = Xb*(Cr+2*Ct)/(3*(Cr+Ct)) + (1/6)*((Cr+Ct) - (Cr*Ct)/(Cr+Ct));
Xf = Xr + Xf_local;

%Mass calculations
area_per_fin = 0.5*(Cr+Ct)*s;
mass_fins = N *area_per_fin * thickness * density;

%Flutter velocity (NAR/Estes simplified emperical formula)
AR = s^2/area_per_fin;
epsTaper = Ct/Cr;
[~,P,~,a] = rocketAtmosphere(altitude_m);
pmsl = 101325;
tc = thickness/((Cr+Ct)/2); %Thickness to mean chord ratio

flutterVel = a*sqrt( matGshear / ( 1.337*AR^3*(P/pmsl)*(epsTaper+1)) / (tc^3*(AR+2)));

%Outline points
pts = [0 0; Cr 0; sweepLen+Ct s; sweepLen s; 0 0];
end
