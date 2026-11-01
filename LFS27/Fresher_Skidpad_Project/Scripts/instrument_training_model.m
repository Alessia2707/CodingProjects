function instrument_training_model(projectRoot)
% Add lap-time signal logging to the editable copy only. Baseline stays pristine.
if nargin==0, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
cd(fullfile(projectRoot,'Model'));
load_system('vdynblksskidpad.slx');
m='vdynblksskidpad';
outport=get_param([m '/Skidpad Reference/LapTimes'],'Port');
assert(strcmp(outport,'2'),'The verified LapTimes outport has changed.');
p=get_param([m '/Skidpad Reference'],'PortHandles');
set_param(p.Outport(2),'DataLogging','on', ...
    'DataLoggingNameMode','Custom','DataLoggingName','TrainingLapTimes');
save_system(m);
end
