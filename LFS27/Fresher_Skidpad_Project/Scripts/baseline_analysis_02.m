% FOLLOW stage: run startup_training first, then this script.
out = sim('vdynblksskidpad');
logs = out.logsout; % Dataset of signals selected for logging.
speed = logs.get('xdot_mph').Values; % speed in miles per hour
yaw = logs.get('<r>').Values;       % yaw rate in rad/s from body bus
latG = logs.get('<ay>').Values;      % lateral acceleration in g units
steer = logs.get('steer_deg').Values; % steering angle in degrees
laps = logs.get('TrainingLapTimes').Values;
fprintf('Final lap-time vector (s): %s\n',mat2str(laps.Data(:,end),4));
figure;
plot(speed.Time,speed.Data); grid on;
title('Baseline speed'); xlabel('Time (s)'); ylabel('Speed (mph)');
figure;
plot(steer.Time,steer.Data); grid on;
title('Baseline steering'); xlabel('Time (s)'); ylabel('Steering (deg)');
figure;
plot(yaw.Time,yaw.Data); grid on;
title('Baseline yaw rate'); xlabel('Time (s)'); ylabel('Yaw rate (rad/s)');
% TODO: plot latG against time, labelled lateral acceleration (g).
% TODO: identify which sections are entry, clockwise laps, transition,
% counterclockwise laps, exit and braking.
