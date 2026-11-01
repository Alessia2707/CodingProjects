function validate_ev4em(projectRoot)
% Read-only smoke test of the installed alternative powertrain choices.
if nargin==0, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
cd(fullfile(projectRoot,'Model')); load_system('vdynblksskidpad.slx');
m='vdynblksskidpad';
cleanup=onCleanup(@() close_system(m,0));
fid=fopen(fullfile(projectRoot,'Resources','ev4em_validation.txt'),'w');
closeFile=onCleanup(@() fclose(fid));
p=[m '/Formula Student Vehicle/Simulink Physics - 7DOF/Powertrain & Driveline/'];
set_param([p 'Powertrain'],'LabelModeActiveChoice','EV4EM');
set_param([p 'Final Drive'],'LabelModeActiveChoice','Direct');
set_param([m '/Driver Commands/Linear Predictive Driver'], ...
    'shftType','Reverse, Neutral, Drive');
fprintf(fid,'CHOICES EV4EM | Direct | Reverse, Neutral, Drive\n');
try
    set_param(m,'SimulationCommand','update'); fprintf(fid,'UPDATE PASS\n');
    out=sim(m); fprintf(fid,'SIM PASS\n');
    ds=out.logsout;
    for i=1:ds.numElements
        x=ds.getElement(i);
        fprintf(fid,'LOG %s | %s\n',x.Name,x.BlockPath.getBlock(1));
    end
    lap=ds.get('TrainingLapTimes');
    if ~isempty(lap)
        fprintf(fid,'LAPS %s\n',mat2str(lap.Values.Data(:,end).',4));
    end
catch ME
    fprintf(fid,'FAIL %s\n',getReport(ME,'extended'));
end
end
