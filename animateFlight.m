function animateFlight(results, params)
%Simple 2D animation

figure('Name','Flight Animation','Position',[150 150 700 700]);
axis equal; grid on; hold on;
xMax = max(abs(results.x))+5; zMax = results.apogee*1.15+5;
xlim([-xMax xMax]); ylim([0 zMax]);
xlabel('Downrange (m)'); ylabel('Altitude (m)');

bodyLen = params.Xnozzle;
rocketLine = plot(0,0,'b-','LineWidth',3);
chuteLine = plot(NaN,NaN,'r-','LineWidth',1.5);
trailLine = plot(NaN,NaN,'k:');

nSteps = numel(results.t);
skip = max(1,floor(nSteps/300));

for k = 1:skip:nSteps
    xk = results.x(k); zk = results.z(k); th = results.theta(k);

    dx = bodyLen/2*sin(th); dz = bodyLen/2*cos(th);
    set(rocketLine,'XData',[xk-dx, xk+dx],'YData',[zk-dz, zk+dz]);

    descending = (results.vz(k) < 0) && (results.mp(k) <= 0);
    if descending
        set(chuteLine,'XData',xk+[-2 0 2],'YData',zk+bodyLen/2+[3 6 3]);
    else
        set(chuteLine,'XData',NaN,'YData',NaN);
    end

    set(trailLine,'XData',results.x(1:k),'YData',results.z(1:k));
    title(sprintf('t = %.2f s, alt = %.1f m', results.t(k), zk));
    drawnow limitrate;
end
end