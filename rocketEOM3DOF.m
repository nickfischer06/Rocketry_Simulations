function dydt = rocketEOM3DOF(t,y,params)


x = y(1); z = y(2); vx = y(3); vz = y(4); theta = y(5); q = y(6); mp = max(y(7),0);

g = 9.80665;
[rho,~,~,~] = rocketAtmosphere(max(z,0));

Thrust = interp1(params.motor.time, params.motor.thrust, t, 'linear', 0);
m = params.mDry + mp;

%Center of gravity shift as propellant burns
Xcg = (params.mDry*params.XcgDry + mp*params.XcgMotor)/m;

V = hypot(vx,vz);
if V > 0.5
    velAngle = atan2(vx,vz);
else
    velAngle = theta;
end
alpha = theta - velAngle;

qdyn = 0.5*rho*V^2;
onRail = (z < params.railLength);

if onRail
    tvcCmd = 0;
    canardCmd = 0;
else
    thetaCmd = 0; %target: fly straight up. Replace with thetaCmd(t) if I make one.
    
    tvcCmd = -params.Kp_tvc*(theta-thetaCmd)-params.Kd_tvc*q;
    tvcCmd = max(min(tvcCmd, params.tvcLimit), -params.tvcLimit);
    
    canardCmd = -params.Kp_canard*alpha - params.Kd_canard*q;
    canardCmd = max(min(canardCmd, params.canardLimit), -params.canardLimit);
end

%Thrust (world frame), gimabled by tvcCmd relative to body axis
Fx_thrust = Thrust*sin(theta+tvcCmd);
Fz_thrust = Thrust*cos(theta+tvcCmd);
M_tvc = -Thrust*sin(tvcCmd)*(params.Xnozzle - Xcg);

%Aerodynamic normal force & pitching moment (Barrowman CP/CNalpha
if onRail
    N_aero = 0; M_aero = 0;
else
    N_aero = qdyn*params.Sref*params.CNalpha_total*alpha;
    M_aero = -N_aero*(params.Xcp - Xcg);
end
Fx_aero = N_aero*cos(theta);
Fz_aero = -N_aero*sin(theta);

%Canard control moment
if onRail
    M_canard = 0;
else
    N_canard = qdyn*params.Sref*params.CNalpha_canard*canardCmd;
    M_canard = N_canard*(Xcg - params.Xcanard);
end

%Drag: airframe CD during ascent, parachute CD/area during descent
descending = (vz < 0) && (mp <= 0);
if descending
    CD_eff = params.CD_parachute;
    Sref_eff = params.Area_parachute;
else
    CD_eff = params.CD_ascent;
    Sref_eff = params.Sref;
end
Fdrag = 0.5*rho*V^2*CD_eff*Sref_eff;
if V > 0.01
    Fx_drag = -Fdrag*(vx/V);
    Fz_drag = -Fdrag*(vz/V);
else
    Fx_drag = 0; Fz_drag = 0;
end

ax = (Fx_thrust+Fx_aero+Fx_drag)/m;
az = (Fz_thrust+Fz_aero+Fz_drag)/m;

if onRail
    thetadot = 0;
    qdot = 0;
else
    thetadot = 1;
    qdot = (M_aero+M_canard+M_tvc)/params.Iyy;
end
if t <= params.motor.burnTime_s
    mdot = -(params.motor.propMass_g/1000)/params.motor.burnTime_s;
else
    mdot = 0;
end

dydt = [vx; vz; ax; az; thetadot; qdot; mdot];
end
