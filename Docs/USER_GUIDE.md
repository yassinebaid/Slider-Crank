# User Guide

## Launch

Open MATLAB R2024, set Current Folder to the project root, and run:

```matlab
app = launchMotionStudio;
```

The runnable application is the programmatic UI class MainApp/MotionStudioApp.m. The zero-byte root MainApp.mlapp was preserved and is not the entry point. No App Designer binary was fabricated. The UI uses standard uifigure/uiaxes controls; the class and file are named `MotionStudioApp` to avoid a MATLAB name conflict with the preserved empty `MainApp.mlapp`.

## Simulation

Enter data directly in the dark numeric boxes; the numbers are white. Use millimetres for r and L, RPM for speed, degrees for initial angle, rad/s^2 for angular acceleration, seconds for duration, and samples/second for sample rate. Defaults are 50 mm, 150 mm, 300 RPM, 0 deg, 0 rad/s^2, 0.2 s, and 100 samples/s. Both lengths are editable, but the physical model requires L > r. You can change both boxes before pressing Run. For example, r = 80 mm and L = 200 mm is valid. Press Run Simulation; it reads all values from the boxes, validates them, calculates results, and starts playback. Apply Parameters only updates the static mechanism preview. Reset Defaults restores the starting values.

Run Simulation and Play keep repeating the simulation window until Pause or Stop is pressed. At constant RPM (alpha=0), Run extends the requested duration to a whole number of revolutions, updates the duration field, and loops smoothly. For example, at 100 RPM a one-turn duration is 0.6 s. Rendering interpolates between simulation samples at a 60 Hz timer rate. Resume continues playback; Reset returns to the first frame. Step -/+, the timeline, and playback-speed selector help inspect motion. The live readout reports crank angle, input speed, slider position, velocity, acceleration, and elapsed simulation time. Toggle the crank-pin trail or four-position overlay at any time.

## Graphs and comparisons

The Analysis Dashboard contains thirteen graphs: slider position, velocity, and acceleration versus time and crank angle; crank-pin trajectory, velocity components, speed, and acceleration components; connecting-rod angle, angular velocity, and center speed. Six useful graphs are visible initially. During playback, a dashed cursor, moving point, and highlighted trace follow the current simulation frame. Use Quick Select to switch between Slider Kinematics, Crank-Pin Kinematics, Connecting-Rod Kinematics, and All Physical Graphs. You can still toggle every graph individually. These are kinematic quantities from the rigid-link model, not force or energy predictions.

The Compare Parameters subtab compares baseline against one changed crank radius, rod length, or RPM, with overlays for position, velocity, and acceleration plus a summary table.

## Pump application

Open Engineering Application to view the synchronized conceptual pump. Suction is identified when the slider moves away from the cylinder head; the inlet valve opens. Delivery is identified when it moves toward the head; the outlet valve opens. The visualization does not calculate pressure, actual flow, valve dynamics, losses, or efficiency.

## Exports

From Analysis, export simulation CSV, a Markdown/text summary report, or visible graph PNGs. Existing files are not overwritten; choose a new file name or folder.

## Tests and environment

Run the test suite with:

```matlab
addpath('Tests')
results = runAllTests;
```

The tests have not been executed in this environment because MATLAB startup could not reach MathWorks services. See ENVIRONMENT.md and Testing Plan.md for the recorded limitation.

## Startup defaults

On launch, the app calculates and displays the default 50 mm crank, 150 mm rod, 300 RPM simulation immediately. Playback remains paused until Play is pressed.
