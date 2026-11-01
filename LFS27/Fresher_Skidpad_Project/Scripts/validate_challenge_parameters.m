function validate_challenge_parameters(projectRoot)
% Project-lead smoke test of example parameter overrides; not a student task.
if nargin==0, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
addpath(fullfile(projectRoot,'Model'));
cd(fullfile(projectRoot,'Model')); load_system('vdynblksskidpad.slx');
m='vdynblksskidpad'; w=get_param(m,'ModelWorkspace');
veh=evalin(w,'VEH'); trans=evalin(w,'Trans');
fid=fopen(fullfile(projectRoot,'Resources','challenge_validation.txt'),'w');
c=onCleanup(@() fclose(fid));
cases={'FrontalArea',1.90;'DragCoefficient',0.28;'FinalDrive',3.00};
for i=1:size(cases,1)
    name=cases{i,1}; val=cases{i,2};
    input=Simulink.SimulationInput(m);
    if strcmp(name,'FinalDrive')
        trial=trans; trial.FinalDrive=val;
        input=setVariable(input,'Trans',trial,'Workspace',m);
    else
        trial=veh; trial.(name)=val;
        input=setVariable(input,'VEH',trial,'Workspace',m);
    end
    try
        out=sim(input);
        lap=out.logsout.get('TrainingLapTimes').Values;
        fprintf(fid,'PASS %s %.5g | %s\n',name,val,mat2str(lap.Data(:,end).',4));
    catch ME
        fprintf(fid,'FAIL %s %.5g | %s\n',name,val,ME.message);
    end
end
end
