# Function Contract

Implemented interface contract for the initial application. This can be extended after team review, but the documented equations and units are the implementation baseline.

## Conventions
MATLAB R2024 target; lengths mm; time s; angles rad internally and degrees in GUI; angular velocity rad/s; angular acceleration rad/s^2; slider velocity mm/s; slider acceleration mm/s^2. Positive slider direction is +X, crank center O=(0,0), and slider moves on horizontal X. Baseline is an inline slider-crank at constant crank speed, with rod length greater than crank radius. Exclude friction, clearance, and force/torque dynamics.

## Existing legacy function
slider_crank.m declares [theta2,s3,omega2,v3,alpha2,a3] = slider_crank(theta1,omega1,alpha1,l1,l2,e). It computes rod angle, slider position, rod angular velocity, slider velocity, rod angular acceleration, and slider acceleration using offset geometry. Confirm signs, branch, units, offset behavior, and output order before reuse.

## Planned boundary
Validation and kinematics accept explicit inputs and return documented values. Visualization/animation receive axes or graphics handles and computed coordinates/time histories. Analysis consumes simulation output. GUI callbacks connect inputs to backend APIs; backend code does not depend on GUI component names. Public signatures and output structure are listed below.

## Implemented public functions
- \`validateInputs(params)\`: validates scalar configuration fields and sample budget.
- \`calculatePosition(theta,r,L)\`: slider position in mm.
- \`calculateVelocity(theta,omega,r,L)\`: slider velocity in mm/s.
- \`calculateAcceleration(theta,omega,alpha,r,L)\`: slider acceleration in mm/s^2.
- \`calculateCrankPin(theta,r)\`: crank-pin X/Y coordinates in mm.
- \`calculateRodAngle(theta,r,L)\`: rod angle phi in radians.
- \`calculateStroke(r)\`: theoretical stroke in mm.
- \`calculateSimulation(params)\`: returns a unified results structure.

All kinematic functions support scalar theta and vector theta inputs. For vector velocity/acceleration inputs, arrays may be scalars or vectors with matching element counts.

## Unified results structure
The result fields also include `crankPinVelocityX/Y`, `crankPinSpeed`, `crankPinAccelerationX/Y`, `crankPinAcceleration`, `rodAngularVelocity`, and `rodCenterSpeed`. The midpoint result is geometric and assumes no mass, force, or energy model.

## Execution and limits
\`launchMotionStudio\` is the runnable entry point. It creates a programmatic MotionStudioApp uifigure class because the existing root MainApp.mlapp is an empty placeholder. The pump mode is kinematic and qualitative. See Docs/USER_GUIDE.md and Docs/Mathematical_Model.md.
