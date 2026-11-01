function startup_training
% Open the editable LUM training model with its local tyre file on the path.
projectRoot=fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot,'Scripts'));
addpath(fullfile(projectRoot,'Model'));
cd(fullfile(projectRoot,'Model'));
open_system('vdynblksskidpad.slx');
fprintf('Opened the LUM training copy: %s\n',get_param('vdynblksskidpad','FileName'));
end
