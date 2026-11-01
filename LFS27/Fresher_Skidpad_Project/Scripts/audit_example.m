function audit_example(projectRoot)
% Read-only structural audit of the copied R2025b example.
if nargin == 0
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
modelDir = fullfile(projectRoot,'Model');
reportFile = fullfile(projectRoot,'Resources','model_audit.txt');
fid = fopen(reportFile,'w');
cleaner = onCleanup(@() fclose(fid));
fprintf(fid,'MATLAB %s\n',version);
products = ver;
for i=1:numel(products)
    fprintf(fid,'PRODUCT | %s | %s\n',products(i).Name,products(i).Version);
end
cd(modelDir);
load_system('vdynblksskidpad.slx');
mdl='vdynblksskidpad';
fprintf(fid,'MODELFILE | %s\n',get_param(mdl,'FileName'));
fprintf(fid,'DATADICTIONARY | %s\n',get_param(mdl,'DataDictionary'));
fprintf(fid,'SOLVER | %s | STOP | %s\n',get_param(mdl,'Solver'),get_param(mdl,'StopTime'));
callbackNames={'PreLoadFcn','PostLoadFcn','InitFcn','StartFcn','StopFcn','CloseFcn','PreSaveFcn','PostSaveFcn'};
for i=1:numel(callbackNames)
    try
        value=get_param(mdl,callbackNames{i});
        fprintf(fid,'CALLBACK | %s | %s\n',callbackNames{i},string(value));
    catch
    end
end
try
    refs=find_mdlrefs(mdl);
    fprintf(fid,'MODELREFS | %s\n',strjoin(refs,', '));
catch ME
    fprintf(fid,'MODELREF_ERROR | %s\n',ME.message);
end
wks=get_param(mdl,'ModelWorkspace');
fprintf(fid,'WORKSPACE_DATASOURCE | %s\n',wks.DataSource);
vars=whos(wks);
for i=1:numel(vars)
    fprintf(fid,'VAR | %s | %s | %s\n',vars(i).name,mat2str(vars(i).size),vars(i).class);
    try
        val=evalin(wks,vars(i).name);
        if isnumeric(val) && isscalar(val)
            fprintf(fid,'VALUE | %s | %.12g\n',vars(i).name,val);
        elseif ischar(val) || (isstring(val) && isscalar(val))
            fprintf(fid,'VALUE | %s | %s\n',vars(i).name,string(val));
        end
    catch
    end
end
blocks=find_system(mdl,'LookUnderMasks','all','FollowLinks','on','Type','Block');
fprintf(fid,'BLOCK_COUNT | %d\n',numel(blocks));
for i=1:numel(blocks)
    b=blocks{i};
    try
        fprintf(fid,'BLOCK | %s | %s | %s | %s\n',b,get_param(b,'BlockType'),get_param(b,'MaskType'),get_param(b,'LinkStatus'));
        if strcmp(get_param(b,'BlockType'),'SubSystem')
            try
                fprintf(fid,'VARIANT | %s | %s\n',b,get_param(b,'Variant'));
            catch
            end
        end
        ph=get_param(b,'PortHandles');
        if isfield(ph,'Outport')
            for k=1:numel(ph.Outport)
                line=get_param(ph.Outport(k),'Line');
                if line ~= -1 && strcmp(get_param(line,'DataLogging'),'on')
                    fprintf(fid,'LOGGED | %s | %s\n',b,get_param(line,'Name'));
                end
            end
        end
    catch ME
        fprintf(fid,'BLOCK_ERROR | %s | %s\n',b,ME.message);
    end
end
try
    [files,productsNeeded]=matlab.codetools.requiredFilesAndProducts(fullfile(modelDir,'vdynblksskidpad.slx'));
    for i=1:numel(files), fprintf(fid,'DEPENDENCY | %s\n',files{i}); end
    for i=1:numel(productsNeeded), fprintf(fid,'NEEDED_PRODUCT | %s\n',productsNeeded(i).Name); end
catch ME
    fprintf(fid,'DEPENDENCY_ERROR | %s\n',ME.message);
end
fprintf(fid,'END_AUDIT\n');
end
