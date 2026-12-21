# Development Log

## 2026-12-14 — Responsive analysis grid
- Opened the app in the user's MATLAB R2026b GUI; the simulation started and live state readouts advanced during playback at 50 RPM.
- Replaced manual graph axes pixel/normalized positioning with a responsive uigridlayout for the visible chart set.
- Each reflow first hides and resets all axes to a valid grid cell, then assigns the selected charts to current rows and columns.
- Visual check found the old dashboard axes remained clustered in the top-left; the grid-layout fix is written but needs a MATLAB relaunch for verification.

## 2026-12-14 — Hidden graph and axis cleanup
- Graph visibility now hides each plot's lines, cursors, markers, traces, and legends.
- Chart content is clipped to its own axes, preventing curves from crossing over neighboring graphs.
- Nearly constant plot ranges are expanded for readable ticks, including crank-pin speed.
- The latest Obsidian vault sync is pending because the external-vault write was rejected by automatic approval review after a usage limit was reached.

## 2026-12-14 — Setup inspection
- Listed full project tree; read README, .gitignore, and nonempty MATLAB scripts.
- Existing folders: Analysis, Animation, Backend, Images, Tests, Visualization. Many .m files and root MainApp.mlapp are zero-byte placeholders.
- No local .git metadata; no Git mutations.
- MATLAB R2026b executable found. Batch inventory failed on a nonwritable preferences path; no toolbox inventory or runtime tests claimed.
- Identified Wiper_Mechanism.mlapp and Report.pdf as GUI reference materials; copied unchanged.
- Identified https://github.com/taochenshh/Slider-Crank-Animation as the likely animation reference. Copied local legacy files into References/SliderCrankAnimation unchanged; the public listing exposed no license, so its source is not reused.
- Created the Obsidian project folder in the single configured vault and copied the 14-note set.

## 2026-12-14 — Implementation pass
- Implemented the inline kinematics backend, validation, simulation result structure, and mathematical derivation.
- Added a programmatic desktop UI with three main tabs, timer-based playback controls, selectable graphs, parameter comparison, and conceptual pump visualization.
- Added CSV, Markdown/text report, and visible graph image exports with existing-file protection.
- Added automated unit tests for position, velocity, acceleration, geometry, simulation, and validation.
- MATLAB R2026b was retried with a process-local preferences directory but stopped with MathWorks services error 5202 before executing code. Tests and GUI are unverified.
- Updated user guide, model documentation, project plan, reference audit, and Obsidian notes. No original references were modified; the empty root MainApp.mlapp remains preserved.

## 2026-12-14 — MATLAB launch conflict fix
- Renamed the programmatic UI class and source file from MainApp to MotionStudioApp so MATLAB no longer resolves the same-named empty MainApp.mlapp when constructing the UI.
- Updated launchMotionStudio to create MotionStudioApp; preserved MainApp.mlapp unchanged.
- MATLAB runtime verification is still pending.


## 2026-12-14 — Duplicate method and placeholder cleanup
- Removed the duplicate drawPumpPlaceholder class method that prevented MATLAB from parsing MotionStudioApp.
- Removed 11 empty, unused root Backend .m placeholders; their implemented versions live in Kinematics, Geometry, and Validation.
- Preserved MainApp.mlapp and all reference/source files.
- MATLAB runtime verification remains pending.


## 2026-12-14 — Startup graphics and default results
- Fixed drawMechanism clearing earlier UIAxes graphics by holding the axes while creating persistent component objects.
- The app now calculates and displays the default simulation, graphs, readouts, and pump view during startup; playback remains paused.
- Reused the same simulation initialization path for the Run button.
- MATLAB runtime validation is still pending.


## 2026-12-14 — Continuous playback, data entry, and kinematic graphs
- Run now reads values directly from the numeric fields and starts playback; the selected time window repeats until Pause or Stop.
- Added input guidance and widened the parameter panel for clearer exact-value entry.
- Expanded analysis from eight to thirteen selectable physical kinematics plots, including crank-pin velocity/acceleration and rod angular velocity/center speed. Extended CSV output with these data.
- MATLAB runtime verification remains pending.


