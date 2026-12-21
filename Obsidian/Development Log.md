# Development Log

## 2026-12-14 — Setup and implementation
Preserved starter files and reference originals. No local Git metadata exists. Identified the likely public animation repository; copied local legacy scripts into its separate reference folder. No upstream license was visible, so new code does not reuse its source.

Implemented kinematics, validation, results summary, programmatic UI, timer playback, graph manager, comparisons, conceptual pump view, exports, tests, mathematical derivation, and user guide. MATLAB R2026b startup failed with MathWorks services error 5202 before code execution. Tests and GUI remain unverified. Root MainApp.mlapp remains the original empty placeholder.

Launch conflict fix: renamed the programmatic class/file to MainApp/MotionStudioApp.m and updated the launcher. The empty MainApp.mlapp was preserved. Runtime verification is pending.


Fixed the class parse error by removing the duplicate drawPumpPlaceholder method. Removed 11 zero-byte, unused root Backend placeholders; implemented modules remain in the modular subfolders. MATLAB runtime verification is pending.


Startup now loads the default simulation and displays its graphs/readouts with playback paused. Fixed mechanism graphics creation so UIAxes components are retained. Runtime verification is pending.


Run reads numeric input fields directly and loops playback until paused/stopped. Added 13 selectable kinematics plots, pin component/speed/acceleration results, rod angular velocity and center speed, and corresponding CSV columns. MATLAB runtime verification is pending.


Six graphs display initially for readability; all thirteen remain selectable.


Parameter inputs now have white text on dark backgrounds. Both r and L remain editable; clearer validation explains the required L > r relation and gives a valid example.


At alpha=0, Run now aligns simulation duration to full crank revolutions and updates the duration field. Rendering targets 60 Hz with fractional interpolation and geometry recalculation. Runtime verification remains pending.


Fixed the animation callback fractional-frame angle readout, which previously indexed a vector with a non-integer and stopped the timer. Timer errors now show in the app.


Analysis is now a grouped multi-graph dashboard with quick-select groups for slider, crank pin, connecting rod, or all physical plots, while preserving individual checkboxes. Six graphs are shown initially; styling and primary controls were refined.

Removed unsupported FontColor from the comparison table; it uses MATLAB native styling for compatibility.

Fixed the Analysis Dashboard container to use a full-size parent grid so it fills the app window.


All kinematic charts now show a live marker, dashed cursor where applicable, and highlighted progress trace during playback. Crank-pin trajectory tracks its current position. Reduced selector row spacing for high-DPI layouts.

# Sculta 3D integration

Sculta 0.4.7 generated separate meshes for the crank, rod, slider, pins, guide and base. The studio opens a synchronized 3D view from the Simulation tab. MATLAB R2026b batch verified viewer construction, pose updates and the studio button and Run callbacks. Physical clearances remain unvalidated. See [Sculta integration](../Docs/SCULTA_3D.md).

# Emerald interface and 3D update

The studio uses emerald surfaces and custom navigation. The Sculta assembly now
includes a bearing, fasteners and ribs. Its live readout follows the simulation.
MATLAB R2026b smoke checks verified navigation, readouts and rebuilding the
assembly after changing the crank radius. See [3D integration](../Docs/SCULTA_3D.md).

