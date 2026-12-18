# Decisions

## Model conventions
MATLAB R2024 target; lengths mm; time seconds; radians internally/degrees in GUI; slider +X; crank center (0,0); horizontal slider; inline positive-X branch; constant-speed default; L>r; no friction, clearance, or force/torque dynamics.

## Implementation decisions
Use analytic vector kinematics and a unified results structure. Use a programmatic uifigure app as interim entry point; preserve the empty .mlapp. Use timer callbacks with persistent graphics. Keep pump demonstration qualitative. Do not reuse upstream code without a visible license.

## Pending
Run tests and inspect UI in MATLAB R2024; confirm Git checkout, native .mlapp expectations, and reference reuse permission.
