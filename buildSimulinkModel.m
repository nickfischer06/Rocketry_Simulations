function buildSimulinkModel(modelName)

if nargin <1, modelName = 'rocketTrajectorySim'; end
if bdIsLoaded(modelName), close_system(modelName,0); end
new_system(modelName);
open_system(modelName);

% Parameters (edit these, or expose via model workspace/mask)
assignin('base','CD0',0.45);
assignin('base','Sref',pi*0.025^2);
assignin('base','mDry',0.5);
assignin('base','g',9.80665);
assignin('base','rho0',1.225);
assignin('base','H',8500);
assignin('base','motorTime',[0 0.2 0.5 0.9 1.3 1.6]);
assignin('base','motorThrust',[0 22 18 16 12 0]);
assignin('base','propMass',0.024);
assignin('base','burnTime',1.6);

pos = @(x,y,w,h) [x y x+w y+h];

add_block('simulink/Sources/Clock',[modelName '/Clock'],'Position',pos(20,20,30,30));
add_block('simulink/Lookup Tables/1-D Lookup Table',[modelName '/ThrustLookup'], ...
    'Position',pos(100,20,80,30),'Table','motorThrust','BreakpointsForDimension1','motorTime');
add_block('simulink/Sources/Constant',[modelName '/GConst'], ...
    'Position',pos(150,190,30,30),'Value','g');
add_block('simulink/Math Operations/Divide',[modelName '/DivMass'], ...
    'Position',pos(180,120,30,30));
add_block('simulink/Math Operations/Sum',[modelName, '/AccelSum'], ...
    'Position',pos(310,120,30,60),'Inputs','+--');
add_block('simulink/Continuous/Integrator',[modelName '/VelIntegrator'], ...
    'Position',pos(400,150,60,30));
add_block('simulink/Continuous/Integrator',[modelName '/AltIntegrator'], ...
    'Position',pos(500,150,60,30));
add_block('simulink/User-Defined Functions/Fcn',[modelName '/RhoFcn'], ...
    'Position',pos(520,220,110,30),'Expr','0.5*u(1)*u(2)*abs(u(2))*CD0*Sref'); %u(1)=rho, u(2)=v
add_block('simulink/Sinks/To Workspace',[modelName '/VelOut'], ...
    'Position',pos(600,150,80,30),'VariableName','v_out');
add_block('simulink/Sinks/To Workspace',[modelName '/AltOut'], ...
    'Position',pos(600,250,80,30),'VariableName','h_out');
add_block('simulink/Sinks/Scope',[modelName '/AltitudeScope'], ...
    'Position',pos(600,320,60,30));

try
    add_line(modelName,'Clock/1','ThrustLookup/1','autorouting','on');
    add_line(modelName,'Clock/1','MassFcn/1','autorouting','on');
    add_line(modelName,'ThrustLookup/1','DivMass/1','autorouting','on');
    add_line(modelName,'MassFcn/1','DivMass/2','autorouting','on');
    add_line(modelName,'MassFcn/1','GravityForce/2','autorouting','on');
    add_line(modelName,'GConst/1','GravityForce/1','autorouting','on');
    add_line(modelName,'AltIntegrator/1','RhoFcn/1','autorouting','on');
    add_line(modelName,'RhoFcn/1','DragFcn/1','autorouting','on');
    add_line(modelName,'VelIntegrator/1','DragFcn/2','autorouting','on');
    add_line(modelName,'DivMass/1','AccelSum/1','autorouting','on');
    add_line(modelName,'DragFcn/1','AccelSum/2','autorouting','on');
    add_line(modelName,'GravityForce/1','AccelSum/3','autorouting','on');
    add_line(modelName,'AccelSum/1','VelIntegrator/1','autorouting','on');
    add_line(modelName,'VelIntegrator/1','AltIntegrator/1','autorouting','on');
    add_line(modelName,'VelIntegrator/1','VelOut/1','autorouting','on');
    add_line(modelName,'AltIntegrator/1','AltOut/1','autorouting','on');
    add_line(modelName,'AltIntegrator/1','AltitudeScope/1','autorouting','on');
catch ME
    waring('buildSimulinkModel:wiring', ...
        'Some connections may nee manual adjustment on the canvas: %s, ME.message');
end

saye_system(modelName, fullfile(pwd,[modelName '.slx']));
fprintf('Simulink model saved: %s.slx\n', modelName);
end
