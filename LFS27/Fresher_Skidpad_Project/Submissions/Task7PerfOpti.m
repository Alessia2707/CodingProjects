% Task 7 - How can you make the skidpad car faster?
mdl='vdynblksskidpad';
w=get_param(mdl,'ModelWorkspace');
baselineVehicle=evalin(w,'Trans');
FinalDriveCases = [2 2.5 3 3.5 4 4.5];
lapTimes_s =nan(numel(caseNumber),4);
for caseNumber=1:numel(FinalDriveCases)
    trialVehicle=baselineVehicle;
    trialVehicle.FinalDrive=FinalDriveCases(caseNumber);
    input=Simulink.SimulationInput(mdl);
    input=setVariable(input,'Trans',trialVehicle,'Workspace',mdl);
    result=sim(input);
    lapSignal=result.logsout.get('TrainingLapTimes').Values;
    lapTimes_s(caseNumber,:) =lapSignal.Data(:,end).';
end
    disp(table(FinalDriveCases(:),lapTimes_s, ...
    'VariableNames',{'Final Drive','LapTimes_s'}));


