function motor = readEngFile(filename)
%This READENGFILE script is made to parse through standard RASP .eng motor
%file (which one can download from thrustcurve.org) into the same struct
%format used by motorDatabase.m. This way you can drop real motor data
%straight into the optimization software.

%Standard .eng header line format:
%  name  diameter(mm)  length(mm)  delays  propWeight(kg)  totalWeight(kg)  manufacturer
% followed by lines of: time(s)  thrust(N)

fid = fopen(filename, 'r');
if fid < 0
    error('readEngFile:fileNotFound','Can not open %s',filename);
end

motor = struct();
time = [];
thrust = [];
header_read = false;

while ~feof(fid)
    line = strtrim(fgetl(fid));
    if isempty(line) || startsWith(line,';')
        continue
    end
    if ~header_read
        tok = strsplit(line);
        motor.name = tok{1};
        motor.diameter_mm = str2double(tok{2});
        motor.length_mm = str2double(tok{3});
        motor.propMass_g = str2double(tok{5})*1000;
        motor.totalMass_g = str2double(tok{6})*1000;
        header_read = true;
        continue
    end
    tok = strsplit(line);
    if numel(tok) >= 2
        time(end+1) = str2double(tok{1});
        thrust(end+1) = str2double(tok{2});
    end
end
fclose(fid);

motor.time = [0, time];
motor.thrust = [0, thrust];
motor.burnTime_s = time(end);
motor.totalImpulse_Ns = trapz(motor.time, motor.thrust);
end

