# Architecture

Implemented layers: Backend/Validation, Geometry, and Kinematics; Visualization; Animation; Analysis; MainApp programmatic UI; Applications/ReciprocatingPump; Tests. launchMotionStudio.m adds explicit module folders. UI callbacks call backend functions, and the app consumes one unified results structure.

The `MotionStudioApp` uifigure class (`MainApp/MotionStudioApp.m`) is the runnable interim UI because the existing root MainApp.mlapp is empty and native .mlapp creation could not be verified. MATLAB source stays in the repository; this vault holds engineering documentation only.

See [[Function Contract]] and [[Team Responsibilities]].
