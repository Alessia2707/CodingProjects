function restore_baseline
% Back up the current model folder, then restore the known-good MathWorks files.
root=fileparts(mfilename('fullpath'));
modelDir=fullfile(root,'Model'); baselineDir=fullfile(root,'Baseline');
backupDir=fullfile(root,'Submissions','Backups', ...
    ['before_restore_' datestr(now,'yyyymmdd_HHMMSS')]);
mkdir(backupDir);
files={'vdynblksskidpad.slx','skidpadtire.mat', ...
    'GeneratingASkidpadTestCourseExample.mlx','vdynskidpad.png'};
if bdIsLoaded('vdynblksskidpad')
    close_system('vdynblksskidpad',0);
end
for i=1:numel(files)
    source=fullfile(modelDir,files{i});
    if isfile(source), copyfile(source,fullfile(backupDir,files{i})); end
    copyfile(fullfile(baselineDir,files{i}),source);
end
addpath(fullfile(root,'Scripts'));
instrument_training_model(root); % Restore the training-only lap-time logger.
fprintf('Restored working model. Previous files: %s\n',backupDir);
end
