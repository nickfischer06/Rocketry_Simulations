function motors = Motordatabase()

motors = struct('name',{},'diameter_mm',{},'length_mm',{},'totalMass_g',{}, ...
    'propMass_g',{},'burnTime_s',{},'totalImpulse_Ns',{},'time',{},'thrust',{});

%Low power motors (13-18mm)
motors(end+1) = makeMotor('Estes A8'  ,13,45,16.2,3.1,0.5,2.5,[0 0.1 0.2 0.3 0.5], [0 9 12 8 0]);
motors(end+1) = makeMotor('Estes C6' ,18,70,25.6,10.7,1.86,8.8 ,[0 0.15 0.3 0.5 0.8 1.86] ,[0 14 12 6  5  0]);
motors(end+1) = makeMotor('Estes D12' ,24,70,38.6,17.0,1.65,16.7,[0 0.2  0.4 0.6 1.0 1.65] ,[0 30 24 18 15 0]);

%Mid power (24-29mm)
motors(end+1) = makeMotor('AeroTech E15',24, 95, 50, 24,1.6,25,[0 0.2  0.5 0.9 1.3 1.6],[0 22 18 16 12 0]);
motors(end+1) = makeMotor('AeroTech F32',29,124, 90, 45,1.4,45,[0 0.15 0.4 0.8 1.1 1.4],[0 45 38 34 25 0]);
motors(end+1) = makeMotor('AeroTech G80',29,124,116, 60,1.8,80,[0 0.2  0.6 1.1 1.5 1.8],[0 90 80 70 55 0]);

%High power (38mm+) 
motors(end+1) = makeMotor('AeroTech H128',38,197,215,120,1.9,175,[0 0.25 0.7 1.3 1.7 1.9],[0 150 128 110 90  0]);
motors(end+1) = makeMotor('AeroTech I195',38,222,315,175,2.2,290,[0 0.3  0.9 1.5 1.9 2.2],[0 220 195 170 140 0]);
motors(end+1) = makeMotor('AeroTech J350',54,235,650,340,2.4,570,[0 0.3  0.9 1.6 2.0 2.4],[0 400 350 320 250 0]);

%Add as many motors as desired!
end

function m = makeMotor(name,d,L,mtot,mprop,tb,Itot,t,F)
    m.name = name;
    m.diameter_mm = d;
    m.length_mm = L;
    m.totalMass_g = mtot;
    m.propMass_g = mprop;
    m.burnTime_s = tb;
    m.totalImpulse_Ns = Itot;
    m.time = t;
    m.thrust = F;
end