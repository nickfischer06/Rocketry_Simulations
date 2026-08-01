function plotFlightData(results)
%Multi-panel chart of flight; altitude, ground track, speed, pitch angle,
%propellant mass, pitch rate.

figure('Name','Flight Data','Position',[100 100 900 700]);

subplot(3,2,1);
plot(results.t, results.z); grid on;
xlabel('Time (s)'); ylabel('Altitude (m)'); title('Altitude vs Time');

subplot(3,2,2);
plot(results.x, results.z); grid on; axis equal;
xlabel('Downrange (m)'); ylabel('Altitude (m)'); title('Trajectory Profile');

subplot(3,2,3);
V = hypot(results.vx, results.vz);
plot(results.t, V); grid on;
xlabel('Time (s)'); ylabel('Speed (m/s)'); title('Speed vs Time');

subplot(3,2,4);
plot(results.t, rad2deg(results.theta)); grid on;
xlabel('Time (s)'); ylabel('Pitch angle (deg)'); title('Pitch Angle vs Time');

subplot(3,2,5);
plot(results.t, results.mp*1000); grid on;
xlabel('Time (s)'); ylabel('Propellant remaining (g)'); title('Propellant Mass vs Time');

subplot(3,2,6);
plot(results.t, rad2deg(results.q)); grid on;
xlabel('Time (s)'); ylabel('Pitch rate (deg/s)'); title('Pitch Rate vs Time');

sgtitle(sprintf('Apogee: %.1f m at t=%.2f s | Landing downrange: %.1f m at t=%.2f s', ...
    results.apogee, results.apogeeTime, results.landingDownRange, results.landingTime));
end


