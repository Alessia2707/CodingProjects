# LUM Performance Fresher Skidpad Project

Open MATLAB R2025b or a compatible release. Set MATLAB's Current Folder to this
directory and run:

```matlab
startup_training
out = verify_training_model;
```

The editable model and its tyre file are in `Model`. The untouched downloaded
MathWorks example files are in `Baseline`. If the working model breaks, run
`restore_baseline`; it saves the old Model files in `Submissions/Backups` before
copying the original example files back and reapplying the training-only lap
logger. The Word guide is the participant manual. `MODEL_INSPECTION_AND_COPY.md`
is the project-lead technical record.

The model-parameter workbook is at
`outputs/01a10613-9c7f-7e33-a261-a9f2d661562f/LUM_Skidpad_Model_Parameter_Catalog.xlsx`.
It groups directly addressable settings by subsystem and records baseline
expressions, exact block paths, mask choices, and variant context. This
catalogue is much broader than the approved fresher challenge parameter list.
A compressed full audit of linked-library internals is in
`Resources/parameter_catalog.jsonl.gz`; the read-only MATLAB exporter is
`Scripts/export_parameter_catalog.m`.

This folder was created without editing MATLAB installation files or the active
LFS27 model. Ordinary ICE/RWD simulation and EV4EM/Direct simulation were
tested in R2025b Update 7. 3D operation, deployment on another machine, and
proposed optimisation ranges need project-lead review before a cohort uses them.