- Six of thirteen graphs now display initially to keep the analysis view readable; all remaining graphs are individually selectable.


## 2026-12-14 — Parameter input readability and geometry guidance
- Numeric inputs now use white text on dark backgrounds; tooltips identify length constraints.
- Clarified that both r and L are editable and may be entered together before Run; validation still enforces L > r for real mechanism geometry.
- Invalid geometry errors now include entered values and a valid example.


## 2026-12-14 — Full-turn looping and interpolated rendering
- At constant RPM, Run extends the requested duration to a whole number of turns so a 100 RPM run no longer repeats after only one-third of a revolution.
- Timer rendering now targets 60 Hz and interpolates fractional frame indices; crank/rod geometry is recalculated from interpolated crank angle to preserve link lengths.
- The duration field updates to the aligned run duration. If angular acceleration is nonzero, periodic duration alignment is not applied.
- MATLAB runtime verification remains pending.


## 2026-12-14 — Fractional-frame callback fix
- Fixed a fractional array index in the angle readout that raised an error on the first 60 Hz animation update and stopped the timer.
- The readout now uses the interpolated crank angle. Timer callback errors are caught and reported in the app.


## 2026-12-14 — Professional analysis dashboard
- Renamed the Analysis navigation to Analysis Dashboard and added quick-select graph groups for slider, crank-pin, connecting-rod, and all physical kinematics.
- Kept individual graph checkboxes and responsive chart reflow; six useful graphs are visible initially.
- Applied a consistent dark engineering theme, improved axes styling, and emphasized Run Simulation and dashboard controls.


## 2026-12-14 — uitable compatibility fix
- Removed the unsupported FontColor property from the MATLAB Table constructor. The comparison table now uses MATLAB's native table styling for release compatibility.


## 2026-12-14 — Analysis dashboard layout fill
- Wrapped the nested analysis tab group in a one-cell uigridlayout so the dashboard fills the Analysis tab instead of staying at a small default position.


## 2026-12-14 — Live chart tracking
- Added moving data markers, dashed time/angle cursors, and a highlighted progress trace to all thirteen kinematic charts.
- Crank-pin trajectory now shows its current position and swept path; component graphs track both current values.
- Reduced graph-selector row spacing so quick-select controls fit on high-DPI displays.

## Sculta 3D integration

- Installed Sculta 0.4.7 locally under `Tools/ScultaRuntime` with npm scripts disabled.
- Generated separate crank, rod, slider, pin, guide and base meshes plus an assembly preview.
- Added a synchronized MATLAB 3D viewer and the Open Sculta 3D View button.
- Strict Sculta exports reported watertight meshes. MATLAB R2026b batch verified viewer creation, transform update and closure; the studio button and Run callback also completed successfully.
- MATLAB reported its timer period is rounded to millisecond precision. The 3D assembly is educational geometry; physical clearances were not validated.

## Emerald interface and 3D detail

- Applied a shared emerald palette to studio surfaces and replaced native tab headers with navigation buttons.
- Added bearing, fasteners and ribs to the Sculta assembly. The synchronized 3D view displays live motion and simulation settings.
- Updated the viewer to rebuild after geometry changes and added `Tests/checkEmeraldStudio.m` for navigation and 3D smoke checks.

## Precision assembly and camera controls

- Added `Models3D/generatePrecision.mjs` and `Models3D/buildPrecision.mjs` and generated the separate parts and assembly in `Models3D/precision/`.
- Replaced the viewer's default meshes with a bearing pedestal, crank plate, tubular rod, joint eyes, slider, rails and fasteners. Added component labels and a side-oriented initial view.
- Added Rotate, Pan, Zoom and Reset view controls. Rotate starts active.
- MATLAB R2026b batch loaded the viewer, updated poses, invoked all four camera callbacks and closed the figure successfully. The exported model preview is in `Exports/precision-3d.png`. Mouse interaction was not tested manually.
- The assembly remains educational geometry. Manufacturing fits and collision clearances have not been validated.

