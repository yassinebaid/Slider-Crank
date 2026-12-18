# MATLAB Environment

- Executable found: C:\Program Files\MATLAB\R2026b\bin\matlab.exe; folder indicates R2026b. Requested target is R2024; none was found in checked standard locations.
- Batch startup failed before MATLAB code ran because preferences at C:\Users\yassi\AppData\Roaming\MathWorks\MATLAB\R2026b are not writable in this environment. Toolbox inventory, license, execution, and App Designer launch are unverified.
- Installation contains toolbox/matlab/appdesigner and toolbox/matlab/graphics directories. This is file evidence only, not proof those features launch or are licensed.
- No explicit toolbox dependency is evident in inspected starter .m files. Prefer built-in MATLAB features; verify in R2024.
- Dependencies: MATLAB base numeric computation, graphics, and UI components. The programmatic UI uses uifigure/uiaxes; App Designer is optional for authoring a native .mlapp. No external packages identified or installed.

## Open and run
Use MATLAB R2024, set Current Folder to the repository root, and run `app = launchMotionStudio;`. The entry point adds the app's required module folders. The interim app class is MainApp/MotionStudioApp.m; root MainApp.mlapp remains an empty preserved placeholder. See USER_GUIDE.md.

## Implementation-stage verification
The app and test suite are written for MATLAB R2024. Subsequent process-local MATLAB_PREFDIR attempts, including the test-suite launch, failed with MathWorks services error 5202 before MATLAB code executed. No toolbox/license inventory, app launch, or automated MATLAB test run is claimed. The machine has no detected Octave executable either.

For a local verification, launch MATLAB R2024 and run `addpath('Tests'); results=runAllTests;`. Then run `app=launchMotionStudio;` from the project root.

## Unresolved
R2024 access, license/toolbox inventory, and runtime compatibility still require local verification. See Docs/USER_GUIDE.md.
