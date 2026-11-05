% INVESTIGATE/DECIDE stage. Build your own analysis from the known baseline.
% Engineering question:How does gearing change acceleration behaviour?
% Independent variable and units: Gear cmd
% Dependent metric and units: Motor Spd (rpm) and Acceleration
% Controlled variables:Velocity, reference path
% Plausible range and source: Limit to using 6th gear when changing
% direction to the anticlockwise laps.
% Model limitation: 
% How you will sanity-check the result:
% What real-car data would help validate the decision:Driveability, Effect
% on the gearbox -> subsequent type of downshift and upshift. Boost
% pressure within the ICE.


%% Baseline run results
t = tiledlayout(2,2);

% Plot speed
nexttile
speedSignal = out.logsout.get('xdot_mph');
speed = speedSignal.Values;
speed.Time;
speed.Data;
plot(speed.Time, speed.Data)
xlabel('Time (s)')
ylabel('Speed (mph)')
title('Vehicle speed during skidpad')
grid on

% plotting gears
nexttile
gear_structure = out.logsout.get("GearCmd");
Gear = gear_structure.Values;
Gear.Time;
Gear.Data;
plot(Gear.Time, Gear.Data)
xlabel('Time (s)')
ylabel('Gears')
ylim([1 8])
title('Gears of the car during skidpad')
grid on

% plotting acceleration
nexttile
Accxyz_structure = out.logsout.get("Accxyz");
Accxyz = Accxyz_structure.Values;
Accxyz.Time;
Accxyz.Data;
plot(Accxyz.Time, Accxyz.Data)
xlabel('Time (s)')
ylabel('Acceleration (g)')
title('Acceleration of the car in the x,y,z direction during skidpad')
grid on

% plotting engine speed
nexttile
EngineSpeed = out.logsout.get("<MtrSpd>").Values;
plot(EngineSpeed.Time, EngineSpeed.Data)
xlabel('Time (s)')
ylabel('Motor Speed (rpm)')
title('Motor speed during skidpad')
grid on