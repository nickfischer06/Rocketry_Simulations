function results = trajectorySim3DOF(params)
%Integrates rocket EOMs from liftof through apogee to landing

y0 = [0;0;0;0;params.thetaRail;0;params.motor.propMass_g/1000];
opts = odeset('Events',@landingEvent,'RelTol',1e-7,'AbsTol',1e-9,'MaxStep',0.02);
tspan = [0, params.motor.burnTime_s + 120];

[t,y,te,ye] = ode45(@(t,y) rocketEOM3DOF(t,y,params), tspan, y0, opts);

results.t = t; results.x = y(:,1); results.z = y(:,2);
results.vx = y(:,3); results.vz = y(:,4);
results.theta = y(:,5); results.q = y(:,6); results.mp = y(:,7);

[apogee,idx] = max(y(:,2));
results.apogee = apogee;
results.apogeeTime = t(idx);
results.maxVelocity = max(hypot(y(:,3),y(:,4)));

if ~isempty(te)
    results.landingTime = te(end);
    results.landingDownRange= ye(end,1);
else
    results.landingTime = t(end);
    results.landingDownRange = y(end,1);
end
end

function [value,isterminal,direction] = landingEvent(t,y)
if t < 1.0
    value = 1; isterminal = 0; direction = 0;
else
    value = y(2);
    isterminal = 1;
    direction = -1;
end
end
