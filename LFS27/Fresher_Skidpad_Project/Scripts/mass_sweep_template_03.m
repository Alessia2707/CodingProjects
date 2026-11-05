% AUTOMATE stage: use isolated simulation inputs to avoid changing the model.
% Run startup_training first. Complete TODOs before relying on results.
mdl='vdynblksskidpad';
w=get_param(mdl,'ModelWorkspace');
baselineVehicle=evalin(w,'VEH');
massCases_kg=[220 230 240];
lapTimes_s=nan(numel(massCases_kg),4);
for caseNumber=1:numel(massCases_kg)
    trialVehicle=baselineVehicle;
    trialVehicle.Mass=massCases_kg(caseNumber);
    input=Simulink.SimulationInput(mdl);
    input=setVariable(input,'VEH',trialVehicle,'Workspace',mdl);
    result=sim(input);
    lapSignal=result.logsout.get('TrainingLapTimes').Values;
    lapTimes_s(caseNumber,:)=lapSignal.Data(:,end).';
end
disp(table(massCases_kg(:),lapTimes_s, ...
    'VariableNames',{'Mass_kg','LapTimes_s'}));
%% Plot the final-lap timing metric against vehicle mass.
TotalLaps=width(lapTimes_s);
LapTimes_perLap=lapTimes_s(:,1:TotalLaps);
disp(table(massCases_kg(:),LapTimes_perLap, ...
    'VariableNames',{'Mass_kg','LapTime_s'}));
lapNums = 1:TotalLaps;
figure;
plot(lapNums,LapTimes_perLap','o-','LineWidth',1.5);
xlabel('Lap number');
ylabel('Lap time (s)');
grid on;
legend(compose('%g kg', massCases_kg));
% TODO: state a hypothesis before interpreting the table.
% TODO: plot a chosen timing metric against mass, with units.
% TODO: check whether changing mass alone is physically self-consistent.
% TODO: explain what other settings you held fixed.
