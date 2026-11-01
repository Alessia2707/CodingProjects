function out = verify_training_model(runSimulation)
% Verify the local working copy and optionally reproduce its baseline run.
% Run from any folder with: out = verify_training_model;
if nargin<1, runSimulation=true; end
projectRoot=fileparts(mfilename('fullpath'));
modelDir=fullfile(projectRoot,'Model');
required={'vdynblksskidpad.slx','skidpadtire.mat', ...
    'GeneratingASkidpadTestCourseExample.mlx','vdynskidpad.png'};
for i=1:numel(required)
    assert(isfile(fullfile(modelDir,required{i})), ...
        'Missing model file: %s',required{i});
    assert(isfile(fullfile(projectRoot,'Baseline',required{i})), ...
        'Missing baseline file: %s',required{i});
end
oldFolder=pwd; restoreFolder=onCleanup(@() cd(oldFolder));
cd(modelDir);
load_system('vdynblksskidpad.slx');
mdl='vdynblksskidpad';
assert(strcmp(get_param(mdl,'DataDictionary'),''), ...
    'Unexpected data dictionary dependency.');
assert(strcmp(get_param(mdl,'StopTime'),'35'), ...
    'The stop time differs from the known baseline.');
w=get_param(mdl,'ModelWorkspace');
veh=evalin(w,'VEH');
assert(abs(veh.Mass-230)<1e-9,'The mass differs from the baseline.');
assert(abs(veh.HeightCG-0.25)<1e-9,'The CG height differs from baseline.');
assert(strcmp(get_param([mdl '/Formula Student Vehicle'],'vehType'), ...
    'Simulink Physics'),'The vehicle type differs from baseline.');
set_param(mdl,'SimulationCommand','update');
fprintf('Training model update: PASS\n');
out=[];
if runSimulation
    out=sim(mdl);
    assert(any(strcmp(out.who,'logsout')),'logsout is missing.');
    logs=out.logsout;
    fprintf('Simulation: PASS; %d logged signals\n',logs.numElements);
    lap=logs.get('TrainingLapTimes');
    assert(~isempty(lap),'TrainingLapTimes is missing from logsout.');
    times=lap.Values.Data(:,end);
    assert(numel(times)==4,'Expected four timed laps.');
    fprintf('Recorded lap-time vector (s): %s\n',mat2str(times,4));
end
end
