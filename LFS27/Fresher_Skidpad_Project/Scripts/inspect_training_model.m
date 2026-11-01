function inspect_training_model(projectRoot)
if nargin==0, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
cd(fullfile(projectRoot,'Model'));
load_system('vdynblksskidpad.slx');
m='vdynblksskidpad';
fid=fopen(fullfile(projectRoot,'Resources','inspection.txt'),'w');
cleaner=onCleanup(@() fclose(fid));
fprintf(fid,'MATLAB %s\n',version);
names={'SignalLogging','SignalLoggingName','SaveOutput','OutputSaveName','SaveTime','TimeSaveName','SaveFormat','StopTime','Solver','FastRestart'};
for i=1:numel(names)
    try, fprintf(fid,'CONFIG %s = %s\n',names{i},string(get_param(m,names{i}))); catch, end
end
w=get_param(m,'ModelWorkspace');
for name={'Eng','Trans','VEH'}
    x=evalin(w,name{1});
    printStruct(fid,name{1},x,0);
end
blocks=find_system(m,'LookUnderMasks','none','FollowLinks','off','Type','Block');
for i=1:numel(blocks)
    b=blocks{i};
    depth=sum(b=='/');
    if depth<=5
        fprintf(fid,'PATH %s | %s | %s\n',b,get_param(b,'BlockType'),get_param(b,'MaskType'));
    end
    if ~strcmp(get_param(b,'Mask'),'off')
        if depth<=6
            fprintf(fid,'MASK %s\n',b);
            p=get_param(b,'MaskNames'); v=get_param(b,'MaskValues');
            for j=1:numel(p), fprintf(fid,'MASKPARAM %s | %s | %s\n',b,p{j},string(v{j})); end
        end
    end
    try
        if strcmp(get_param(b,'Variant'),'on')
            fprintf(fid,'VARIANT %s | %s\n',b,string(get_param(b,'LabelModeActiveChoice')));
        end
    catch
    end
end
try
    lines=find_system(m,'FindAll','on','Type','line');
    for i=1:numel(lines)
        l=lines(i);
        props=get_param(l,'ObjectParameters');
        if isfield(props,'DataLogging')
            if strcmp(get_param(l,'DataLogging'),'on')
                fprintf(fid,'LOGGED_LINE %s | %s\n',getfullname(get_param(l,'SrcBlockHandle')),get_param(l,'Name'));
            end
        end
    end
catch ME
    fprintf(fid,'LOG_ERROR %s\n',ME.message);
end
fprintf(fid,'DONE\n');
end

function printStruct(fid,name,x,depth)
if depth>3, return, end
if isstruct(x)
    fields=fieldnames(x);
    for j=1:numel(fields)
        printStruct(fid,[name '.' fields{j}],x.(fields{j}),depth+1);
    end
elseif isnumeric(x) && isscalar(x)
    fprintf(fid,'PARAM %s = %.10g\n',name,x);
elseif (ischar(x) || isstring(x)) && isscalar(x)
    fprintf(fid,'PARAM %s = %s\n',name,string(x));
elseif isnumeric(x)
    fprintf(fid,'ARRAY %s | %s\n',name,mat2str(size(x)));
end
end
