% PRE-PROJECT READINESS. Complete each TODO before running this script.
% A scalar is one number. A vector is an ordered list of numbers.
mass_kg = 230;
speeds_mps = [0 4 8 12 16];
speeds_mps > 8;
% TODO: create a vector of time values in seconds with five entries.
time_s = [0 1 2 3 4];
second_speed_mps = speeds_mps(2);
speed_over_8_mps = speeds_mps(speeds_mps > 8);
kinetic_energy_J = 0.5 * mass_kg .* speeds_mps.^2;
figure;
plot(time_s,speeds_mps,'o-');
title('Vehicle speed');
xlabel('Time (s)'); ylabel('Speed (m/s)');
legend('Example speed','Location','best'); grid on;
% Deliberately change a variable name once, run, read the error, and fix it.
