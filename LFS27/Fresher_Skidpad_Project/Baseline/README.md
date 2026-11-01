# Untouched example baseline

These four files are byte-for-byte copies of the example obtained by MATLAB's
`openExample('vdynblks/GeneratingASkidpadTestCourseExample')` in R2025b Update 7:

- `vdynblksskidpad.slx`
- `skidpadtire.mat`
- `GeneratingASkidpadTestCourseExample.mlx`
- `vdynskidpad.png`

The model SHA-256 is
`c5f32e8a0a1d4cc9193ee70a04ff6509b710c5a9e5bf6701a7036e12b4c1f2ce`.
The default vehicle is Simulink Physics, ICE, RWD, with model-workspace
`VEH.Mass = 230`, `VEH.HeightCG = 0.25`, `VEH.FrontalArea = 2.11`,
`VEH.DragCoefficient = 0.33`, `Trans.FinalDrive = 3.25`, and a 90-by-3
`TrackPoints` array. The model stop time is 35 s and the solver is `ode23tb`.

`baseline_result.txt` records a successful update and simulation and 14
original logged signals. The model display showed four lap times of 6.14,
5.46, 5.68 and 5.36 s. `baseline_output.mat` contains the untouched
example's simulation output. `Model` has one additional logged timing signal;
the baseline model itself was not edited.
