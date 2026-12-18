# Animation Design

A MATLAB timer drives playback, and persistent graphics handles are updated instead of recreated per frame. Controls include play/resume, pause, stop, reset, step, speed, and a timeline. Timer cleanup runs on app close. Optional crank-pin trail and four-position overlay are available. The old reference frame-capture loop is not reused. Inspect playback smoothness in MATLAB R2024.

At constant RPM, the Run action extends the requested window to complete turns for a seamless repeat. A 60 Hz timer advances a fractional sample index; rendering interpolates kinematic states and recalculates slider geometry from crank angle to preserve the rigid rod length. Nonzero angular acceleration is not periodic, so this duration alignment is disabled for that case.


The analysis dashboard synchronizes a moving point, dashed cursor (time/angle plots), and highlighted trace to the current fractional simulation frame. Crank-pin trajectory uses a live marker and swept-path trace.

