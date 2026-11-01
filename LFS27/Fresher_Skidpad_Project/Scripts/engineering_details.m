function engineering_details(projectRoot)
if nargin==0, projectRoot=fileparts(fileparts(mfilename('fullpath'))); end
cd(fullfile(projectRoot,'Model'));
load_system('vdynblksskidpad.slx'); m='vdynblksskidpad';
fid=fopen(fullfile(projectRoot,'Resources','engineering_details.txt'),'w');
cleaner=onCleanup(@() fclose(fid));
paths={ ...
 'Skidpad Reference/Reference Waypoints', ...
 'Skidpad Reference/Reference Generator', ...
 'Skidpad Reference/Lap Time Counter', ...
 'Skidpad Reference/Transition Brake', ...
 'Driver Commands/Linear Predictive Driver', ...
 'Formula Student Vehicle', ...
 'Formula Student Vehicle/Simulink Physics - 7DOF/Powertrain & Driveline/Powertrain', ...
 'Formula Student Vehicle/Simulink Physics - 7DOF/Powertrain & Driveline/Final Drive', ...
 'Formula Student Vehicle/Simulink Physics - 7DOF/Powertrain & Driveline/Brakes and Wheels/Combined Slip Wheel 2DOF', ...
 'Formula Student Vehicle/Simulink Physics - 7DOF/Vehicle Body 3DOF Dual Track/Vehicle Body 3DOF Dual Track', ...
 'Formula Student Vehicle/Simulink Physics - 7DOF/Steering/Kinematic Steering', ...
 'Visualization/3D Visualization'};
for i=1:numel(paths)
    p=[m '/' paths{i}];
    fprintf(fid,'BLOCK %s\n',p);
    for prop={'BlockType','MaskType','ReferenceBlock','LinkStatus','Variant','LabelModeActiveChoice'}
        try, fprintf(fid,'PROPERTY %s = %s\n',prop{1},string(get_param(p,prop{1}))); catch, end
    end
    try
        n=get_param(p,'MaskNames'); v=get_param(p,'MaskValues');
        for j=1:numel(n)
            fprintf(fid,'MASKPARAM %s = %s\n',n{j},string(v{j}));
        end
    catch
    end
    for prop={'Value','ObjectName','shftType','engine3D','conesOn','annotOn'}
        try, fprintf(fid,'PROPERTY %s = %s\n',prop{1},string(get_param(p,prop{1}))); catch, end
    end
end
w=get_param(m,'ModelWorkspace'); pts=evalin(w,'TrackPoints');
fprintf(fid,'TRACKPOINTS %d rows | X %.4f to %.4f | Y %.4f to %.4f\n',size(pts,1),min(pts(:,1)),max(pts(:,1)),min(pts(:,2)),max(pts(:,2)));
fprintf(fid,'TRACK_FIRST %s\n',mat2str(pts(1:5,:),4));
p=[m '/Skidpad Reference/LapTimes'];
fprintf(fid,'LAP_OUTPORT_PORT %s\n',get_param(p,'Port'));
ph=get_param([m '/Skidpad Reference'],'PortHandles');
for i=1:numel(ph.Outport)
    l=get_param(ph.Outport(i),'Line');
    fprintf(fid,'REFERENCE_OUT %d | LINE %g | NAME %s\n',i,l,get_param(l,'Name'));
end
end
