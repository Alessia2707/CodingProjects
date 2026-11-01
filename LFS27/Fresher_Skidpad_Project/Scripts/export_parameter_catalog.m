function export_parameter_catalog(projectRoot)
% Export a read-only, machine-derived inventory of this installed model.
% Includes every block DialogParameter (including linked-library internals),
% model workspace values, model configuration, tyre MAT variables and waypoints.
if nargin<1, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
modelDir=fullfile(projectRoot,'Model');
oldFolder=pwd; cleanupFolder=onCleanup(@() cd(oldFolder));
cd(modelDir);
load_system('vdynblksskidpad.slx');
m='vdynblksskidpad';
outFile=fullfile(projectRoot,'Resources','parameter_catalog.jsonl');
fid=fopen(outFile,'w');
assert(fid>0,'Could not write catalogue.');
cleanupFile=onCleanup(@() fclose(fid));

% Model-specific workspace inputs, including nested structures.
w=get_param(m,'ModelWorkspace');
vars=whos(w);
for i=1:numel(vars)
    n=vars(i).name;
    try
        v=evalin(w,n);
        emitValue(fid,'Workspace',n,v,'Model Workspace','','','','','');
    catch ME
        emit(fid,struct('kind','Error','path','Model Workspace','parameter',n, ...
            'value',ME.message,'source','Model Workspace'));
    end
end

% The external tyre file is a model input; preserve its variable hierarchy.
try
    tire=load('skidpadtire.mat');
    n=fieldnames(tire);
    for i=1:numel(n)
        emitValue(fid,'TyreFile',n{i},tire.(n{i}), ...
            'Model/skidpadtire.mat','','','','','');
    end
catch ME
    emit(fid,struct('kind','Error','path','Model/skidpadtire.mat', ...
        'parameter','load','value',ME.message,'source','MAT file'));
end

% Reproducibility-relevant configuration-set settings. Full generic
% Simulink configuration metadata is deliberately kept out of the workbook.
configNames={'Solver','SolverType','StopTime','StartTime','FixedStep', ...
    'MaxStep','RelTol','AbsTol','SignalLogging','SignalLoggingName', ...
    'SaveOutput','OutputSaveName','SaveTime','TimeSaveName','SaveFormat', ...
    'ReturnWorkspaceOutputs','FastRestart','SimulationMode', ...
    'ZeroCrossControl','DataDictionary','InitFcn','PreLoadFcn', ...
    'PostLoadFcn','StartFcn','StopFcn','CloseFcn'};
for i=1:numel(configNames)
    n=configNames{i};
    try
        emit(fid,struct('kind','Configuration','path',m,'parameter',n, ...
            'value',asText(get_param(m,n)),'source','Model configuration'));
    catch
    end
end

% All block-level dialog parameters in the complete installed hierarchy.
% The filter includes inactive variants and linked library contents.
blocks=find_system(m,'LookUnderMasks','all','FollowLinks','on', ...
    'MatchFilter',@Simulink.match.allVariants,'Type','Block');
fprintf('Inspecting %d blocks...\n',numel(blocks));
for i=1:numel(blocks)
    b=blocks{i};
    try
        bt=get_param(b,'BlockType');
        ls=get_param(b,'LinkStatus');
        rb=get_param(b,'ReferenceBlock');
        mt=get_param(b,'MaskType');
        maskNames=get_param(b,'MaskNames');
        maskPrompts=get_param(b,'MaskPrompts');
        maskEnables=get_param(b,'MaskEnables');
        maskVisibilities=get_param(b,'MaskVisibilities');
        dp=get_param(b,'DialogParameters');
        if isempty(dp), continue, end
        names=fieldnames(dp);
        for j=1:numel(names)
            n=names{j};
            try
                v=asText(get_param(b,n));
            catch ME
                v=['<unreadable: ' ME.identifier '>'];
            end
            k=find(strcmp(maskNames,n),1);
            prompt=''; enabled=''; visible='';
            if ~isempty(k)
                if numel(maskPrompts)>=k, prompt=asText(maskPrompts{k}); end
                if numel(maskEnables)>=k, enabled=asText(maskEnables{k}); end
                if numel(maskVisibilities)>=k, visible=asText(maskVisibilities{k}); end
            end
            type=''; options='';
            try
                if isfield(dp.(n),'Type'), type=asText(dp.(n).Type); end
                if isfield(dp.(n),'Enum'), options=asText(dp.(n).Enum); end
            catch
            end
            emit(fid,struct('kind','BlockDialog','path',b,'parameter',n, ...
                'value',v,'source','Simulink block dialog','blockType',bt, ...
                'maskType',mt,'linkStatus',ls,'referenceBlock',rb, ...
                'maskPrompt',prompt,'enabled',enabled,'visible',visible, ...
                'parameterType',type,'options',options));
        end
    catch ME
        emit(fid,struct('kind','Error','path',b,'parameter','inventory', ...
            'value',ME.message,'source','Simulink block dialog'));
    end
    if mod(i,1000)==0, fprintf('...%d blocks\n',i); end
end
fprintf('Wrote %s\n',outFile);
end

function emitValue(fid,kind,name,v,path,bt,mt,ls,rb,prompt)
if isstruct(v) && isscalar(v)
    names=fieldnames(v);
    for i=1:numel(names)
        emitValue(fid,kind,[name '.' names{i}],v.(names{i}), ...
            path,bt,mt,ls,rb,prompt);
    end
else
    emit(fid,struct('kind',kind,'path',path,'parameter',name, ...
        'value',asText(v),'source',path,'blockType',bt, ...
        'maskType',mt,'linkStatus',ls,'referenceBlock',rb, ...
        'maskPrompt',prompt,'shape',mat2str(size(v)), ...
        'class',class(v)));
end
end

function s=asText(v)
if ischar(v)
    s=v;
elseif isstring(v)
    s=strjoin(cellstr(v),', ');
elseif isnumeric(v) || islogical(v)
    if numel(v)<=1000
        s=mat2str(v,12);
    else
        s=sprintf('<%s array, %s elements; see source file>', ...
            class(v),num2str(numel(v)));
    end
elseif iscell(v)
    if numel(v)<=100
        try, s=jsonencode(v); catch, s=evalc('disp(v)'); end
    else
        s=sprintf('<cell array, %s elements>',num2str(numel(v)));
    end
else
    try, s=evalc('disp(v)'); catch, s=['<' class(v) '>']; end
end
s=strtrim(s);
if strlength(s)>32000, s=extractBefore(string(s),32000); end
s=char(s);
end

function emit(fid,row)
fprintf(fid,'%s\n',jsonencode(row));
end
