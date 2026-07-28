function exportToCAD(x, motors, filename)

%EXPORTtoCAD writes a chosen design vector's geometry to a multi-sheet
%.xlsx that you can import directly into CAD.
%   -NoseConeProfile: X,R points -> revolve around the X-axis or fit a spline
% through the points and revolve that.
%   -FinOutline: 2D (chord, span) points -> closed sketch, extrude by fin
%   thickness.
%   -BodyTube / Summary: key dimensions for simple extrudes/reference.

noseTypes = {'conic','ogive','parabolic','powerseries','vonkarman'};
noseType = noseTypes{round(x(1))};

Lnose = x(2); Dbody = x(3); Lbody = x(4); R = Dbody/2;
finN = round(x(5)); Cr = x(6); Ct = x(7); s = x(8); sweep = x(9);
motor = motors(round(x(10)));

[xn,rn,Xn,Vol] = noseCone(noseType,Lnose,R,0.5,150);

noseTable = table(xn(:), rn(:), zeros(numel(xn),1), 'VariableNames', {'X_m','R_m','Z_m'});

finPts = [0 0; Cr 0; sweep+Ct s; sweep s; 0 0];
finTable = table(finPts(:,1), finPts(:,2), 'VariableNames', {'Chord_m','Span_m'});

bodyTable = table(Dbody, Lbody, R, 'VariableNames',{'Diameter_m','Length_m','Radius_m'});

summaryTable = table({noseType}, Lnose, Dbody, Lbody, finN, Cr, Ct, s, sweep, {motor.name}, Xn, Vol, ...
    'VariableNames', {'NoseType','NoseLength_m','BodyDiameter_m','BodyLength_m' ...
    'FinCount','FinRootChord_m','FinTIpChrod_m','FinSpan_m','FinSweep_m','Motor','NoseCP_m','NoseVolume_m3'});

writetable(summaryTable, filename, 'Sheet','Summary');
writetable(noseTable, filename, 'Sheet','NoseConeProfile');
writetable(finTable, filename, 'Sheet','FinOutline');
writetable(bodyTable, filename, 'Sheet','BodyTube');

fprintf('Exported CAD-ready geometry to %s\n', filename);
fprintf('  - NoseConeProfile sheet: revolve X,R points about the X-axis\n');
fprintf('  - FinOutline sheet: sketch as a closed spline, extrude by fin thickness\n');
end