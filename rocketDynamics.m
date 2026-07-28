function dydt = rocketDynamics(t,y,motor,mDry,CD,Sref)
%1-DOF vertical ascent equations of motion.
% y = [velocity;altitude;propellant mass remaining]

%models thrust through interpolation of motor's time/thrust curve, drag,
%gravity, and linear propellant mass deplition over the burn. Intended
%integration over burnout + apogee phase -- see trajectorySim.m.

v = y(1);
h = y(2);
mp = max(y(3),0);

g = 9.80665;
[rho,~,~,~] = rocketAtmosphere(h);

Thrust = interp1(motor.time, motor.thrust, t, 'linear', 0);
m = mDry + mp;
D = 0.5*rho*v^2*CD*Sref;

dv = (Thrust - D - m*g)/m;
dh = v;

if t <= motor.burnTime_s
    mdot = -(motor.propMass_g/1000)/motor.burnTime_s;
else
    mdot = 0;
end

dydt = [dv;dh;mdot];
end
