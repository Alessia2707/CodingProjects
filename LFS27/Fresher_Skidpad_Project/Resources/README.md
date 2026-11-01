# Verified figures and inspection data

`main_model.png` and eight subsystem PNGs were rendered directly from the
copied `vdynblksskidpad` model with MATLAB `print('-s<block path>','-dpng')`.
`main_model_annotated.png` is the same actual model screenshot with four
simple numbered overlays identifying reference, driver, vehicle and
visualisation. The underlying block image was not redrawn.

`screenshot_manifest.txt` records exact block paths for the eight subsystem
images. `model_audit.txt` is a raw read-only block enumeration;
`engineering_details.txt` records queried mask settings, parameters and
track information. `challenge_validation.txt` and `mass_sweep_validation.txt`
record simulations of the starter study and proposed controls.
`restore_validation.txt` records a successful restore, update and repeat
simulation from the restored working copy.

The Word guide contains two explicit screenshot placeholders for desktop-only
Model Explorer and Simulation Data Inspector views. Those were not fabricated
from a headless MATLAB session.

`parameter_catalog.jsonl.gz` is the complete read-only R2025b block-dialog,
model-workspace, tyre-file, and configuration inventory used for the Excel
parameter catalogue. It includes linked-library implementation details that
are not directly editable from the copied model. `Scripts/export_parameter_catalog.m`
generates the uncompressed source if the model needs to be re-audited.
