function results = trajectorySim(motor,mDry,CD,Sref)

%Integrates ascent from rocketDynamics.m from liftoff to apogee using ode45
%with event function that stops when vertical velocity crosses zero.

y0 = [0;0;motor.propMass_g/1000];
opts = odeset('Events',@apogeeEvent,"RelTol",1e-6,'AbsTol',1e-9);
tspan = [0,motor.burnTime_s + 60];

[t,y,te,ye] = ode45(@(t,y) rocketDynamics(t,y,motor,mDry,CD,Sref),tspan,y0,opts);

results.t = t;
results.v = y(:,1);
results.h = y(:,2);
results.mp = y(:,3);

if ~isempty(te)
    results.apogee = ye(1,2);
    results.apogeeTime = te(1);
else
    [results.apogee, idx] = max(y(:,2));
    results.apogeeTime = t(idx);
end
results.maxVelocity = max(y(:,1));
end

function [value,isterminal,direction] = apogeeEvent(t,y)
%Ignoring the first 0.05s where thrust curves often start at 0N will allow
%for apogee results to remain accurate instead of triggering at liftoff due
%to a breif negatvie blip in velocity.
if t<0.05
    value = 1; %non-zero so zero crossing doesn't trigger.
    isterminal = 0;
    direction = 0;
else
    value = y(1); %vertical velocity
    isterminal = 1; %stop integration
    direction = -1; %only trigger when crossing zero going downward (apogee, not liftoff)
end
end
