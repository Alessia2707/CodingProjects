# Model inspection and copy record

## Provenance and safe copy

Inspected on 4 October 2026 with MATLAB 25.2.0.3360999 (R2025b Update 7),
Vehicle Dynamics Blockset 25.2 and Simulink 25.2. The model was initially
absent from the MATLAB path. The supported example mechanism succeeded:

```matlab
openExample('vdynblks/GeneratingASkidpadTestCourseExample')
```

It downloaded to the user's `Documents/MATLAB/Examples/R2025b/vdynblks/
GeneratingASkidpadTestCourseExample` directory. The complete four-file example
folder was copied to `Model` and `Baseline`; SHA-256 checks confirmed that the
initial files matched. The model's relative tyre file reference is
`skidpadtire.mat`, so `startup_training.m` puts `Model` on the MATLAB path and
makes it the current folder. This copy can depend on installed MathWorks
libraries without modifying `matlabroot`. The working `Model` copy was then
changed only to log the verified second output of `Skidpad Reference`, named
`TrainingLapTimes`. The original four files in `Baseline` remain unchanged.

No LFS27 file was present in or modified through this workspace.

## Installed model facts

- Top level: `Skidpad Reference`, `Lap Times`, `Driver Commands`,
  `Formula Student Vehicle`, `Visualization`, `Help`.
- Model workspace source: `Model File`. Variables: `Eng` (struct), `Trans`
  (struct), `VEH` (struct), `Nmtr = 18.5`, `SteerLim = 60`, `Ts = 0.02`, and
  `TrackPoints` (90-by-3). The model has no data dictionary.
- The queried model callbacks `PreLoadFcn`, `PostLoadFcn`, `InitFcn`,
  `StartFcn`, `StopFcn`, `CloseFcn`, `PreSaveFcn`, `PostSaveFcn` were empty.
- Active referenced-model search returned only `vdynblksskidpad` itself.
  Linked libraries include `vehdynlibdriver/Predictive Driver`,
  `vehdynlibsteering/Kinematic Steering`,
  `vehdynlibtire/Combined Slip Wheel 2DOF`, and
  `autolibshared/Vehicle Body 3DOF Single Track`.
- Default masked vehicle choice: `Simulink Physics`.
  Within it, active powertrain choice is `ICE` and final-drive choice is
  `RWD`. The installed R2025b model defines powertrain labels `ICE` and
  `EV4EM`, and final-drive labels `AWD`, `Direct`, `FWD`, and `RWD`.
  The driver mask has `shftType = Scheduled`.
- The planar vehicle level contains `Environment`, `Steering`,
  `Powertrain & Driveline`, `Vehicle Body 3DOF Dual Track`, and `Bus Routing`.
  The vehicle body's linked mask uses mass `VEH.Mass`, wheelbase split
  `VEH.FrontAxlePositionfromCG` and `VEH.RearAxlePositionfromCG`, track
  `VEH.TrackWidth`, area `VEH.FrontalArea`, drag `VEH.DragCoefficient`,
  `Cl = 0.1`, and effective height `VEH.HeightCG/2`. The body mask is
  configured for dual track and external tyre forces.
- `Steering/Kinematic Steering` is a linked Ackerman block configured for a
  constant ratio of 10. The separate model-workspace `VEH.SteeringRatio = 18`
  exists, but the inspected steering mask uses its own ratio value; do not
  assume changing `VEH.SteeringRatio` changes the vehicle.
- `Brakes and Wheels/Combined Slip Wheel 2DOF` is a linked block configured
  with `tireType = External file`, `tireParamSet = skidpadtire.mat`, and disc
  brakes. Its exposed outputs include `Fx`, `Fy`, `Fz`, `Omega` and wheel info.
  Brake pressure passes through `Brake Hydraulics`.
- No detailed suspension subsystem, spring/damper travel, suspension geometry,
  wheel kinematics or multibody body motion was found in the active 7-DOF
  hierarchy. The representation is planar body motion plus wheel rotation;
  tyre vertical loads are supplied to the wheel block. This is unsuitable for
  suspension design optimisation.
- `Skidpad Reference/Reference Waypoints` uses
  `TrackPoints.*[.93 .93 1]`; its 90 waypoints span X = -15 to 12 m and
  Y = -18.25 to 18.25 m before scaling. `Reference Generator` is a linked
  `vdynpath.PoseGenerator`. The `Lap Time Counter` MATLAB Function calls
  p-coded `vdynlaptimer(X,Y,psi,t,NLaps,trackWidth)` with `NLaps = 4` and
  `trackWidth = 3.5`. Its source comment assumes a start line at X = 0,
  along the Y axis; the p-coded internals could not be inspected.
  `Transition Brake` supports exit braking. The top-level display receives
  `Skidpad Reference/LapTimes` outport 2.
- `Visualization` contains a vehicle XY plotter, GG plotter, scope for speed,
  yaw rate and lateral acceleration, and a 3D Visualization variant. The 3D
  mask is disabled by default; cones and annotations are off. The ordinary
  2D baseline ran. 3D engine operation was not tested.
- The model stop time is 35 s, solver `ode23tb`, signal logging is on with
  dataset name `logsout`, and time logging is on.

## Tested simulation and signals

The pristine Baseline model updated and simulated from the copied `Model`
directory before instrumentation. The display showed 6.14, 5.46, 5.68 and
5.36 s. The initial `logsout` contained 14 elements:

`Acc`, `Decel`, `GearCmd`, one unnamed hand-wheel signal, `<AccelCmd>`,
`<DecelCmd>`, `<SteerCmd>`, `<ay>`, `<r>`, `<MtrSpd>`, `<TransGear>`, `Accxyz`,
`xdot_mph`, and `steer_deg`.

The working copy was updated and simulated after adding a logger to the
existing lap-time outport. It then had 15 logged elements, including
`TrainingLapTimes`. The timing data are four rows by time samples; extract
the final four values with `laps.Data(:,end)`. `xdot_mph` and `steer_deg`
carry units in their verified names. The project asks students to verify
units of the other signals from their block definitions before labelling them.

The model contains wheel/tyre force and wheel speed ports, but those are not
in the baseline `logsout`. It would be inaccurate to promise ready-made tyre
force data without adding and validating logging. EV current and torque
channels are also not part of the ICE baseline. The installed alternative is
specifically `EV4EM`. It was subsequently updated and simulated with final
drive `Direct` and driver shift type `Reverse, Neutral, Drive`. Its `logsout`
included `BattCurr`, `TotalBattCurr`, `MtrTrq`, `MtrPwrkW`, `<MtrSpd>`, and
`TrainingLapTimes`; the four displayed model laps were 5.90, 5.36, 5.46,
and 5.28 s. See `Resources/ev4em_validation.txt`. This does not make an
ICE/EV4EM timing comparison a controlled final challenge; the powertrain,
driveline and shift policy all change.

## Dependencies and review limits

The tested ordinary run used the installed MATLAB, Simulink and Vehicle
Dynamics Blockset. Installed products also included Simscape and Simscape
Driveline, among others. MathWorks documents Simulink 3D Animation and
Extended Tire Features for Vehicle Dynamics Blockset for the example; the
former is not installed in this local product list and is needed only if the
3D workflow is selected. MATLAB's `requiredFilesAndProducts` reported only
the model file and MATLAB for this example, which is visibly incomplete for
linked Simulink libraries, so it is not treated as a definitive toolbox list.

PROJECT LEAD REVIEW REQUIRED: validate student licences, 3D operation,
inactive variant dependencies, individual wheel-force logging, physical
parameter bounds and transfer to another machine before release.

MathWorks source:
https://uk.mathworks.com/help/vdynblks/ug/generate-skidpad-test-course.html

Supported example-copy mechanism:
https://www.mathworks.com/help/matlab/ref/openexample.html
