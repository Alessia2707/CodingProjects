function run_baseline_audit(projectRoot)
if nargin==0, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
cd(fullfile(projectRoot,'Model'));
load_system('vdynblksskidpad.slx');
m='vdynblksskidpad';
fid=fopen(fullfile(projectRoot,'Baseline','baseline_result.txt'),'w');
cleaner=onCleanup(@() fclose(fid));
fprintf(fid,'MATLAB %s\n',version);
fprintf(fid,'MODEL %s\n',get_param(m,'FileName'));
try
    set_param(m,'SimulationCommand','update');
    fprintf(fid,'UPDATE PASS\n');
catch ME
    fprintf(fid,'UPDATE FAIL %s\n',getReport(ME,'extended'));
    return
end
try
    out=sim(m);
    fprintf(fid,'SIM PASS\n');
catch ME
    fprintf(fid,'SIM FAIL %s\n',getReport(ME,'extended'));
    return
end
names=out.who;
fprintf(fid,'OUTPUTS %s\n',strjoin(names,', '));
if any(strcmp(names,'logsout'))
    ds=out.logsout;
    fprintf(fid,'LOGSOUT_COUNT %d\n',ds.numElements);
    for i=1:ds.numElements
        el=ds.getElement(i);
        fprintf(fid,'LOG %d | %s | %s | %s\n',i,el.Name,el.BlockPath.getBlock(1),class(el.Values));
        try
            v=el.Values;
            fprintf(fid,'LOG_SIZE %s | %s | TIME %d\n',el.Name,mat2str(size(v.Data)),numel(v.Time));
        catch
        end
    end
end
save(fullfile(projectRoot,'Baseline','baseline_output.mat'),'out','-v7.3');
try
    print(['-s' m],'-dpng','-r160',fullfile(projectRoot,'Resources','main_model.png'));
    fprintf(fid,'SCREENSHOT main_model.png PASS\n');
catch ME
    fprintf(fid,'SCREENSHOT FAIL %s\n',ME.message);
end
end
