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
% TODO: state a hypothesis before interpreting the table.
% TODO: plot a chosen timing metric against mass, with units.
% TODO: check whether changing mass alone is physically self-consistent.
% TODO: explain what other settings you held fixed.
