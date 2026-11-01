%% Plot speed 
speedSignal = out.logsout.get('xdot_mph');
speed = speedSignal.Values;
speed.Time;
speed.Data;
plot(speed.Time, speed.Data)
xlabel('Time (s)')
ylabel('Speed (mph)')
title('Vehicle speed during skidpad')
grid on

%% plotting steering angle
steer_angle = out.logsout.get("steer_deg");
steer = steer_angle.Values;
steer.Time;
steer.Data;
figure
plot(steer.Time, steer.Data)
xlabel('Time (s)')
ylabel('Steering angle (deg)')
title('Steering angle during skidpad')
grid on

%% plotting yaw rate
yaw_rate = out.logsout.get("<r>");
yaw = yaw_rate.Values;
yaw.Time;
yaw.Data;
figure
plot(yaw.Time, yaw.Data)
xlabel('Time (s)')
ylabel('Yaw rate (rad/s)')
title('Yaw rate of car during skidpad')
grid on

%% plotting lateral acceleration
lateral_acceleration_signal = out.logsout.get("<ay>");
lateral_acceleration = lateral_acceleration_signal.Values;
lateral_acceleration.Time;
lateral_acceleration.Data;
figure
plot(lateral_acceleration.Time, lateral_acceleration.Data)
xlabel('Time (s)')
ylabel('Lateral acceleration (g)')
title('Lateral acceleration of car during skidpad')
grid on