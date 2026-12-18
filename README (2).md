# Slider-Crank — ISE 111 Mini Project

## Project scope
This project implements a MATLAB graphical user interface (GUI) to solve and visualize the motion of a slider-crank mechanism (piston motion).

## Requirements from the official Project Statement
The ISE 111 statement requires the team to:
1. Identify and document the governing motion equations for the assigned mechanism.
2. Write MATLAB scripts to calculate positions, trajectories, and motion over a specified time using user inputs.
3. Develop a MATLAB GUI with parameter input fields, visualization axes, and control buttons such as **Simulate** and **Reset**.
4. Connect backend calculations to the GUI, plot the resulting data, and dynamically animate the mechanism.
5. Validate the interface using test inputs and prepare a final report documenting design, implementation, and testing.

**Grading/submission notes:** The report must not exceed 50 pages. Each student is individually assessed in an oral test. The statement lists the submission date as Sunday, 29 December 2026.

## Folder structure
- `launchMotionStudio.m` — application entry point.
- `MainApp/MotionStudioApp.m` — programmatic MATLAB desktop app class.
- `MainApp.mlapp` — preserved zero-byte starter placeholder; not the runnable app.
- `Backend/Kinematics/`, `Backend/Geometry/`, `Backend/Validation/` — calculation modules and input checks.
- `Visualization/` — mechanism drawing, frame updates, and motion graphs.
- `Animation/` — animation setup, playback, and reset.
- `Analysis/` — motion summaries, parameter comparisons, and result export.
- `Tests/` — simulation validation tests.

## Important notes
- Several original root-level `.m` files remain empty starter placeholders. Implemented modular functions live in subfolders.
- `MainApp.mlapp` remains an empty placeholder. The runnable interim app is `MainApp/MotionStudioApp.m`, launched with `launchMotionStudio`.
- The current project brief specifies the inline equations, units, input parameters, graph set, and unified results contract. See Docs/Mathematical_Model.md and FUNCTION_CONTRACT.md.
- Keep GUI code separate from calculation functions. Backend functions should accept explicit inputs and return results rather than depending on GUI component names.
- Automated function tests are in Tests/. Run them in MATLAB R2024 before merging and record the actual results.

## Suggested integration order
1. Agree on units, parameter names, equation conventions, and function input/output contracts.
2. Implement and test the Backend functions.
3. Implement drawing and graph functions.
4. Implement animation controls.
5. Connect all modules through `launchMotionStudio.m` and `MainApp/MotionStudioApp.m`.
6. Run integration tests and prepare the report.

## Official source
`Project Statement - ISE111.pdf` (provided separately in the conversation).

## Smart Slider-Crank Motion Studio
The modular inline-slider-crank app includes kinematics, persistent mechanism graphics, repeating timer-driven playback, a grouped thirteen-plot analysis dashboard, parameter comparisons, a conceptual pump page, and CSV/Markdown report/PNG exports.

### Launch and tests

In MATLAB R2024, set Current Folder to the project root and run:

```matlab
app = launchMotionStudio;
addpath('Tests');
testResults = runAllTests;
```

The test suite was created but could not be executed here: MATLAB startup failed with MathWorks services error 5202. MATLAB R2026b was detected; R2024, toolbox/license availability, GUI execution, and test outcomes remain unverified. See Docs/ENVIRONMENT.md, Docs/USER_GUIDE.md, and Docs/Mathematical_Model.md.

### Model and limitations

The app implements the right-hand inline slider branch using the documented vector closure and derivatives. The pump page is a qualitative kinematic illustration; it does not predict pressure, actual flow, valve dynamics, losses, or efficiency. The upstream animation reference has no visible license, so its source code is not reused.
