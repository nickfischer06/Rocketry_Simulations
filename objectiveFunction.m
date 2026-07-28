function [F,violation] = objectiveFunction(x,motors,targetMargin)


noseTypes = {'conic','ogive','parabolic','powerseries','vonkarman'};
noseType = noseTypes{round(x(1))};

Lnose = x(2); Dbody = x(3); Lbody = x(4);
finN = round(x(5)); Cr = x(6); Ct = x(7); s = x(8); sweep = x(9);
motor=motors(round(x(10)));

R = Dbody/2;

%Edit parameters

%Nose
[~,~,Xn,noseVol] = noseCone(noseType,Lnose,R,0.5,150);
CNalpha_nose = 2; %Barrowman Result

%Fins (placed towards back of body -- design choice)
Xr = Lnose + 0.7*Lbody;
finThickness = 0.003; %3 mm, typical 3D printed fin thickness
matDensity = 1250; %kg/m^3, ~PLA/PETG printed part
matGshear = 2.0e9; %Pa, typical plastic printed part shear modulus
launchAltitude = 27.432; %m -- SET THIS TO LOCAL LAUNCH ALTITUDE

[Xf, CNalpha_fins, mass_fins, flutterVel] = finGeometry(finN,Cr,Ct,s,sweep,finThickness,Xr,R,matDensity,matGshear,launchAltitude);

%Mass & CG (approximations; see massProperties.m note)
wallThick = 0.0015; %1.5mm printed wall
shellDensity = 1250;
mass_nose = pi*R*Lnose*wallThick*shellDensity*1.2; %1.2 shape factor for tapered shell
mass_body = 2*pi*R*Lbody*wallThick*shellDensity;
avionicsRecoveryMass = 0.05; %kg, altimeter/parachute/wadding allowance

mDry = mass_nose + mass_body + mass_fins + avionicsRecoveryMass;

masses = [mass_nose, mass_body, mass_fins, motor.totalMass_g/1000];
cgLocs = [0.5*Lnose, Lnose + 0.5*Lbody, Xr + 0.3*Cr, Lnose+Lbody-motor.length_mm/2000];
[~,CG] = massProperties(masses, cgLocs);

%Stability
[~, marginCal, ~] = stabilityAnalysis(Xn,CNalpha_nose,Xf,CNalpha_fins,CG,Dbody);

%Drag and Trajectory
finArea = 0.5*(Cr+Ct)*s;
CD0 = aeroDrag(Lnose,Lbody,Dbody,finArea,finN,finThickness,50,launchAltitude);
Sref = pi*R^2;

res = trajectorySim(motor,mDry,CD0,Sref);

F1 = -res.apogee;
F2 = abs(marginCal - targetMargin);
F = [F1,F2];

%Penalty terms embedded into nonlinear constraint:
% -must be at least 1 caliber stable
% -fin flutter velocity must exceed rocket's max velocity with margin
stabilityViol = 1.0 - marginCal;
flutterViol = (res.maxVelocity*1.2 - flutterVel)/max(flutterVel,1);

%Thrust to weight ratio constraint ~ at least 5x liftoff weight.
avgThrust = motor.totalImpulse_Ns/motor.burnTime_s;
liftoffWeight = (mDry + motor.propMass_g/1000)*9.80665;
twr = avgThrust/liftoffWeight;
twrViol = 1 - twr/5;

violation = max([stabilityViol, flutterViol, twrViol]);
end